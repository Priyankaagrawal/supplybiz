import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/widgets/vendor_reference.dart';

IconData vendorOrderStatusIcon(String status) => switch (status) {
      'NEW' => Icons.assignment_outlined,
      'OUT_FOR_DELIVERY' => Icons.local_shipping_outlined,
      'DELIVERED' => Icons.check_circle_outline,
      'CANCELLED' || 'REJECTED' || 'FAILED' => Icons.cancel_outlined,
      'PREPARING' => Icons.inventory_2_outlined,
      'PENDING' => Icons.schedule,
      _ => Icons.shopping_cart_outlined,
    };

class VendorOrderFilterTile extends StatelessWidget {
  const VendorOrderFilterTile(
      {required this.status,
      required this.label,
      required this.selected,
      required this.onSelected,
      required this.width,
      super.key});
  final String status, label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final double width;
  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return FilterChip(
        label: SizedBox(
            width: math.max(60, width - 16),
            height: (scale > 1.5 ? 54 : 80) * scale,
            child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 5,
                children: [
                  if (scale <= 1.5)
                    Icon(vendorOrderStatusIcon(status),
                        size: 23, color: selected ? Colors.white : vendorInk),
                  Text(label,
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      softWrap: true,
                      overflow: TextOverflow.clip),
                ])),
        selected: selected,
        onSelected: onSelected,
        showCheckmark: false,
        padding: const EdgeInsets.all(6),
        labelPadding: EdgeInsets.zero,
        selectedColor: const Color(0xFFCA4200),
        backgroundColor: Colors.white,
        labelStyle: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: selected ? Colors.white : vendorInk,
            fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
                color: selected ? vendorOrange : const Color(0xFFE9E4DF))));
  }
}

class VendorReferenceOrderCard extends StatelessWidget {
  const VendorReferenceOrderCard(
      {required this.order,
      required this.statusLabel,
      required this.date,
      required this.amount,
      required this.openLabel,
      required this.onOpen,
      this.customerName,
      this.customerMobile,
      super.key});
  final OrderResult order;
  final String statusLabel, date, amount, openLabel;
  final String? customerName, customerMobile;
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context) {
    final name = customerName?.trim();
    final initials = (name ?? '')
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s.characters.first)
        .join()
        .toUpperCase();
    final text = Theme.of(context).textTheme;
    const tints = [
      Color(0xFFFFE8D4),
      Color(0xFFDDF1FF),
      Color(0xFFF0E0FA),
      Color(0xFFD9F8EB)
    ];
    const inks = [
      Color(0xFFAC3A00),
      Color(0xFF0060AC),
      Color(0xFF74249A),
      Color(0xFF08774A)
    ];
    final tint =
        (name ?? order.id).runes.fold(0, (a, b) => a + b) % tints.length;
    final identity = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(name == null || name.isEmpty ? order.orderNo : name,
              style: text.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800, color: vendorInk)),
          if (customerMobile != null && customerMobile!.isNotEmpty)
            _OrderLine(Icons.phone_outlined, customerMobile!),
          if (name != null && name.isNotEmpty)
            _OrderLine(Icons.receipt_long_outlined, order.orderNo),
        ]);
    final summary = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          SbStatusPill(label: statusLabel, status: order.status),
          _OrderLine(Icons.calendar_month_outlined, date),
          Text(amount,
              style: text.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800, color: vendorInk)),
        ]);
    return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Card(
            margin: EdgeInsets.zero,
            color: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 12, 2, 12),
                child: LayoutBuilder(builder: (context, box) {
                  final compact = box.maxWidth < 320 ||
                      MediaQuery.textScalerOf(context).scale(14) > 21;
                  return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ExcludeSemantics(
                            child: CircleAvatar(
                                radius: 21,
                                backgroundColor: tints[tint],
                                foregroundColor: inks[tint],
                                child: initials.isEmpty
                                    ? const Icon(Icons.shopping_cart_outlined,
                                        size: 22)
                                    : Text(initials,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800)))),
                        const SizedBox(width: 10),
                        Expanded(
                            child: compact
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    spacing: 8,
                                    children: [identity, summary])
                                : Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                        Expanded(child: identity),
                                        const SizedBox(width: 8),
                                        Expanded(child: summary)
                                      ])),
                        IconButton(
                            tooltip: openLabel,
                            onPressed: onOpen,
                            constraints: const BoxConstraints(
                                minHeight: 48, minWidth: 48),
                            icon: const Icon(Icons.chevron_right,
                                color: vendorInk)),
                      ]);
                }))));
  }
}

class _OrderLine extends StatelessWidget {
  const _OrderLine(this.icon, this.value);
  final IconData icon;
  final String value;
  @override
  Widget build(BuildContext context) =>
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: vendorOrange, size: 16),
        const SizedBox(width: 4),
        Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodySmall)),
      ]);
}
