import 'package:flutter/material.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/customer_reference.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../subscriptions/vendor_subscriptions_pages.dart'
    show subscriptionMoney;
import 'customer_profile_overview.dart';

class CustomerProfileIdentity extends StatelessWidget {
  const CustomerProfileIdentity(
      {required this.avatar,
      required this.name,
      required this.mobile,
      required this.email,
      this.location,
      required this.onEdit,
      super.key});
  final Widget avatar;
  final String name, mobile;
  final String? email, location;
  final VoidCallback onEdit;
  @override
  Widget build(BuildContext context) => Card(
      elevation: 0,
      shape: const RoundedRectangleBorder(),
      child: Padding(
          padding: const EdgeInsets.all(14),
          child: LayoutBuilder(builder: (context, box) {
            final large = box.maxWidth < 300 ||
                MediaQuery.textScalerOf(context).scale(14) > 21;
            final details = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 7,
                children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Icon(Icons.phone_outlined,
                        color: customerReferenceOrange, size: 20),
                    const SizedBox(width: 6),
                    Expanded(child: SelectableText(mobile))
                  ]),
                  if (location != null || email != null)
                    Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                              location != null
                                  ? Icons.location_on
                                  : Icons.mail_outline,
                              color: customerReferenceOrange,
                              size: 20),
                          const SizedBox(width: 6),
                          Expanded(child: Text(location ?? email!))
                        ]),
                ]);
            final edit = OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                    foregroundColor: customerReferenceOrange,
                    side: const BorderSide(color: customerReferenceOrange),
                    shape: const StadiumBorder()),
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(context.l10n.customerReferenceEdit));
            return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox.square(
                  dimension: 76,
                  child: Stack(children: [
                    Positioned.fill(child: ClipOval(child: avatar)),
                    Positioned(
                        right: 0,
                        bottom: 0,
                        child: SizedBox.square(
                            dimension: 48,
                            child: IconButton(
                                tooltip: context.l10n.profileChoosePhoto,
                                onPressed: onEdit,
                                style: IconButton.styleFrom(
                                    padding: EdgeInsets.zero),
                                icon: Container(
                                    width: 30,
                                    height: 30,
                                    decoration: const BoxDecoration(
                                        color: customerReferenceOrange,
                                        shape: BoxShape.circle),
                                    child: const Icon(
                                        Icons.photo_camera_outlined,
                                        size: 18,
                                        color: Colors.white)))))
                  ])),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 7,
                      children: [
                    Text(name, style: Theme.of(context).textTheme.titleLarge),
                    if (large) ...[
                      details,
                      Align(alignment: Alignment.centerRight, child: edit)
                    ] else ...[
                      Row(children: [
                        const Icon(Icons.phone_outlined,
                            color: customerReferenceOrange, size: 20),
                        const SizedBox(width: 6),
                        Expanded(child: SelectableText(mobile)),
                        const SizedBox(width: 5),
                        edit
                      ]),
                      if (location != null || email != null)
                        Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                  location != null
                                      ? Icons.location_on
                                      : Icons.mail_outline,
                                  color: customerReferenceOrange,
                                  size: 20),
                              const SizedBox(width: 6),
                              Expanded(child: Text(location ?? email!))
                            ]),
                    ],
                  ]))
            ]);
          })));
}

class CustomerProfileMenuRow extends StatelessWidget {
  const CustomerProfileMenuRow(
      {required this.title,
      required this.icon,
      required this.onTap,
      this.subtitle,
      super.key});
  final String title;
  final IconData icon;
  final VoidCallback? onTap;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      leading: CircleAvatar(
          backgroundColor: const Color(0xFFFFF2E5),
          foregroundColor: customerReferenceOrange,
          child: Icon(icon)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap);
}

class CustomerProfileMenuGroup extends StatelessWidget {
  const CustomerProfileMenuGroup({required this.children, super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Card(
      elevation: 1,
      shadowColor: const Color(0x12000000),
      child: Column(children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0)
            const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14),
                child: Divider(height: 1)),
          children[i]
        ],
      ]));
}

class CustomerProfileStats extends StatelessWidget {
  const CustomerProfileStats({required this.data, super.key});
  final AsyncValue<CustomerProfileOverview> data;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n, v = data.asData?.value;
    final values = [
      v == null ? l.customerRefUnavailableValue : '${v.orders}',
      v == null
          ? l.customerRefUnavailableValue
          : subscriptionMoney(l, BigInt.parse(v.khataPaise)),
      v?.expensesPaise == null
          ? l.customerRefUnavailableValue
          : subscriptionMoney(l, BigInt.parse(v!.expensesPaise!))
    ];
    final labels = [
      l.customerRefTotalOrders,
      l.customerRefKhataBalance,
      l.customerRefTotalExpenses
    ];
    const colors = [Color(0xFFE5FBE8), Color(0xFFE3F4FD), Color(0xFFFFF6DF)];
    const inks = [Color(0xFF078127), Color(0xFF076BB8), Color(0xFFE99A00)];
    const icons = [
      Icons.shopping_bag_outlined,
      Icons.menu_book_outlined,
      Icons.currency_rupee
    ];
    return LayoutBuilder(builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final width = scale > 1.5 ? 210.0 : (box.maxWidth - 16) / 3;
      final strip = IntrinsicHeight(
          child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
            for (var i = 0; i < 3; i++)
              SizedBox(
                  width: width,
                  child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 8),
                      decoration: BoxDecoration(
                          color: colors[i],
                          borderRadius: BorderRadius.circular(16)),
                      child: Column(spacing: 4, children: [
                        Icon(icons[i], size: 26, color: inks[i]),
                        SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Text(values[i],
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w900))),
                        Text(labels[i],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700))
                      ]))),
          ]));
      return scale > 1.5
          ? SingleChildScrollView(
              scrollDirection: Axis.horizontal, child: strip)
          : strip;
    });
  }
}
