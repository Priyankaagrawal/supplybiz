import { Module } from "@nestjs/common";
import { ConfigService } from "@nestjs/config";
import { OtpController } from "./otp.controller";
import { OtpService } from "./otp.service";
import { PrismaService } from "../../prisma/prisma.service";
import { SessionsService } from "./sessions.service";
import { SessionTokensService } from "./session-tokens.service";
import { MeController, SessionGuard, SessionsController } from "./sessions.controller";
import { PostgresOtpStore } from "./postgres-otp.store";
import { AbuseModule } from "../../common/abuse/abuse.module";
import { ConsoleOtpProvider, SmsOtpProvider, WhatsAppOtpProvider } from "./otp.providers";
import {
  OTP_POLICY,
  OTP_PROVIDERS,
  OTP_STORE,
  OtpChannel,
  OtpPolicy,
  OtpProvider,
} from "./otp.types";

@Module({
  imports: [AbuseModule],
  controllers: [OtpController, SessionsController, MeController],
  providers: [
    PrismaService,
    SessionsService,
    SessionTokensService,
    SessionGuard,
    OtpService,
    PostgresOtpStore,
    { provide: OTP_STORE, useExisting: PostgresOtpStore },
    {
      provide: OTP_POLICY,
      inject: [ConfigService],
      useFactory: (config: ConfigService): OtpPolicy => ({
        environment: config.getOrThrow<string>('NODE_ENV'),
        deliveryMode: config.getOrThrow<string>('OTP_DELIVERY_MODE'),
        pepper: config.get<string>("OTP_HMAC_PEPPER", ""),
        deviceSendsPerHour: config.getOrThrow<number>("OTP_DEVICE_SENDS_PER_HOUR"),
        lockoutBaseSeconds: config.getOrThrow<number>("OTP_LOCKOUT_BASE_SECONDS"),
        lockoutMaxSeconds: config.getOrThrow<number>("OTP_LOCKOUT_MAX_SECONDS"),
      }),
    },
    {
      provide: OTP_PROVIDERS,
      inject: [ConfigService],
      useFactory: (config: ConfigService): Record<OtpChannel, OtpProvider> => {
        const mode = config.get<string>('OTP_DELIVERY_MODE');
        if (mode === 'development' && config.get<string>('NODE_ENV') !== 'development') {
          throw new Error('Fixed OTP mode is development-only');
        }
        if (mode === "console" || mode === 'development') {
          const consoleProvider = new ConsoleOtpProvider(config.getOrThrow<string>("NODE_ENV"));
          return { SMS: consoleProvider, WHATSAPP: consoleProvider };
        }
        return { SMS: new SmsOtpProvider(config), WHATSAPP: new WhatsAppOtpProvider() };
      },
    },
  ],
  exports: [OtpService, SessionsService, SessionGuard],
})
export class AuthModule {}
