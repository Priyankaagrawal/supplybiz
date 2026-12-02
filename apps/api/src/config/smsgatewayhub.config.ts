import { z } from 'zod';

export const SMS_GATEWAY_URL = 'https://www.smsgatewayhub.com/api/mt/SendSMS';
export const smsGatewayEnvironment = {
  SMSGATEWAYHUB_API_URL: z.literal(SMS_GATEWAY_URL).default(SMS_GATEWAY_URL),
  SMSGATEWAYHUB_API_KEY: z.string().default(''),
  SMSGATEWAYHUB_SENDER_ID: z.string().default(''),
  SMSGATEWAYHUB_ENTITY_ID: z.string().default(''),
  SMSGATEWAYHUB_DLT_TEMPLATE_ID: z.string().default(''),
  SMSGATEWAYHUB_OTP_TEMPLATE: z.string().default(''),
  SMSGATEWAYHUB_CHANNEL: z.literal('2').default('2'),
  SMSGATEWAYHUB_DCS: z.enum(['0', '8']).default('0'),
  SMSGATEWAYHUB_FLASH_SMS: z.literal('0').default('0'),
  SMSGATEWAYHUB_ROUTE: z.string().regex(/^[1-9]\d{0,5}$/).default('1'),
};
export const smsGatewaySettings = z.object({
  ...smsGatewayEnvironment,
  SMSGATEWAYHUB_API_KEY: z.string().regex(/^\S{1,512}$/),
  SMSGATEWAYHUB_SENDER_ID: z.string().regex(/^[A-Za-z]{6}$/),
  SMSGATEWAYHUB_ENTITY_ID: z.string().regex(/^\d{1,30}$/),
  SMSGATEWAYHUB_DLT_TEMPLATE_ID: z.string().regex(/^\d{1,30}$/),
  SMSGATEWAYHUB_OTP_TEMPLATE: z.string().min(1).max(1600).refine(text =>
    text.split('{otp}').length === 2 && text.split('{appHash}').length <= 2 &&
    !/[{}]/.test(text.replace('{otp}', '').replace('{appHash}', '')),
  'Use one {otp} and optionally one {appHash} in the approved template.'),
});
