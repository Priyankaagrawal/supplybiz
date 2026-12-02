import { ServiceUnavailableException } from "@nestjs/common";
import { ConfigService } from '@nestjs/config';
import { smsGatewayEnvironment, smsGatewaySettings } from '../../config/smsgatewayhub.config';
import { OtpDelivery, OtpProvider } from "./otp.types";

const unavailable = () => new ServiceUnavailableException({
  code: 'OTP_PROVIDER_UNAVAILABLE', detail: 'OTP delivery is unavailable.',
});

/** API key and recipient/text stay in the HTTPS POST body, never URLs/logs. */
export class SmsOtpProvider implements OtpProvider {
  constructor(private readonly config = new ConfigService(),
    private readonly transport: typeof fetch = globalThis.fetch) {}

  private settings() {
    if (this.config.get('OTP_DELIVERY_MODE') !== 'smsgatewayhub' ||
        !['staging', 'production'].includes(this.config.get<string>('NODE_ENV', ''))) throw unavailable();
    const result = smsGatewaySettings.safeParse(Object.fromEntries(
      Object.keys(smsGatewayEnvironment).map(key => [key, this.config.get(key)])));
    if (!result.success) throw unavailable();
    return result.data;
  }
  assertAvailable(): void { this.settings(); }

  async deliver(delivery: OtpDelivery): Promise<void> {
    const settings = this.settings();
    if (delivery.channel !== 'SMS' || !/^\+91[6-9]\d{9}$/.test(delivery.mobile) ||
        !/^\d{6}$/.test(delivery.code) ||
        (settings.SMSGATEWAYHUB_OTP_TEMPLATE.includes('{appHash}') &&
          !/^[A-Za-z0-9+/]{11}$/.test(delivery.appHash ?? ''))) throw unavailable();
    const number = delivery.mobile.slice(1);
    const text = settings.SMSGATEWAYHUB_OTP_TEMPLATE.replace('{otp}', delivery.code)
      .replace('{appHash}', delivery.appHash ?? '');
    const controller = new AbortController();
    const timeout = setTimeout(() => controller.abort(), 10000);
    try {
      const response = await this.transport(settings.SMSGATEWAYHUB_API_URL, {
        method: 'POST', redirect: 'error', signal: controller.signal,
        headers: { 'Content-Type': 'application/x-www-form-urlencoded', Accept: 'application/json' },
        body: new URLSearchParams({ APIKey: settings.SMSGATEWAYHUB_API_KEY,
          senderid: settings.SMSGATEWAYHUB_SENDER_ID, channel: settings.SMSGATEWAYHUB_CHANNEL,
          DCS: settings.SMSGATEWAYHUB_DCS, flashsms: settings.SMSGATEWAYHUB_FLASH_SMS,
          number, text, route: settings.SMSGATEWAYHUB_ROUTE,
          EntityId: settings.SMSGATEWAYHUB_ENTITY_ID, dlttemplateid: settings.SMSGATEWAYHUB_DLT_TEMPLATE_ID }),
      });
      if (!response.ok || !response.body) throw unavailable();
      const reader = response.body.getReader();
      const chunks: Buffer[] = [];
      let size = 0;
      try {
        for (;;) {
          const { done, value } = await reader.read();
          if (done) break;
          size += value.byteLength;
          if (size > 65536) throw unavailable();
          chunks.push(Buffer.from(value));
        }
      } finally { await reader.cancel().catch(() => {}); }
      const result = JSON.parse(Buffer.concat(chunks).toString('utf8')) as {
        ErrorCode?: unknown; JobId?: unknown;
        MessageData?: { Number?: unknown; MessageId?: unknown }[];
      } | null;
      if (result?.ErrorCode !== '000' || typeof result.JobId !== 'string' || !result.JobId.trim() ||
          !Array.isArray(result.MessageData) || result.MessageData.length !== 1 ||
          result.MessageData[0]?.Number !== number ||
          typeof result.MessageData[0]?.MessageId !== 'string' || !result.MessageData[0].MessageId.trim()) throw unavailable();
      // Provider acceptance only; do not claim handset delivery from this response.
    } catch { throw unavailable(); }
    finally { clearTimeout(timeout); }
  }
}
/** WhatsApp is deliberately unavailable until its provider/template is supplied. */
export class WhatsAppOtpProvider implements OtpProvider {
  assertAvailable(): never {
    throw new ServiceUnavailableException({
      code: "OTP_PROVIDER_UNAVAILABLE",
      detail: "OTP delivery is unavailable.",
    });
  }
  async deliver(_delivery: OtpDelivery): Promise<void> {
    this.assertAvailable();
  }
}

/** Development/test simulation. Never prints or retains mobile numbers/OTPs.
 * A test may inject a capture callback; no HTTP or diagnostic route exposes it.
 */
export class ConsoleOtpProvider implements OtpProvider {
  constructor(
    private readonly environment: string,
    private readonly sink: (delivery: OtpDelivery) => Promise<void> = async () => {}
  ) {}

  assertAvailable(): void {
    if (!["development", "test"].includes(this.environment)) {
      throw new ServiceUnavailableException({
        code: "OTP_PROVIDER_UNAVAILABLE",
        detail: "OTP delivery is unavailable.",
      });
    }
  }
  async deliver(delivery: OtpDelivery): Promise<void> {
    this.assertAvailable();
    await this.sink(delivery);
  }
}
