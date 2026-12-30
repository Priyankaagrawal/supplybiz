import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/onboarding/onboarding_controller.dart';
import '../../features/onboarding/vendor_registration_page.dart';

import 'deep_links.dart';
import 'routes.dart';
import 'routing_controller.dart';
import 'guards.dart';
import '../../features/deliveries/deliveries_pages.dart';
import '../../features/subscriptions/vendor_subscriptions_pages.dart';
import '../../features/subscriptions/customer_subscriptions_pages.dart';
import '../../features/availability/availability_page.dart';
import '../../features/sales/sales_page.dart';
import '../../features/khata/vendor_khata_page.dart';
import '../../features/khata/customer_khata_page.dart';
import '../../features/dashboard/dashboard_destinations.dart';
import '../../features/orders/orders_pages.dart';
import '../../features/plans/plans_page.dart';
import '../../features/reports/reports_page.dart';
import '../../features/settings/vendor_settings_page.dart';
import '../../features/onboarding/onboarding_pages.dart';
import '../../features/profile/profile_pages.dart';
import '../../features/help/help_page.dart';
import '../../features/customers/vendor_order_page.dart';

GoRouter createAppRouter(RoutingController controller,
        {String? initialLocation}) =>
    GoRouter(
      navigatorKey: rootNavigatorKey,
      routes: [
        GoRoute(
            path: '/vendor/customers/:id/order/new',
            builder: (_, state) => VendorCustomerOrderPage(
                state.pathParameters['id']!,
                key: ValueKey(state.pathParameters['id']))),
        GoRoute(
            path: '/account/help',
            builder: (_, __) => HelpPage(
                vendor: controller.access.activeRole == AppRole.vendor)),
        GoRoute(
            path: '/account/profile',
            builder: (_, __) => const AccountProfilePage()),
        GoRoute(
            path: '/account/profile/edit',
            builder: (_, __) => const AccountProfilePage(section: 'edit')),
        GoRoute(
            path: '/account/settings',
            builder: (_, __) => const AccountProfilePage(section: 'settings')),
        GoRoute(
            path: '/account/about',
            builder: (_, __) => const ProfileAboutPage()),
        GoRoute(
            path: '/account/legal/:type',
            builder: (_, s) =>
                ProfileLegalPage(type: s.pathParameters['type']!)),
        GoRoute(
            path: '/vendor/settings',
            builder: (_, __) => const VendorSettingsPage()),
        GoRoute(
            path: '/vendor/settings/business',
            builder: (_, __) => const VendorSettingsPage(section: 'business')),
        GoRoute(
            path: '/vendor/settings/delivery',
            builder: (_, __) => const VendorSettingsPage(section: 'delivery')),
        GoRoute(
            path: '/vendor/settings/kyc',
            builder: (_, __) => Consumer(
                builder: (context, ref, _) => OnboardingPage(
                    reverification:
                        ref.watch(onboardingProvider).submission != null,
                    kycOnly: true))),
        GoRoute(
            path: '/vendor/registration-profile',
            builder: (_, __) =>
                const VendorRegistrationPage(optionalProfile: true)),
        GoRoute(
            path: '/vendor/reports',
            builder: (_, s) => ReportsPage(
                initialDate:
                    orderFilterDate(s.uri.queryParameters['date'] ?? '') == null
                        ? null
                        : s.uri.queryParameters['date'])),
        GoRoute(path: '/vendor/plans', builder: (_, __) => const PlansPage()),
        GoRoute(
            path: '/vendor/products/new',
            builder: (_, __) => const DashboardProductNewPage()),
        GoRoute(
            path: '/vendor/dashboard-milk',
            builder: (_, __) => const DashboardListPage(milk: true)),
        GoRoute(
            path: '/vendor/dashboard-customers',
            builder: (_, __) => const DashboardListPage(milk: false)),
        GoRoute(
            path: '/vendor/dashboard-orders',
            builder: (_, s) {
              final filter = s.uri.queryParameters['filter'],
                  day = s.uri.queryParameters['date'];
              return VendorOrdersPage(
                  key: ValueKey(s.uri.toString()),
                  initialFilter:
                      const {'ALL', 'PENDING', 'DELIVERED'}.contains(filter)
                          ? filter
                          : 'ALL',
                  initialDate: day == null ? null : orderFilterDate(day));
            }),
        GoRoute(
            path: '/customer/personal-khata/:id',
            builder: (_, s) =>
                CustomerKhataPage(scope: 'personal:${s.pathParameters['id']}')),
        GoRoute(
            path: '/vendor/khata', builder: (_, __) => const VendorKhataPage()),
        GoRoute(
            path: '/vendor/khata/:id',
            builder: (_, s) => VendorKhataPage(id: s.pathParameters['id']!)),
        GoRoute(
            path: '/vendor/payments',
            builder: (_, __) => const VendorKhataPage(paymentsOnly: true)),
        GoRoute(path: '/vendor/sales', builder: (_, __) => const SalesPage()),
        GoRoute(
            path: '/vendor/availability',
            builder: (_, __) => const AvailabilityPage()),
        GoRoute(
            path: '/customer/subscriptions',
            redirect: (_, __) => '/customer/orders/subscriptions'),
        GoRoute(
            path: '/customer/vendors/:id/subscription-plans',
            builder: (_, s) => CustomerSubscriptionPlansPage(
                vendorId: s.pathParameters['id']!)),
        GoRoute(
            path: '/vendor/subscriptions',
            redirect: (_, __) => '/vendor/orders?tab=subscriptions'),
        GoRoute(
            path: '/vendor/customers/subscriptions/:id',
            redirect: (_, state) =>
                '/vendor/orders/subscriptions/${Uri.encodeComponent(state.pathParameters['id']!)}'),
        GoRoute(
            path: '/vendor/subscription-settings',
            builder: (_, __) => const VendorSubscriptionSettingsPage()),
        GoRoute(
            path: '/vendor/deliveries',
            builder: (_, __) => const DeliveriesPage()),
        GoRoute(
            path: '/vendor/sync-queue',
            builder: (_, __) => const DeliveriesPage(queueOnly: true)),
        ...$appRoutes,
      ],
      initialLocation: initialLocation ?? const SplashRoute().location,
      refreshListenable: controller,
      debugLogDiagnostics: false,
      onException: (context, state, router) {
        controller.openLink(state.uri.toString());
        router.go(controller.access.home);
      },
      redirect: (context, state) {
        final id = state.pathParameters['id'];
        final productId = state.pathParameters['productId'];
        final invalidId = (id != null && !DeepLinkParser.uuid.hasMatch(id)) ||
            (productId != null && !DeepLinkParser.uuid.hasMatch(productId));
        final page = state.pathParameters['page'];
        final step = state.pathParameters['step'];
        final kind = state.pathParameters['kind'];
        final unknownLink =
            kind != null && !{'o', 'v', 's', 'khata'}.contains(kind);
        final invalidPage = page != null &&
            !{'update', 'legal', 'notifications', 'settings', 'switch-role'}
                .contains(page);
        final invalidStep = step != null &&
            !{'category', 'business', 'kyc', 'status'}.contains(step);
        return controller.redirect(state.uri,
            unknown: state.error != null ||
                invalidId ||
                invalidPage ||
                invalidStep ||
                unknownLink);
      },
    );
