import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import '../l10n/l10n.dart';

/// Presentation-only grouping for dense business screens. Callers own all state.
class CompactSection extends StatelessWidget {
  const CompactSection(
      {required this.children, this.title, this.details, super.key})
      : assert(details == null || title != null);
  final String? title;
  final List<Widget> children;
  final List<Widget>? details;
  @override
  Widget build(BuildContext context) => SbPanel(
          title: details == null ? title : null,
          gap: 8,
          padding: 12,
          children: [
            if (details != null)
              CompactDetailsHeader(title: title!, details: details!),
            ...children,
          ]);
}

/// A compact section title with a link to presentation-only information.
class CompactDetailsHeader extends StatelessWidget {
  const CompactDetailsHeader(
      {required this.title, required this.details, super.key});
  final String title;
  final List<Widget> details;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Row(children: [
      Expanded(
          child: Semantics(
              header: true,
              child:
                  Text(title, style: Theme.of(context).textTheme.titleMedium))),
      const SizedBox(width: 12),
      TextButton(
          style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: EdgeInsets.zero,
              foregroundColor: SbColors.primaryStrong),
          onPressed: () => showDialog<void>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                      scrollable: true,
                      title: Text(l.uiDetails),
                      content: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          spacing: 12,
                          children: details),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.of(dialogContext).pop(),
                            child: Text(l.onboardingClose))
                      ])),
          child: Text(l.uiDetails,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  decoration: TextDecoration.underline))),
    ]);
  }
}

/// Paired controls share a row only when both labels remain readable.
class CompactControlPair extends StatelessWidget {
  const CompactControlPair(
      {required this.first, required this.second, super.key});
  final Widget first, second;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
      builder: (context, box) => box.maxWidth >= 300 &&
              MediaQuery.textScalerOf(context).scale(14) <= 21
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [Expanded(child: first), Expanded(child: second)])
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [first, second]));
}

/// Essential empty-state text without a large decorative illustration.
class CompactEmpty extends StatelessWidget {
  const CompactEmpty(
      {required this.message, this.icon = Icons.inbox_outlined, super.key});
  final String message;
  final IconData icon;
  @override
  Widget build(BuildContext context) => CompactSection(children: [
        Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ExcludeSemantics(
                  child:
                      Icon(icon, size: 22, color: SbColors.onSurfaceVariant)),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(message,
                      style: Theme.of(context).textTheme.bodyMedium)),
            ])),
      ]);
}
