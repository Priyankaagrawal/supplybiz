import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:supplybiz_mobile/core/l10n/l10n.dart';
import 'package:supplybiz_mobile/core/router/guards.dart';
import 'package:supplybiz_mobile/core/router/role_menu_drawer.dart';

void main() {
  for (final role in [AppRole.customer, AppRole.vendor]) {
    testWidgets(
        'T-203 shared ${role.name} drawer keeps Orders reachable at 200%',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 1000);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPhysicalSize);
      final path = '/${role.name}/orders';
      final router = GoRouter(routes: [
        GoRoute(
            path: '/',
            builder: (_, __) => Scaffold(
                appBar: AppBar(),
                drawer: RoleMenuDrawer(role: role),
                body: const Text('Home'))),
        GoRoute(
            path: path,
            builder: (_, __) =>
                const Scaffold(body: Text('Orders destination'))),
      ]);
      addTearDown(router.dispose);
      await t.pumpWidget(MaterialApp.router(
          routerConfig: router,
          theme: sbLightTheme(const Locale('en')),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...SbLocalizations.delegates
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(2)),
              child: child!)));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Open navigation menu'));
      await t.pumpAndSettle();
      final orders = find.widgetWithText(SbMenuRow, 'Orders');
      await t.ensureVisible(orders);
      await t.tap(orders);
      await t.pumpAndSettle();
      expect(find.text('Orders destination'), findsOneWidget);
      expect(find.byType(Drawer), findsNothing);
      expect(t.takeException(), isNull);
    });
  }
}
