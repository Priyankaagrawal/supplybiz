//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'package:dio/dio.dart';
import 'package:supplybiz_api_client/src/auth/api_key_auth.dart';
import 'package:supplybiz_api_client/src/auth/basic_auth.dart';
import 'package:supplybiz_api_client/src/auth/bearer_auth.dart';
import 'package:supplybiz_api_client/src/auth/oauth.dart';
import 'package:supplybiz_api_client/src/api/account_deletion_api.dart';
import 'package:supplybiz_api_client/src/api/admin_accounts_reports_api.dart';
import 'package:supplybiz_api_client/src/api/admin_auth_api.dart';
import 'package:supplybiz_api_client/src/api/admin_content_api.dart';
import 'package:supplybiz_api_client/src/api/admin_dashboard_api.dart';
import 'package:supplybiz_api_client/src/api/admin_management_api.dart';
import 'package:supplybiz_api_client/src/api/admin_plans_api.dart';
import 'package:supplybiz_api_client/src/api/admin_privacy_api.dart';
import 'package:supplybiz_api_client/src/api/audit_api.dart';
import 'package:supplybiz_api_client/src/api/auth_api.dart';
import 'package:supplybiz_api_client/src/api/catalog_api.dart';
import 'package:supplybiz_api_client/src/api/categories_api.dart';
import 'package:supplybiz_api_client/src/api/category_banners_api.dart';
import 'package:supplybiz_api_client/src/api/configuration_api.dart';
import 'package:supplybiz_api_client/src/api/content_api.dart';
import 'package:supplybiz_api_client/src/api/customer_addresses_api.dart';
import 'package:supplybiz_api_client/src/api/customer_expenses_api.dart';
import 'package:supplybiz_api_client/src/api/customer_home_api.dart';
import 'package:supplybiz_api_client/src/api/customer_khata_api.dart';
import 'package:supplybiz_api_client/src/api/customer_links_api.dart';
import 'package:supplybiz_api_client/src/api/customer_orders_api.dart';
import 'package:supplybiz_api_client/src/api/customer_subscriptions_api.dart';
import 'package:supplybiz_api_client/src/api/discovery_api.dart';
import 'package:supplybiz_api_client/src/api/health_api.dart';
import 'package:supplybiz_api_client/src/api/kyc_api.dart';
import 'package:supplybiz_api_client/src/api/me_api.dart';
import 'package:supplybiz_api_client/src/api/media_api.dart';
import 'package:supplybiz_api_client/src/api/notifications_api.dart';
import 'package:supplybiz_api_client/src/api/profile_api.dart';
import 'package:supplybiz_api_client/src/api/vendor_availability_api.dart';
import 'package:supplybiz_api_client/src/api/vendor_customers_api.dart';
import 'package:supplybiz_api_client/src/api/vendor_dashboard_api.dart';
import 'package:supplybiz_api_client/src/api/vendor_deliveries_api.dart';
import 'package:supplybiz_api_client/src/api/vendor_khata_api.dart';
import 'package:supplybiz_api_client/src/api/vendor_onboarding_api.dart';
import 'package:supplybiz_api_client/src/api/vendor_orders_api.dart';
import 'package:supplybiz_api_client/src/api/vendor_payments_api.dart';
import 'package:supplybiz_api_client/src/api/vendor_plans_api.dart';
import 'package:supplybiz_api_client/src/api/vendor_report_exports_api.dart';
import 'package:supplybiz_api_client/src/api/vendor_reports_api.dart';
import 'package:supplybiz_api_client/src/api/vendor_sales_api.dart';
import 'package:supplybiz_api_client/src/api/vendor_subscription_settings_api.dart';
import 'package:supplybiz_api_client/src/api/vendor_subscriptions_api.dart';
import 'package:supplybiz_api_client/src/api/version_api.dart';

class SupplybizApiClient {
  static const String basePath = r'http://localhost:3000';

  final Dio dio;
  SupplybizApiClient({
    Dio? dio,
    String? basePathOverride,
    List<Interceptor>? interceptors,
  }) : this.dio = dio ??
            Dio(BaseOptions(
              baseUrl: basePathOverride ?? basePath,
              connectTimeout: const Duration(milliseconds: 5000),
              receiveTimeout: const Duration(milliseconds: 3000),
            )) {
    if (interceptors == null) {
      this.dio.interceptors.addAll([
        OAuthInterceptor(),
        BasicAuthInterceptor(),
        BearerAuthInterceptor(),
        ApiKeyAuthInterceptor(),
      ]);
    } else {
      this.dio.interceptors.addAll(interceptors);
    }
  }

  void setOAuthToken(String name, String token) {
    if (this.dio.interceptors.any((i) => i is OAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is OAuthInterceptor)
              as OAuthInterceptor)
          .tokens[name] = token;
    }
  }

  /// Removes the OAuth token associated with the given [name].
  ///
  /// If no [OAuthInterceptor] is registered or no token exists for the given
  /// [name], this method has no effect.
  void removeOAuthToken(String name) {
    if (this.dio.interceptors.any((i) => i is OAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is OAuthInterceptor)
              as OAuthInterceptor)
          .tokens
          .remove(name);
    }
  }

  void setBearerAuth(String name, String token) {
    if (this.dio.interceptors.any((i) => i is BearerAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BearerAuthInterceptor)
              as BearerAuthInterceptor)
          .tokens[name] = token;
    }
  }

  /// Removes the bearer authentication token associated with the given [name].
  ///
  /// If no [BearerAuthInterceptor] is registered or no token exists for the
  /// given [name], this method has no effect.
  void removeBearerAuth(String name) {
    if (this.dio.interceptors.any((i) => i is BearerAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BearerAuthInterceptor)
              as BearerAuthInterceptor)
          .tokens
          .remove(name);
    }
  }

  void setBasicAuth(String name, String username, String password) {
    if (this.dio.interceptors.any((i) => i is BasicAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BasicAuthInterceptor)
              as BasicAuthInterceptor)
          .authInfo[name] = BasicAuthInfo(username, password);
    }
  }

  /// Removes the basic authentication credentials associated with the given [name].
  ///
  /// If no [BasicAuthInterceptor] is registered or no credentials exist for the
  /// given [name], this method has no effect.
  void removeBasicAuth(String name) {
    if (this.dio.interceptors.any((i) => i is BasicAuthInterceptor)) {
      (this.dio.interceptors.firstWhere((i) => i is BasicAuthInterceptor)
              as BasicAuthInterceptor)
          .authInfo
          .remove(name);
    }
  }

  void setApiKey(String name, String apiKey) {
    if (this.dio.interceptors.any((i) => i is ApiKeyAuthInterceptor)) {
      (this
                  .dio
                  .interceptors
                  .firstWhere((element) => element is ApiKeyAuthInterceptor)
              as ApiKeyAuthInterceptor)
          .apiKeys[name] = apiKey;
    }
  }

  /// Removes the API key associated with the given [name].
  ///
  /// If no [ApiKeyAuthInterceptor] is registered or no API key exists for the
  /// given [name], this method has no effect.
  void removeApiKey(String name) {
    if (this.dio.interceptors.any((i) => i is ApiKeyAuthInterceptor)) {
      (this
                  .dio
                  .interceptors
                  .firstWhere((element) => element is ApiKeyAuthInterceptor)
              as ApiKeyAuthInterceptor)
          .apiKeys
          .remove(name);
    }
  }

  /// Get AccountDeletionApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AccountDeletionApi getAccountDeletionApi() {
    return AccountDeletionApi(dio);
  }

  /// Get AdminAccountsReportsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AdminAccountsReportsApi getAdminAccountsReportsApi() {
    return AdminAccountsReportsApi(dio);
  }

  /// Get AdminAuthApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AdminAuthApi getAdminAuthApi() {
    return AdminAuthApi(dio);
  }

  /// Get AdminContentApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AdminContentApi getAdminContentApi() {
    return AdminContentApi(dio);
  }

  /// Get AdminDashboardApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AdminDashboardApi getAdminDashboardApi() {
    return AdminDashboardApi(dio);
  }

  /// Get AdminManagementApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AdminManagementApi getAdminManagementApi() {
    return AdminManagementApi(dio);
  }

  /// Get AdminPlansApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AdminPlansApi getAdminPlansApi() {
    return AdminPlansApi(dio);
  }

  /// Get AdminPrivacyApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AdminPrivacyApi getAdminPrivacyApi() {
    return AdminPrivacyApi(dio);
  }

  /// Get AuditApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AuditApi getAuditApi() {
    return AuditApi(dio);
  }

  /// Get AuthApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  AuthApi getAuthApi() {
    return AuthApi(dio);
  }

  /// Get CatalogApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  CatalogApi getCatalogApi() {
    return CatalogApi(dio);
  }

  /// Get CategoriesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  CategoriesApi getCategoriesApi() {
    return CategoriesApi(dio);
  }

  /// Get CategoryBannersApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  CategoryBannersApi getCategoryBannersApi() {
    return CategoryBannersApi(dio);
  }

  /// Get ConfigurationApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  ConfigurationApi getConfigurationApi() {
    return ConfigurationApi(dio);
  }

  /// Get ContentApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  ContentApi getContentApi() {
    return ContentApi(dio);
  }

  /// Get CustomerAddressesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  CustomerAddressesApi getCustomerAddressesApi() {
    return CustomerAddressesApi(dio);
  }

  /// Get CustomerExpensesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  CustomerExpensesApi getCustomerExpensesApi() {
    return CustomerExpensesApi(dio);
  }

  /// Get CustomerHomeApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  CustomerHomeApi getCustomerHomeApi() {
    return CustomerHomeApi(dio);
  }

  /// Get CustomerKhataApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  CustomerKhataApi getCustomerKhataApi() {
    return CustomerKhataApi(dio);
  }

  /// Get CustomerLinksApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  CustomerLinksApi getCustomerLinksApi() {
    return CustomerLinksApi(dio);
  }

  /// Get CustomerOrdersApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  CustomerOrdersApi getCustomerOrdersApi() {
    return CustomerOrdersApi(dio);
  }

  /// Get CustomerSubscriptionsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  CustomerSubscriptionsApi getCustomerSubscriptionsApi() {
    return CustomerSubscriptionsApi(dio);
  }

  /// Get DiscoveryApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  DiscoveryApi getDiscoveryApi() {
    return DiscoveryApi(dio);
  }

  /// Get HealthApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  HealthApi getHealthApi() {
    return HealthApi(dio);
  }

  /// Get KycApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  KycApi getKycApi() {
    return KycApi(dio);
  }

  /// Get MeApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  MeApi getMeApi() {
    return MeApi(dio);
  }

  /// Get MediaApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  MediaApi getMediaApi() {
    return MediaApi(dio);
  }

  /// Get NotificationsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  NotificationsApi getNotificationsApi() {
    return NotificationsApi(dio);
  }

  /// Get ProfileApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  ProfileApi getProfileApi() {
    return ProfileApi(dio);
  }

  /// Get VendorAvailabilityApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  VendorAvailabilityApi getVendorAvailabilityApi() {
    return VendorAvailabilityApi(dio);
  }

  /// Get VendorCustomersApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  VendorCustomersApi getVendorCustomersApi() {
    return VendorCustomersApi(dio);
  }

  /// Get VendorDashboardApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  VendorDashboardApi getVendorDashboardApi() {
    return VendorDashboardApi(dio);
  }

  /// Get VendorDeliveriesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  VendorDeliveriesApi getVendorDeliveriesApi() {
    return VendorDeliveriesApi(dio);
  }

  /// Get VendorKhataApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  VendorKhataApi getVendorKhataApi() {
    return VendorKhataApi(dio);
  }

  /// Get VendorOnboardingApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  VendorOnboardingApi getVendorOnboardingApi() {
    return VendorOnboardingApi(dio);
  }

  /// Get VendorOrdersApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  VendorOrdersApi getVendorOrdersApi() {
    return VendorOrdersApi(dio);
  }

  /// Get VendorPaymentsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  VendorPaymentsApi getVendorPaymentsApi() {
    return VendorPaymentsApi(dio);
  }

  /// Get VendorPlansApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  VendorPlansApi getVendorPlansApi() {
    return VendorPlansApi(dio);
  }

  /// Get VendorReportExportsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  VendorReportExportsApi getVendorReportExportsApi() {
    return VendorReportExportsApi(dio);
  }

  /// Get VendorReportsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  VendorReportsApi getVendorReportsApi() {
    return VendorReportsApi(dio);
  }

  /// Get VendorSalesApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  VendorSalesApi getVendorSalesApi() {
    return VendorSalesApi(dio);
  }

  /// Get VendorSubscriptionSettingsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  VendorSubscriptionSettingsApi getVendorSubscriptionSettingsApi() {
    return VendorSubscriptionSettingsApi(dio);
  }

  /// Get VendorSubscriptionsApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  VendorSubscriptionsApi getVendorSubscriptionsApi() {
    return VendorSubscriptionsApi(dio);
  }

  /// Get VersionApi instance, base route and serializer can be overridden by a given but be careful,
  /// by doing that all interceptors will not be executed
  VersionApi getVersionApi() {
    return VersionApi(dio);
  }
}
