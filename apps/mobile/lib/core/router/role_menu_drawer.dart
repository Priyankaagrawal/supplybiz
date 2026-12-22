import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';
import '../l10n/l10n.dart';
import '../../features/home/home_dashboard_widgets.dart' show SupplyBrand;
import 'guards.dart';
import 'routes.dart';

/// Shared presentation with role-specific destinations; routes retain their guards.
class RoleMenuDrawer extends StatelessWidget {
  const RoleMenuDrawer(
      {required this.role, this.onRefresh, this.footer, super.key});
  final AppRole role;
  final VoidCallback? onRefresh;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget item(String title, IconData icon, VoidCallback action) => SbMenuRow(
        title: title,
        icon: icon,
        onTap: () {
          Navigator.pop(context);
          action();
        });
    Widget route(String title, IconData icon, String path,
            {bool branch = false}) =>
        item(title, icon,
            () => branch ? context.go(path) : context.push<void>(path));
    return Drawer(
        child: SafeArea(
            child: ListView(
      padding: SbInsets.screen,
      children: [
        Padding(
            padding: SbInsets.card,
            child: SupplyBrand(
                supply: l.refSupply,
                biz: l.refBiz,
                tagline: l.dashboardTagline)),
        if (role == AppRole.customer) ...[
          route(l.navHome, Icons.home_outlined,
              const CustomerHomeRoute().location,
              branch: true),
          route(l.navOrders, Icons.receipt_long_outlined,
              const CustomerOrdersRoute().location,
              branch: true),
          route(l.dashSubscriptions, Icons.event_repeat,
              const CustomerSubscriptionsRoute().location,
              branch: true),
          route(l.navKhatabook, Icons.menu_book_outlined,
              const CustomerKhataRoute().location,
              branch: true),
          route(l.navExpenses, Icons.account_balance_wallet_outlined,
              const CustomerExpensesRoute().location,
              branch: true),
          route(l.navServices, Icons.grid_view,
              const CustomerServicesRoute().location,
              branch: true),
          route(l.navProfile, Icons.person_outline,
              const CustomerProfileRoute().location,
              branch: true),
          const Divider(),
          route(l.refAddVendor, Icons.add_business_outlined,
              const CustomerDiscoveryRoute().location),
          route(l.dashboardPlaceOrder, Icons.add,
              const CustomerDiscoveryRoute().location),
          route(l.refAddSubscription, Icons.event_repeat,
              const CustomerDiscoveryRoute(subscription: true).location),
          route(l.refRepeatOrder, Icons.refresh,
              '${const CustomerOrdersRoute().location}?tab=DELIVERED',
              branch: true),
          route(l.discoveryFavorites, Icons.favorite_outline,
              const CustomerFavoritesRoute().location),
          route(l.dashboardAddresses, Icons.location_on_outlined,
              const CustomerAddressesRoute().location),
        ] else ...[
          route(
              l.navHome, Icons.home_outlined, const VendorHomeRoute().location,
              branch: true),
          route(l.navOrders, Icons.receipt_long_outlined,
              const VendorOrdersRoute().location,
              branch: true),
          route(l.navProducts, Icons.inventory_2_outlined,
              const VendorProductsRoute().location,
              branch: true),
          route(l.navCustomers, Icons.people_outline,
              const VendorCustomersRoute().location,
              branch: true),
          const Divider(),
          route(l.dashSubscriptions, Icons.event_repeat,
              '/vendor/orders?tab=subscriptions',
              branch: true),
          route(l.dashDeliveries, Icons.local_shipping_outlined,
              '/vendor/deliveries'),
          route(l.khataTitle, Icons.menu_book_outlined, '/vendor/khata'),
          route(l.khataPayments, Icons.payments_outlined, '/vendor/payments'),
          route(l.salesTitle, Icons.point_of_sale_outlined, '/vendor/sales'),
          route(l.availabilityTitle, Icons.event_available_outlined,
              '/vendor/availability'),
          route(l.areaTitle, Icons.map_outlined,
              const ServiceAreaRoute().location),
          route(l.dashReports, Icons.bar_chart_outlined, '/vendor/reports'),
          route(l.dashPlans, Icons.workspace_premium_outlined, '/vendor/plans'),
          route(l.dashVendorSettings, Icons.storefront_outlined,
              '/vendor/settings'),
        ],
        route(l.dashHelp, Icons.help_outline, '/account/help'),
        route(l.routeSettings, Icons.settings_outlined,
            const CommonRoute(CommonPage.settings).location),
        if (onRefresh != null) item(l.homeRefresh, Icons.refresh, onRefresh!),
        if (footer != null) footer!,
      ],
    )));
  }
}
