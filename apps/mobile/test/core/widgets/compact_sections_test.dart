import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supplybiz_mobile/core/l10n/l10n.dart';
import 'package:supplybiz_mobile/core/widgets/compact_sections.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets('TC-206 Details dialog opens, scrolls and closes at $scale',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 640);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPhysicalSize);
      await t.pumpWidget(MaterialApp(
          theme: sbLightTheme(const Locale('en')),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...SbLocalizations.delegates
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!),
          home: Scaffold(
              body: SafeArea(
                  child: CompactSection(title: 'Deliveries running', details: [
            for (var i = 0; i < 20; i++) Text('Information paragraph $i')
          ], children: const [
            Text('Existing actions remain here')
          ])))));
      await t.pumpAndSettle();
      final link = find.widgetWithText(TextButton, 'Details');
      expect(t.getSize(link).height, greaterThanOrEqualTo(48));
      expect(t.getSize(link).width, greaterThanOrEqualTo(48));
      expect(find.text('Information paragraph 0'), findsNothing);
      final originalTitlePosition =
          t.getTopLeft(find.text('Deliveries running'));
      await t.tap(link);
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Information paragraph 0'), findsOneWidget);
      await t.scrollUntilVisible(find.text('Information paragraph 19'), 300,
          scrollable: find
              .descendant(
                  of: find.byType(AlertDialog),
                  matching: find.byType(Scrollable))
              .first);
      await t.pumpAndSettle();
      expect(
          find.text('Information paragraph 19').hitTestable(), findsOneWidget);
      await t.tap(find.widgetWithText(TextButton, 'Close'));
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(
          t.getTopLeft(find.text('Deliveries running')), originalTitlePosition);
      expect(find.text('Existing actions remain here'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
