import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Visual framing only. Callers retain all actions, content and state guards.
class ReferenceSectionBanner extends StatelessWidget {
  const ReferenceSectionBanner(
      {required this.title,
      required this.subtitle,
      required this.icon,
      this.action,
      super.key});
  final String title, subtitle;
  final IconData icon;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          gradient: SbColors.headerGradient,
          borderRadius: BorderRadius.circular(22)),
      child: LayoutBuilder(builder: (context, box) {
        final heading =
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ExcludeSemantics(
              child: Icon(icon, size: 34, color: SbColors.surface)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                Semantics(
                    header: true,
                    child: Text(title,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(color: SbColors.surface))),
                Text(subtitle,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: SbColors.surface)),
              ])),
        ]);
        if (action == null) return heading;
        if (box.maxWidth >= 320 &&
            MediaQuery.textScalerOf(context).scale(14) <= 17) {
          return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Row(children: [
                  ExcludeSemantics(
                      child: Icon(icon, size: 30, color: SbColors.surface)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Semantics(
                          header: true,
                          child: Text(title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(color: SbColors.surface)))),
                  const SizedBox(width: 10),
                  action!,
                ]),
                Text(subtitle,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: SbColors.surface)),
              ]);
        }
        if (box.maxWidth >= 580 &&
            MediaQuery.textScalerOf(context).scale(14) <= 21) {
          return Row(children: [
            Expanded(child: heading),
            const SizedBox(width: 16),
            action!
          ]);
        }
        return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              heading,
              Align(alignment: AlignmentDirectional.centerEnd, child: action!)
            ]);
      }));
}

/// Category artwork is decorative; product names/prices always come from callers.
class ReferenceWaterArt extends StatelessWidget {
  const ReferenceWaterArt(
      {this.single = false, this.bottles = false, super.key});
  final bool single, bottles;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
      child: Image.asset(
          bottles
              ? 'assets/reference/water-bottles.png'
              : single
                  ? 'assets/reference/water-can.png'
                  : 'assets/reference/water-cans.png',
          fit: BoxFit.contain));
}

class ReferencePhotoControls extends StatelessWidget {
  const ReferencePhotoControls(
      {required this.photo, required this.controls, super.key});
  final Widget photo;
  final List<Widget> controls;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final image = Container(
            width: 104,
            height: 112,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: SbColors.infoContainer.withValues(alpha: .35),
                borderRadius: BorderRadius.circular(20)),
            child: photo);
        final actions = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: controls);
        return box.maxWidth >= 320 &&
                MediaQuery.textScalerOf(context).scale(14) <= 21
            ? Row(children: [
                image,
                const SizedBox(width: 16),
                Expanded(child: actions)
              ])
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                    Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: image),
                    actions
                  ]);
      });
}

/// Keep catalog actions compact, while large text receives the full card width.
class ReferenceProductLayout extends StatelessWidget {
  const ReferenceProductLayout(
      {required this.photo,
      required this.information,
      required this.actions,
      super.key});
  final Widget photo, information;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final largeText = MediaQuery.textScalerOf(context).scale(14) > 21;
        if (box.maxWidth >= 320 && !largeText) {
          return Row(children: [
            photo,
            const SizedBox(width: 12),
            Expanded(child: information),
            const SizedBox(width: 8),
            SizedBox(
                width: 96,
                child: Wrap(alignment: WrapAlignment.center, children: actions))
          ]);
        }
        return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              if (largeText) ...[
                Align(
                    alignment: AlignmentDirectional.centerStart, child: photo),
                information
              ] else
                Row(children: [
                  photo,
                  const SizedBox(width: 12),
                  Expanded(child: information)
                ]),
              Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Wrap(children: actions)),
            ]);
      });
}

class ReferenceBusinessBanner extends StatelessWidget {
  const ReferenceBusinessBanner(
      {required this.title,
      required this.subtitle,
      required this.water,
      this.photo,
      super.key});
  final String title, subtitle;
  final bool water;
  final Widget? photo;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [
            SbColors.primaryContainer,
            SbColors.peach,
            SbColors.surface
          ]),
          borderRadius: BorderRadius.circular(24)),
      child: LayoutBuilder(
          builder: (context, box) => Row(children: [
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 6,
                        children: [
                      Text(title,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(color: SbColors.primaryStrong)),
                      Text(subtitle,
                          style: Theme.of(context).textTheme.bodyMedium),
                    ])),
                if (box.maxWidth >= 300 &&
                    MediaQuery.textScalerOf(context).scale(14) <= 21) ...[
                  const SizedBox(width: 8),
                  SizedBox(
                      width: box.maxWidth * .35,
                      height: 100,
                      child: photo ??
                          (water
                              ? const ReferenceWaterArt()
                              : const ExcludeSemantics(
                                  child: Icon(Icons.storefront_outlined,
                                      size: 64,
                                      color: SbColors.primaryStrong)))),
                ],
              ])));
}
