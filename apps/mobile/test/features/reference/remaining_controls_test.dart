import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:supplybiz_mobile/core/widgets/remaining_reference.dart';

void main() {
  testWidgets('T-228 existing Save stays tappable above the keyboard',
      (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    t.view.viewInsets = const FakeViewPadding(bottom: 280);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetViewInsets);
    var pressed = 0;
    await t.pumpWidget(MaterialApp(
        theme: sbLightTheme(const Locale('en')),
        localizationsDelegates: SbLocalizations.delegates,
        supportedLocales: SbLocalizations.supportedLocales,
        home: Scaffold(
            body: Column(children: [
          const Expanded(child: SizedBox()),
          RemainingFooter(
              child: SbButton(label: 'Save', onPressed: () => pressed++))
        ]))));
    await t.pumpAndSettle();
    expect(t.getBottomRight(find.byType(RemainingFooter)).dy,
        lessThanOrEqualTo(564));
    await t.tap(find.text('Save'));
    expect(pressed, 1);
    expect(t.takeException(), isNull);
  });
  testWidgets(
      'T-228 button appearance is opt-in; original callbacks and disabled state remain',
      (t) async {
    var pressed = 0;
    Widget app({bool reference = false, bool disabled = false}) => MaterialApp(
        theme: sbLightTheme(const Locale('en')),
        localizationsDelegates: SbLocalizations.delegates,
        supportedLocales: SbLocalizations.supportedLocales,
        home: Scaffold(
            body: reference
                ? SbButtonAppearance(
                    gradient: remainingGradient,
                    radius: 12,
                    child: SbButton(
                        label: 'Action',
                        onPressed: disabled ? null : () => pressed++))
                : SbButton(label: 'Action', onPressed: () => pressed++)));
    await t.pumpWidget(app());
    await t.pumpAndSettle();
    final defaultGradient = find.byWidgetPredicate((w) =>
        w is DecoratedBox &&
        w.decoration is BoxDecoration &&
        (w.decoration as BoxDecoration).gradient == SbColors.buttonGradient);
    expect(defaultGradient, findsOneWidget);
    await t.tap(find.text('Action'));
    expect(pressed, 1);
    await t.pumpWidget(app(reference: true));
    await t.pumpAndSettle();
    expect(
        find.byWidgetPredicate((w) =>
            w is DecoratedBox &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).gradient == remainingGradient),
        findsOneWidget);
    await t.tap(find.text('Action'));
    expect(pressed, 2);
    await t.pumpWidget(app(reference: true, disabled: true));
    await t.pumpAndSettle();
    expect(t.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    expect(t.takeException(), isNull);
  });

  testWidgets('T-228 footer expands its existing action and preserves callback',
      (t) async {
    var pressed = 0;
    await t.pumpWidget(MaterialApp(
        theme: sbLightTheme(const Locale('en')),
        localizationsDelegates: SbLocalizations.delegates,
        supportedLocales: SbLocalizations.supportedLocales,
        home: Scaffold(
            body: Column(children: [
          const Expanded(child: SizedBox()),
          RemainingFooter(
              child: SbButton(label: 'Save', onPressed: () => pressed++))
        ]))));
    final action = t.widget<SbButton>(find.byType(SbButton));
    expect(action.size, SbButtonSize.large);
    await t.tap(find.text('Save'));
    expect(pressed, 1);
    expect(t.takeException(), isNull);
  });
}
