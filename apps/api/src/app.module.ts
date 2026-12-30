import { CustomerExpensesController } from './modules/expenses/expenses.controller';
import { ExpensesService } from './modules/expenses/expenses.service';
import { StockAlertsService } from './modules/notifications/stock-alerts.service';
import { ExpiredRetentionService } from './modules/privacy/expired-retention.service';
import { AdminPrivacyController } from './modules/privacy/admin-privacy.controller';
import { AdminPrivacyService } from './modules/privacy/admin-privacy.service';
import { PersonalErasureService } from './modules/privacy/personal-erasure.service';
import { AccountDeletionController } from './modules/privacy/account-deletion.controller';
import { AccountDeletionService } from './modules/privacy/account-deletion.service';
import { AdminAccountsController } from './modules/admin-accounts/admin-accounts.controller';
import { AdminAccountsService, AdminPasswordCheck } from './modules/admin-accounts/admin-accounts.service';
import { CustomerKhataController,VendorKhataController } from './modules/khata/khata.controller';
import { ContentController, AdminContentController } from './modules/content/content.controller';
import { ContentService } from './modules/content/content.service';
import { ProfileController, ProfileService } from './modules/profile/profile.controller';
import { KhataAccess } from './modules/khata/khata-access.service';
import { KhataReadService } from './modules/khata/khata-read.service';
import { VendorKhataService } from './modules/khata/vendor-khata.service';
import { PersonalKhataService } from './modules/khata/personal-khata.service';
import { PaymentClaimsService } from './modules/khata/payment-claims.service';
import { PaymentDetailsService } from './modules/khata/payment-details.service';
import { SalesController } from './modules/sales/sales.controller';
import { SalesService } from './modules/sales/sales.service';
import { AvailabilityController } from './modules/availability/availability.controller';
import { AvailabilityService } from './modules/availability/availability.service';
import { DashboardController } from './modules/dashboard/dashboard.controller';
import { VendorDashboardController } from './modules/dashboard/vendor-dashboard.controller';
import { ReportsController } from './modules/reports/reports.controller';
import { ReportExportsController } from './modules/reports/report-exports.controller';
import { ReportExportsService } from './modules/reports/report-exports.service';
import { ReportsService } from './modules/reports/reports.service';
import { VendorDashboardService } from './modules/dashboard/vendor-dashboard.service';
import { VendorSubscriptionsController, CustomerSubscriptionsController, SubscriptionPlansController } from './modules/subscriptions/subscriptions.controller';
import { SubscriptionsService } from './modules/subscriptions/subscriptions.service';
import { SubscriptionClock } from './modules/subscriptions/subscription-policy';
import { SubscriptionSettingsController } from './modules/subscriptions/subscription-settings.controller';
import { SubscriptionSettingsService } from './modules/subscriptions/subscription-settings.service';
import { SubscriptionGenerationService } from './modules/subscriptions/subscription-generation.service';
import { GenerationClock } from './modules/subscriptions/subscription-generation.policy';
import { DashboardService } from './modules/dashboard/dashboard.service';
import { HomeController } from './modules/home/home.controller';
import { HomeService } from './modules/home/home.service';
import { DiscoveryController } from './modules/discovery/discovery.controller';
import { DiscoveryService } from './modules/discovery/discovery.service';
import { AddressesController } from './modules/addresses/addresses.controller';
import { AddressesService } from './modules/addresses/addresses.service';
import { CatalogController } from './modules/catalog/catalog.controller';
import { ManagementController } from './modules/management/management.controller';
import { ManagementService } from './modules/management/management.service';
import { PlanEntitlementsService } from './modules/plans/plan-entitlements.service';
import { PlanGuard } from './modules/plans/plan.guard';
import { PlansService } from './modules/plans/plans.service';
import { RegistrationPlanService } from './modules/plans/registration-plan.service';
import { PlanRemindersService } from './modules/plans/plan-reminders.service';
import { AdminPlansController, VendorPlansController } from './modules/plans/plans.controller';
import { LedgerService } from './modules/ledger/ledger.service';
import { PaymentsController } from './modules/ledger/payments.controller';
import { PaymentsService } from './modules/ledger/payments.service';
import { LedgerReconciliationService } from './modules/ledger/ledger-reconciliation.service';
import { LedgerJobsService } from './modules/ledger/ledger-jobs.service';
import { CustomersController, CustomerLinksController } from './modules/customers/customers.controller';
import { CustomersService } from './modules/customers/customers.service';
import { NotificationsController } from './modules/notifications/notifications.controller';
import { NotificationsService } from './modules/notifications/notifications.service';
import { FcmService } from './modules/notifications/fcm.service';
import { CatalogService } from './modules/catalog/catalog.service';
import { OrdersService } from './modules/orders/orders.service';
import { DeliveryEffectsService } from './modules/orders/delivery-effects.service';
import { CustomerOrdersController, VendorOrdersController, VendorDeliveriesController } from './modules/orders/orders.controller';
import { CategoriesController } from './modules/categories/categories.controller';
import { AdminCategoryBannersController, VendorCategoryBannersController } from './modules/categories/category-banners.controller';
import { CategoryBannersService } from './modules/categories/category-banners.service';
import { KycController, AdminKycController } from './modules/kyc/kyc.controller';
import { KycService } from './modules/kyc/kyc.service';
import { AuditController } from './modules/audit/audit.controller';
import { VendorsController } from './modules/vendors/vendors.controller';
import { VendorsService } from './modules/vendors/vendors.service';
import { LocalStorageModule } from "./storage/local-storage.module";
import { MediaService } from "./modules/media/media.service";
import { MediaController, AdminMediaController } from "./modules/media/media.controller";
import { AdminAuthController, AdminGuard } from './modules/admin-auth/admin-auth.controller';
import { AdminAuthService } from './modules/admin-auth/admin-auth.service';
import { MiddlewareConsumer, Module, NestModule } from "@nestjs/common";
import { ConfigModule, ConfigService } from "@nestjs/config";
import { ThrottlerGuard, ThrottlerModule } from "@nestjs/throttler";
import { APP_GUARD, APP_INTERCEPTOR } from "@nestjs/core";
import { AppConfigController, AppConfigService, AppVersionGuard } from "./modules/content/app-config";
import { validateEnv } from "./config/env.schema";
import { HealthModule } from "./health/health.module";
import { VersionController } from "./version.controller";
import { RequestIdMiddleware } from "./common/request-id.middleware";
import { HttpLoggerMiddleware } from "./common/http-logger.middleware";
import { PinoLogger } from "./common/logging/pino.logger";
import { PrismaService } from "./prisma/prisma.service";
import { IdempotencyInterceptor } from "./modules/idempotency/idempotency.interceptor";
import { IdempotencyService } from "./modules/idempotency/idempotency.service";
import { IdempotencyTestController } from "./modules/idempotency/idempotency-test.controller";
import { IdempotencyTestService } from "./modules/idempotency/idempotency-test.service";
import { OutboxDispatcherService } from "./outbox/outbox-dispatcher.service";
import { AuthModule } from "./modules/auth/auth.module";
import { AbuseModule } from "./common/abuse/abuse.module";
import { PostgresAbuseState } from "./common/abuse/postgres-abuse-state";
import { PostgresThrottlerStorage } from "./common/abuse/postgres-throttler.storage";

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      validate: validateEnv,
    }),
    ThrottlerModule.forRootAsync({
      imports: [AbuseModule],
      inject: [PostgresAbuseState, ConfigService],
      useFactory: (state: PostgresAbuseState, config: ConfigService) => {
        const ttl = config.getOrThrow<number>("RATE_LIMIT_TTL_SECONDS");
        const limit = config.getOrThrow<number>("RATE_LIMIT_MAX_REQUESTS");
        return { throttlers: [{ ttl: ttl * 1000, limit }],
          storage: new PostgresThrottlerStorage(state, limit) };
      },
    }),
    HealthModule,
    LocalStorageModule,
    AuthModule,
  ],
  // Synthetic mutation fixtures are available only to automated tests.
  controllers: [AdminCategoryBannersController, VendorCategoryBannersController, CustomerExpensesController,AdminPrivacyController, AccountDeletionController, AdminAccountsController, ProfileController, ContentController, AdminContentController, ReportExportsController, ReportsController, VendorDashboardController, CustomerKhataController, VendorKhataController, SalesController, AvailabilityController, SubscriptionSettingsController, VendorSubscriptionsController, CustomerSubscriptionsController, SubscriptionPlansController, PaymentsController, CustomerOrdersController, VendorOrdersController, VendorDeliveriesController, DashboardController, HomeController, DiscoveryController, AddressesController, ManagementController, AdminPlansController, VendorPlansController, CustomersController, CustomerLinksController, NotificationsController, CatalogController, CategoriesController, KycController, AdminKycController, AuditController, VendorsController, MediaController, AdminMediaController, AdminAuthController, VersionController, AppConfigController, ...(process.env.NODE_ENV === "test" ? [IdempotencyTestController] : [])],
  providers: [CategoryBannersService,ExpensesService,ExpiredRetentionService, AdminPrivacyService, PersonalErasureService, AccountDeletionService, AdminAccountsService, AdminPasswordCheck,
    ProfileService,
    ContentService,
    KhataAccess,KhataReadService,VendorKhataService,PersonalKhataService,PaymentClaimsService,PaymentDetailsService,
    SalesService,
    AvailabilityService,
    SubscriptionGenerationService, GenerationClock,
    SubscriptionSettingsService,
    SubscriptionsService, SubscriptionClock,
    PrismaService,
    OrdersService,
    DeliveryEffectsService,
    DashboardService,
    VendorDashboardService,
    ReportsService,
    ReportExportsService,
    HomeService,
    DiscoveryService,
    AddressesService,
    ManagementService,
    PlanEntitlementsService,
    PlanGuard,
    PlansService,
    RegistrationPlanService,
    PlanRemindersService,
    LedgerService,
    PaymentsService,
    LedgerReconciliationService,
    LedgerJobsService,
    CustomersService,
    MediaService,
    VendorsService,
    CatalogService,
    NotificationsService,
    StockAlertsService,
    FcmService,
    KycService,
    AdminAuthService,
    { provide: APP_GUARD, useClass: AdminGuard },
    AppConfigService,
    { provide: APP_GUARD, useClass: AppVersionGuard },
    PinoLogger,
    IdempotencyService,
    IdempotencyTestService,
    OutboxDispatcherService,
    {
      provide: APP_GUARD,
      useClass: ThrottlerGuard,
    },
    {
      provide: APP_INTERCEPTOR,
      useClass: IdempotencyInterceptor,
    },
  ],
})
export class AppModule implements NestModule {
  configure(consumer: MiddlewareConsumer): void {
    consumer.apply(RequestIdMiddleware, HttpLoggerMiddleware).forRoutes("*");
  }
}
