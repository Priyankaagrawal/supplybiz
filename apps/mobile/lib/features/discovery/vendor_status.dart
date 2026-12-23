import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';

/// Server-provided public verification label; never changes KYC or delivery rules.
class VendorBadges extends StatelessWidget {
  const VendorBadges({required this.badges, super.key});
  final List<String> badges;
  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 6, runSpacing: 4, children: [
        for (final badge in badges)
          Chip(
              avatar: ['VERIFIED', 'UNVERIFIED'].contains(badge)
                  ? Icon(
                      badge == 'VERIFIED'
                          ? Icons.verified_outlined
                          : Icons.info_outline,
                      size: 16,
                      color: badge == 'VERIFIED'
                          ? SbColors.success
                          : SbColors.onSurfaceVariant)
                  : null,
              label: Text(switch (badge) {
                'VERIFIED' => context.l10n.vendorListingVerified,
                'UNVERIFIED' => context.l10n.vendorListingUnverified,
                _ => badge,
              }),
              visualDensity: VisualDensity.compact),
      ]);
}

class VendorCoverageNotice extends StatelessWidget {
  const VendorCoverageNotice({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
      liveRegion: true,
      child: Text(context.l10n.vendorOutsideCoverage,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: SbColors.onSurfaceVariant)));
}
