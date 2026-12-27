import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/widgets/customer_account_reference.dart';
import '../../core/widgets/customer_reference.dart';

class CustomerSubscriptionActionPage extends StatelessWidget {
  const CustomerSubscriptionActionPage(
      {required this.title,
      required this.content,
      required this.actions,
      super.key});
  final Widget title, content;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) => Dialog.fullscreen(
      child: CustomerAccountReferenceFrame(
          appBar: SbAppBar(title: title),
          body: SafeArea(
              child: SbListView(padding: SbInsets.screen, children: [
            content,
            if (actions.isNotEmpty)
              Align(alignment: Alignment.centerRight, child: actions.first),
            if (actions.length > 1)
              TextButtonTheme(
                  data: TextButtonThemeData(
                      style: TextButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          foregroundColor: Colors.white,
                          backgroundColor: customerReferenceOrange,
                          shape: const StadiumBorder(),
                          textStyle: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800))),
                  child: actions.last),
          ]))));
}
