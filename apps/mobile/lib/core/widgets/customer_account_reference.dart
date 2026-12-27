import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'customer_reference.dart';

/// Scoped to the supplied account/subscription references; other screens keep their theme.
class CustomerAccountReferenceFrame extends StatelessWidget {
  const CustomerAccountReferenceFrame(
      {required this.appBar, required this.body, super.key});
  final SbAppBar appBar;
  final Widget body;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), t = theme.textTheme;
    return Theme(
        data: theme.copyWith(
            textTheme: t.copyWith(
          titleLarge: t.titleLarge?.copyWith(
              fontSize: 22, fontWeight: FontWeight.w900, height: 1.15),
          titleMedium: t.titleMedium?.copyWith(
              fontSize: 18, fontWeight: FontWeight.w800, height: 1.2),
          titleSmall: t.titleSmall?.copyWith(
              fontSize: 17, fontWeight: FontWeight.w800, height: 1.2),
          bodyMedium: t.bodyMedium?.copyWith(fontSize: 14, height: 1.25),
          bodySmall: t.bodySmall?.copyWith(fontSize: 13, height: 1.25),
        )),
        child: CustomerReferenceFrame(
            appBar: appBar,
            body: DecoratedBox(
                decoration: const BoxDecoration(
                    gradient: LinearGradient(
                        colors: [Color(0xFFFF8A00), Color(0xFFFF3600)])),
                child: ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(24)),
                    child: ColoredBox(
                        color: Colors.white,
                        child: Builder(builder: (context) {
                          final current = Theme.of(context);
                          return Theme(
                              data: current.copyWith(
                                  cardTheme: current.cardTheme.copyWith(
                                      elevation: .6,
                                      shadowColor: const Color(0x16000000))),
                              child: body);
                        }))))));
  }
}
