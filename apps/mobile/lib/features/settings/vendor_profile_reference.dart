import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/widgets/remaining_reference.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import '../plans/plans_page.dart' show planValidity;
import '../../core/l10n/l10n.dart';
import '../../core/widgets/vendor_reference.dart';
import '../../core/widgets/vendor_finance_reference.dart';
import '../dashboard/dashboard_controller.dart';
import '../profile/profile_controller.dart';
import 'vendor_profile_hub_reference.dart';

class VendorSettingsReferenceFrame extends StatelessWidget {
  const VendorSettingsReferenceFrame(
      {required this.body,
      this.section,
      this.contentMaxWidth,
      this.title,
      this.subtitle,
      this.headerIcon,
      this.footer,
      this.appBarActions = const [],
      super.key});
  final Widget body;
  final Widget? footer;
  final String? section, title, subtitle;
  final double? contentMaxWidth;
  final IconData? headerIcon;
  final List<Widget> appBarActions;
  @override
  Widget build(BuildContext context) {
    if (section != null) {
      return RemainingReferencePage(
          title: section == 'business'
              ? context.l10n.remainingVendorBusinessSettingsTitle
              : context.l10n.remainingVendorDeliverySettingsTitle,
          subtitle: section == 'business'
              ? context.l10n.remainingVendorBusinessSettingsSubtitle
              : context.l10n.remainingVendorDeliverySettingsSubtitle,
          icon: section == 'business'
              ? Icons.storefront_outlined
              : Icons.local_shipping_outlined,
          appBar: SbAppBar(title: Text(title ?? ''), actions: appBarActions),
          bottomNavigationBar: footer,
          body: body);
    }
    return VendorFinanceFrame(actions: appBarActions, body: body);
  }
}

/// Reuses existing owned account/dashboard reads and uploaded media for the hub.
class VendorProfileIdentity extends ConsumerStatefulWidget {
  const VendorProfileIdentity(
      {required this.business,
      required this.onEdit,
      this.referenceHub = false,
      super.key});
  final VendorProfileResponse business;
  final VoidCallback onEdit;
  final bool referenceHub;
  @override
  ConsumerState<VendorProfileIdentity> createState() => _IdentityState();
}

class _IdentityState extends ConsumerState<VendorProfileIdentity> {
  ProfileController? accountSource;
  DashboardController? businessSource;
  @override
  Widget build(BuildContext context) {
    final account = ref.watch(profileProvider),
        dashboard = ref.watch(dashboardProvider);
    if (!identical(accountSource, account)) {
      accountSource = account;
      if (account.profile == null || account.stale) {
        Future.microtask(account.load);
      }
    }
    if (!identical(businessSource, dashboard)) {
      businessSource = dashboard;
      if (dashboard.metrics == null || dashboard.stale) {
        Future.microtask(dashboard.load);
      }
    }
    final p = widget.business, owner = account.profile, l = context.l10n;
    final address = [p.addressLine, p.city, p.state, p.pincode]
        .whereType<String>()
        .where((s) => s.isNotEmpty)
        .join(', ');
    final image = dashboard.metrics?.shopPhotoMediaId == p.shopPhotoMediaId &&
            dashboard.hasPhoto
        ? dashboard.photo
        : account.photo;
    final details = Card(
        margin: EdgeInsets.zero,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Semantics(
                        image: true,
                        label: l.profilePhoto,
                        child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: SizedBox.square(
                                dimension: 76,
                                child: image == null
                                    ? const ColoredBox(
                                        color: Color(0xFFFFE9D6),
                                        child: Icon(Icons.storefront_outlined,
                                            size: 42, color: vendorOrange))
                                    : Image.memory(image,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(
                                                Icons.storefront_outlined,
                                                color: vendorOrange))))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 6,
                            children: [
                          Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                    child: Text(p.businessName ?? l.navProfile,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge
                                            ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                                color: vendorInk))),
                                IconButton.outlined(
                                    tooltip: l.vendorEdit,
                                    onPressed: widget.onEdit,
                                    icon: const Icon(Icons.edit_outlined,
                                        size: 19),
                                    constraints: const BoxConstraints(
                                        minWidth: 48, minHeight: 48)),
                              ]),
                          if (owner?.name != null)
                            _ProfileContact(Icons.person_outline, owner!.name!),
                          if (owner != null)
                            _ProfileContact(Icons.phone_outlined, owner.mobile),
                          if (owner?.email != null)
                            _ProfileContact(Icons.mail_outline, owner!.email!),
                          if (address.isNotEmpty)
                            _ProfileContact(
                                Icons.location_on_outlined, address),
                        ])),
                  ]),
                  if (account.busy) const LinearProgressIndicator(),
                  if (account.failure != null)
                    Text(account.failure!.toMessage(l)),
                  if (account.stale && owner != null) Text(l.profileOffline),
                ])));
    if (!widget.referenceHub) return details;
    return VendorProfileHubIdentity(
        name: p.businessName ?? l.navProfile,
        vendorId: p.id,
        portrait: image == null
            ? const ColoredBox(
                color: Color(0xFFFFF1E4),
                child: Icon(Icons.storefront_outlined,
                    size: 40, color: vendorOrange))
            : Image.memory(image,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.storefront_outlined, color: vendorOrange)),
        details: Column(
            children: [details, VendorProfileBusinessFacts(business: p)]));
  }
}

class VendorProfilePlanLabel extends ConsumerWidget {
  const VendorProfilePlanLabel({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);
    final assignment = dashboard.plan?.assignment;
    if (assignment == null || dashboard.stale || dashboard.planUnavailable) {
      return const SizedBox.shrink();
    }
    return Text('${assignment.code} · ${planValidity(assignment.endsAt)}',
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: const Color(0xFFA33C00)));
  }
}

class VendorProfileBusinessFacts extends StatelessWidget {
  const VendorProfileBusinessFacts({required this.business, super.key});
  final VendorProfileResponse business;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Wrap(spacing: 18, runSpacing: 10, children: [
          if (business.city != null)
            _BusinessFact(
                Icons.location_city_outlined, l.onboardingCity, business.city!),
          if (business.pincode != null)
            _BusinessFact(Icons.pin_drop_outlined, l.onboardingPincode,
                business.pincode!),
          if (business.gstin != null && business.gstin!.isNotEmpty)
            _BusinessFact(
                Icons.description_outlined, l.onboardingGstin, business.gstin!),
        ]));
  }
}

class _BusinessFact extends StatelessWidget {
  const _BusinessFact(this.icon, this.label, this.value);
  final IconData icon;
  final String label, value;
  @override
  Widget build(BuildContext context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, color: vendorOrange, size: 18),
              const SizedBox(width: 5),
              Flexible(
                  child: Text(label,
                      style: Theme.of(context).textTheme.labelSmall))
            ]),
            Text(value, style: Theme.of(context).textTheme.bodyMedium),
          ]);
}

class _ProfileContact extends StatelessWidget {
  const _ProfileContact(this.icon, this.value);
  final IconData icon;
  final String value;
  @override
  Widget build(BuildContext context) =>
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 18, color: vendorOrange),
        const SizedBox(width: 6),
        Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodySmall)),
      ]);
}
