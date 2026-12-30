import 'package:flutter/material.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/vendor_utility_reference.dart';
import '../../core/widgets/vendor_finance_reference.dart';
import '../../core/widgets/vendor_reference.dart';

class VendorProfileHubIdentity extends StatelessWidget {
  const VendorProfileHubIdentity(
      {required this.name,
      required this.vendorId,
      required this.portrait,
      required this.details,
      super.key});
  final String name, vendorId;
  final Widget portrait, details;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                  decoration: const BoxDecoration(
                      gradient: LinearGradient(
                          colors: [Color(0xFFFF8A00), Color(0xFFFF4B00)])),
                  child: CustomPaint(
                      painter: const VendorUtilityWave(),
                      child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                    width: 64,
                                    height: 64,
                                    padding: const EdgeInsets.all(5),
                                    decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white),
                                    child: ClipOval(child: portrait)),
                                const SizedBox(width: 12),
                                Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        spacing: 8,
                                        children: [
                                      Text(name,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge
                                              ?.copyWith(
                                                  fontSize: 21,
                                                  fontWeight: FontWeight.w900,
                                                  color: Colors.white)),
                                      SelectableText(
                                          '${l.regVendorId}: $vendorId',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(color: Colors.white)),
                                      Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 5),
                                          decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(20)),
                                          child: Text(l.homeVendor,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  color: vendorInk)))
                                    ]))
                              ]))))),
          ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 8),
              maintainState: true,
              title: Text(l.refUtilityProfileDetails,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: financeOrange, fontWeight: FontWeight.w800)),
              children: [details]),
        ]);
  }
}

/// Tapping the card opens the existing role chooser; it never switches roles directly.
class VendorProfileRoleCard extends StatelessWidget {
  const VendorProfileRoleCard({required this.tile, super.key});
  final ListTile tile;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final choices = Wrap(spacing: 4, runSpacing: 4, children: [
      Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Text(l.subCustomer,
              style: const TextStyle(fontWeight: FontWeight.w700))),
      Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
              color: financeOrange, borderRadius: BorderRadius.circular(22)),
          child: Text(l.homeVendor,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w800)))
    ]);
    return Card(
        margin: EdgeInsets.zero,
        child: InkWell(
            onTap: tile.enabled ? tile.onTap : null,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
                padding: const EdgeInsets.all(14),
                child: LayoutBuilder(builder: (context, box) {
                  final heading = Row(children: [
                    Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            color: const Color(0xFFFFEBDC),
                            borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.switch_account_outlined,
                            color: financeOrange)),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 4,
                            children: [
                          Text(l.refUtilitySwitchUser,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w900)),
                          Text(l.settingsSwitch,
                              style: Theme.of(context).textTheme.bodySmall)
                        ]))
                  ]);
                  return box.maxWidth < 330 ||
                          MediaQuery.textScalerOf(context).scale(14) > 21
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 8,
                          children: [heading, choices])
                      : Row(children: [Expanded(child: heading), choices]);
                }))));
  }
}
