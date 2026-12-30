import 'package:flutter/material.dart';
import '../tokens/sb_tokens.dart';

/// A stable external label: it never floats across a border or into a value.
/// The original field remains the child, retaining its controller, key,
/// validation, focus, input limits, selection and interaction semantics.
class SbFieldLabel extends StatelessWidget {
  SbFieldLabel(
      {required this.label,
      required this.child,
      this.controller,
      this.maxLength,
      this.showLabel = true,
      this.showCounter = true,
      Key? key})
      : super(
            key: key ?? (child.key == null ? null : ValueKey<Key>(child.key!)));
  final String? label;
  final Widget child;
  final TextEditingController? controller;
  final int? maxLength;
  final bool showLabel;
  final bool showCounter;

  /// Let uncontrolled fields keep Flutter's original counter; controlled fields
  /// can display the same count beside their label without a separate row.
  static String? counterText(TextEditingController? controller) =>
      controller == null ? null : '';

  static TextStyle? valueStyle(BuildContext context) =>
      Theme.of(context).textTheme.bodyLarge;

  @override
  Widget build(BuildContext context) {
    if (label == null) return child;
    Widget content(String? count) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (showLabel) ...[
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                  child: ExcludeSemantics(
                      child: Text(label!,
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(
                                  color: SbColors.onSurface,
                                  fontWeight: FontWeight.w700)))),
              if (count != null) ...[
                const SizedBox(width: 8),
                Text(count,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: SbColors.onSurface, fontWeight: FontWeight.w600))
              ],
            ]),
            const SizedBox(height: 4),
          ],
          Semantics(label: showLabel ? label : null, child: child),
        ]));
    if (showLabel &&
        showCounter &&
        controller != null &&
        maxLength != null &&
        maxLength! >= 0) {
      return ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller!,
          builder: (context, value, _) =>
              content('${value.text.characters.length}/$maxLength'));
    }
    return content(null);
  }
}
