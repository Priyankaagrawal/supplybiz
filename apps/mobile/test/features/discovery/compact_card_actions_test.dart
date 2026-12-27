import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supplybiz_mobile/core/widgets/customer_reference.dart';
import 'package:supplybiz_mobile/features/checkout/new_order_page.dart';
import '../customers/reference_management_screens_test.dart' as reference;
import 'discovery_fixture.dart' show vendorId;
import '../addresses/addresses_test.dart' show reveal;

void main() {
  for (final screen in ['customer-vendors', 'customer-order-create']) {
    for (final spec in [
      (320.0, 1.0),
      (390.0, 1.0),
      (320.0, 2.0),
      (840.0, 1.0)
    ]) {
      testWidgets('compact upper card icons $screen ${spec.$1}/${spec.$2}',
          (t) async {
        t.view.physicalSize = Size(spec.$1, 1000);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        final app = await reference.managementApp(t, screen, spec.$2);
        await t.pumpWidget(reference.managementShell(app, screen));
        await t.pumpAndSettle();
        await reveal(
            t,
            find.byWidgetPredicate((w) =>
                w is CustomerCardAction &&
                w.label ==
                    (screen == 'customer-vendors'
                        ? 'View vendor'
                        : 'Add to cart')));
        final actions = find.byType(CustomerCardAction);
        expect(actions,
            screen == 'customer-vendors' ? findsNWidgets(2) : findsOneWidget);
        for (final element in actions.evaluate()) {
          final action = element.widget as CustomerCardAction;
          final finder = find.byWidget(action);
          expect(t.getSize(finder), const Size(48, 48));
          expect(find.byTooltip(action.label), findsOneWidget);
        }
        if (screen == 'customer-vendors') {
          final card = find.byType(CustomerReferenceVendorCard).first;
          expect(t.getTopLeft(actions.first).dy,
              closeTo(t.getTopLeft(card).dy + 10, 1));
          if (spec.$1 == 390 && spec.$2 == 1) {
            expect(t.getTopLeft(actions.first).dy,
                closeTo(t.getTopLeft(actions.last).dy, 1));
            expect(t.getSize(card).height, lessThan(165));
          }
        } else {
          final card = find.byType(CustomerReferenceProductCard).first;
          expect(t.getTopLeft(actions.first).dy,
              closeTo(t.getTopLeft(card).dy + 10, 1));
        }
        expect(t.takeException(), isNull);
      });
    }
  }
  testWidgets('selected vendor has both product icons in its upper card row',
      (t) async {
    t.view.physicalSize = const Size(390, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final scope = await reference.managementApp(t, 'customer-order-create', 1)
        as ProviderScope;
    final base = scope.child as MaterialApp;
    final app = ProviderScope(
        overrides: scope.overrides,
        child: MaterialApp(
            theme: base.theme,
            builder: base.builder,
            localizationsDelegates: base.localizationsDelegates,
            supportedLocales: base.supportedLocales,
            home: const NewOrderPage(id: vendorId, showVendorDetails: true)));
    await t.pumpWidget(reference.managementShell(app, 'customer-order-create'));
    await t.pumpAndSettle();
    final actions = find.byType(CustomerCardAction);
    expect(actions, findsNWidgets(2));
    expect(t.getTopLeft(actions.first).dy,
        closeTo(t.getTopLeft(actions.last).dy, 1));
    expect(t.takeException(), isNull);
  });
}
