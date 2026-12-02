import { ConfigService } from '@nestjs/config';
import { validateEnv } from '../../config/env.schema';
import { SMS_GATEWAY_URL } from '../../config/smsgatewayhub.config';
import { SmsOtpProvider, WhatsAppOtpProvider } from './otp.providers';

const settings = { NODE_ENV: 'production', OTP_DELIVERY_MODE: 'smsgatewayhub',
  SMSGATEWAYHUB_API_KEY: 'synthetic-api-key', SMSGATEWAYHUB_SENDER_ID: 'SYNTHX',
  SMSGATEWAYHUB_ENTITY_ID: '1234567890', SMSGATEWAYHUB_DLT_TEMPLATE_ID: '1234567891',
  SMSGATEWAYHUB_OTP_TEMPLATE: 'Synthetic test code {otp}.',
  OTP_HMAC_PEPPER: 'synthetic-pepper-for-unit-tests-only',
  UPLOAD_ROOT: process.cwd(), AUTH_SIGNING_PRIVATE_KEY: 'synthetic-unit-key', AUTH_SIGNING_KEY_ID: 'unit' };
const delivery = { mobile: '+919000000000', code: '654321', channel: 'SMS' as const };
const accepted = { ErrorCode: '000', JobId: 'synthetic-job',
  MessageData: [{ Number: '919000000000', MessageId: 'synthetic-message' }] };

describe('T-014 SMSGatewayHub boundary (no live SMS)', () => {
  const transport = jest.fn<ReturnType<typeof fetch>, Parameters<typeof fetch>>();
  beforeEach(() => transport.mockReset());
  const provider = (values = settings) => new SmsOtpProvider(new ConfigService({ _PROCESS_ENV_VALIDATED: values }), transport);

  it('POSTs one approved message, with secrets only in its encoded body and no redirects/retries', async () => {
    transport.mockResolvedValue(new Response(JSON.stringify(accepted)));
    await provider().deliver(delivery);
    expect(transport).toHaveBeenCalledTimes(1);
    const [url, request] = transport.mock.calls[0];
    expect(url).toBe(SMS_GATEWAY_URL);
    expect(request).toMatchObject({ method: 'POST', redirect: 'error' });
    const body = request!.body as URLSearchParams;
    expect(Object.fromEntries(body)).toEqual({ APIKey: 'synthetic-api-key', senderid: 'SYNTHX',
      EntityId: '1234567890', dlttemplateid: '1234567891', text: 'Synthetic test code 654321.',
      number: '919000000000', channel: '2', route: '1', DCS: '0', flashsms: '0' });
  });
  it.each([
    { ErrorCode: '007', ErrorMessage: 'private-provider-detail' },
    { ...accepted, MessageData: [] },
    { ...accepted, MessageData: [{ Number: '919999999999', MessageId: 'wrong-recipient' }] },
    { ...accepted, JobId: '' }, null,
  ])('rejects provider error/partial/mismatched acknowledgements without details', async body => {
    transport.mockResolvedValue(new Response(JSON.stringify(body)));
    await expect(provider().deliver(delivery)).rejects.toMatchObject({
      response: { code: 'OTP_PROVIDER_UNAVAILABLE', detail: 'OTP delivery is unavailable.' }, status: 503 });
    expect(transport).toHaveBeenCalledTimes(1);
  });
  it.each([new Response('not-json'), new Response('x'.repeat(65537)), new Response('{}', { status: 503 })])(
    'fails closed on malformed/oversized/HTTP failure', async response => {
      transport.mockResolvedValue(response);
      await expect(provider().deliver(delivery)).rejects.toMatchObject({ status: 503 });
    });
  it('bounds transport time and sanitizes network/timeout errors without retries', async () => {
    jest.useFakeTimers();
    try {
      transport.mockImplementation(async (_url, options) => new Promise((_resolve, reject) => {
        options!.signal!.addEventListener('abort', () => reject(new Error('synthetic-private-error')));
      }));
      const result = expect(provider().deliver(delivery)).rejects.toMatchObject({
        response: { code: 'OTP_PROVIDER_UNAVAILABLE', detail: 'OTP delivery is unavailable.' } });
      await jest.advanceTimersByTimeAsync(10000);
      await result;
      expect(transport).toHaveBeenCalledTimes(1);
    } finally { jest.useRealTimers(); }
  });
  it('does not send with missing credentials, unsafe origin, dev mode, five digits or WhatsApp', async () => {
    for (const config of [{ ...settings, SMSGATEWAYHUB_API_KEY: '' },
      { ...settings, SMSGATEWAYHUB_API_URL: 'https://example.invalid/' },
      { ...settings, NODE_ENV: 'development' }, { ...settings, OTP_DELIVERY_MODE: 'development' }]) {
      await expect(provider(config).deliver(delivery)).rejects.toMatchObject({ status: 503 });
    }
    await expect(provider().deliver({ ...delivery, code: '12346' })).rejects.toMatchObject({ status: 503 });
    await expect(new WhatsAppOtpProvider().deliver({ ...delivery, channel: 'WHATSAPP' })).rejects.toMatchObject({ status: 503 });
    expect(transport).not.toHaveBeenCalled();
  });
  it('only inserts appHash when registered in the template; missing hash fails closed', async () => {
    const config = { ...settings, SMSGATEWAYHUB_OTP_TEMPLATE: '<#> Test {otp}\n{appHash}' };
    await expect(provider(config).deliver(delivery)).rejects.toMatchObject({ status: 503 });
    expect(transport).not.toHaveBeenCalled();
    transport.mockResolvedValue(new Response(JSON.stringify(accepted)));
    await provider(config).deliver({ ...delivery, appHash: 'FAKEhash12+' });
    expect((transport.mock.calls[0][1]!.body as URLSearchParams).get('text')).toBe('<#> Test 654321\nFAKEhash12+');
  });
  it('validates deployment modes, pepper, DLT template and credentials without network access', () => {
    expect(validateEnv(settings).OTP_DELIVERY_MODE).toBe('smsgatewayhub');
    expect(validateEnv({ NODE_ENV: 'development', OTP_DELIVERY_MODE: 'development',
      OTP_HMAC_PEPPER: settings.OTP_HMAC_PEPPER }).OTP_DELIVERY_MODE).toBe('development');
    for (const NODE_ENV of ['test', 'staging', 'production']) {
      expect(() => validateEnv({ ...settings, NODE_ENV, OTP_DELIVERY_MODE: 'development' })).toThrow();
    }
    for (const change of [{ OTP_HMAC_PEPPER: undefined }, { SMSGATEWAYHUB_ENTITY_ID: '' },
      { SMSGATEWAYHUB_OTP_TEMPLATE: 'missing variable' }, { SMSGATEWAYHUB_OTP_TEMPLATE: '{otp} {unknown}' },
      { SMSGATEWAYHUB_OTP_TEMPLATE: '{otp} {otp}' }, { SMSGATEWAYHUB_SENDER_ID: 'TEST' }]) {
      expect(() => validateEnv({ ...settings, ...change })).toThrow();
    }
  });
});
