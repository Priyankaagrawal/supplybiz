// T-106 / S-V-20/31/33. KYC editor reuses the secure masked-document workflow.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supplybiz_api_client/supplybiz_api_client.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/vendor_reference.dart';
import 'vendor_profile_reference.dart';
import '../../core/widgets/location_assist.dart';
import '../../core/router/routes.dart';
import '../auth/session_controller.dart';
import '../subscriptions/vendor_subscriptions_pages.dart'
    show subscriptionAmount;
import 'vendor_settings_controller.dart';

class VendorSettingsPage extends ConsumerStatefulWidget {
  const VendorSettingsPage({super.key, this.section});
  final String? section;
  @override
  ConsumerState<VendorSettingsPage> createState() => _SettingsState();
}

class _SettingsState extends ConsumerState<VendorSettingsPage> {
  VendorSettingsController? initialized;
  final form = GlobalKey<FormState>();
  final fields = <String, TextEditingController>{};
  bool sameDay = false;
  bool locating = false;
  bool perSlotCutoffs = false;
  String? deliveryError;
  String? synced;
  @override
  void dispose() {
    for (final c in fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController c(String key) =>
      fields.putIfAbsent(key, () => TextEditingController());
  Future<bool> confirm() async =>
      await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
                  scrollable: true,
                  title: Text(context.l10n.settingsReverifyTitle),
                  content: Text(context.l10n.settingsReverifyWarning),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: Text(context.l10n.settingsCancel)),
                    FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(context.l10n.settingsConfirm)),
                  ])) ??
      false;
  @override
  Widget build(BuildContext context) {
    final m = ref.watch(vendorSettingsProvider),
        l = context.l10n,
        p = m.profile,
        section = widget.section;
    if (initialized != m) {
      initialized = m;
      if (p == null || m.stale) Future.microtask(m.load);
    }
    if (p != null &&
        synced != '${p.id}:${p.settings.version}:${m.pendingKey}') {
      synced = '${p.id}:${p.settings.version}:${m.pendingKey}';
      final values = <String, String>{
        'businessName': p.businessName ?? '',
        'gstin': p.gstin ?? '',
        'addressLine': p.addressLine ?? '',
        'city': p.city ?? '',
        'state': p.state ?? '',
        'pincode': p.pincode ?? '',
        'latitude': '${p.latitude ?? ''}',
        'longitude': '${p.longitude ?? ''}',
        'charge':
            subscriptionAmount(BigInt.from(p.settings.deliveryChargePaise)),
        'minimum': subscriptionAmount(BigInt.from(p.settings.minOrderPaise)),
        'slots': p.settings.timeSlots.join('\n'),
        'cutoff': p.settings.sameDayCutoff ?? ''
      };
      sameDay = p.settings.acceptingToday;
      var slotCutoffs = (p.settings.slotCutoffs ?? const <DeliverySlotCutoff>[])
          .map((entry) => entry.toJson())
          .toList();
      final pending = m.pendingPayload;
      if (pending != null && m.pendingKind == 'business') {
        for (final key in [
          'businessName',
          'gstin',
          'addressLine',
          'city',
          'state',
          'pincode',
          'latitude',
          'longitude'
        ]) {
          values[key] = '${pending[key] ?? ''}';
        }
      } else if (pending != null && m.pendingKind == 'delivery') {
        values['charge'] = subscriptionAmount(
            BigInt.from(pending['deliveryChargePaise'] as int));
        values['minimum'] =
            subscriptionAmount(BigInt.from(pending['minOrderPaise'] as int));
        values['slots'] = (pending['timeSlots'] as List).join('\n');
        values['cutoff'] = pending['sameDayCutoff'] as String? ?? '';
        sameDay = pending['acceptingToday'] as bool;
        if (pending.containsKey('slotCutoffs')) {
          slotCutoffs = (pending['slotCutoffs'] as List)
              .map((entry) => Map<String, dynamic>.from(entry as Map))
              .toList();
        }
      }
      for (final e in values.entries) {
        c(e.key).text = e.value;
      }
      perSlotCutoffs = slotCutoffs.isNotEmpty;
      for (final entry in slotCutoffs) {
        c('slotCutoff:${entry['timeSlot']}').text = entry['cutoff'] as String;
      }
    }
    final disabled = m.busy || m.stale || m.pending || locating;
    Widget row(String label, String? path) {
      final tile = ListTile(
          minVerticalPadding: 8,
          leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: const Color(0xFFFFEBDC),
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(
                  switch (path) {
                    '/vendor/settings/business' => Icons.storefront_outlined,
                    '/vendor/settings/kyc' => Icons.verified_user_outlined,
                    '/vendor/settings/delivery' =>
                      Icons.local_shipping_outlined,
                    '/vendor/plans' => Icons.workspace_premium_outlined,
                    '/account/profile' => Icons.person_outline,
                    '/account/delete' => Icons.delete_outline,
                    _ => path?.contains('notification') == true
                        ? Icons.notifications_none_outlined
                        : path?.contains('service-area') == true
                            ? Icons.map_outlined
                            : Icons.settings_outlined,
                  },
                  color: vendorOrange)),
          title: Text(label,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800)),
          enabled: path != null,
          subtitle: path == null
              ? Text(l.dashAvailableSoon)
              : path == '/vendor/plans'
                  ? const VendorProfilePlanLabel()
                  : path == '/vendor/settings/kyc' && p != null
                      ? Text(
                          switch (p.kycStatus) {
                            'VERIFIED' => l.onboardingVerified,
                            'REJECTED' => l.onboardingRejected,
                            'PENDING' || 'MANUAL_REVIEW' => l.onboardingReview,
                            _ => l.onboardingNotVerified,
                          },
                          style: TextStyle(
                              color: p.kycStatus == 'VERIFIED'
                                  ? const Color(0xFF18752A)
                                  : vendorOrange))
                      : null,
          trailing: path == null ? null : const Icon(Icons.chevron_right),
          onTap: path == null
              ? null
              : () async {
                  await context.push(path);
                  await m.load();
                });
      if (section != null) return tile;
      return Card(
          margin: EdgeInsets.zero,
          color: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            tile,
            if (path == '/vendor/settings/business' && p != null)
              VendorProfileBusinessFacts(business: p),
          ]));
    }

    Widget input(String key, String label,
            {int max = 120,
            String? pattern,
            bool optional = false,
            bool money = false,
            int? coordinate,
            int lines = 1,
            ValueChanged<String>? onChanged,
            String? cutoffSlot}) =>
        Padding(
            padding: const EdgeInsets.symmetric(vertical: 0),
            child: SbFieldLabel(
                label: label,
                controller: c(key),
                maxLength: max,
                child: TextFormField(
                    controller: c(key),
                    enabled: !disabled,
                    maxLength: max,
                    maxLines: lines,
                    decoration: InputDecoration(
                        counterText: SbFieldLabel.counterText(c(key)),
                        border: const OutlineInputBorder()),
                    autocorrect: false,
                    onChanged: onChanged,
                    validator: (v) {
                      final s = (v ?? '').trim();
                      if (optional && s.isEmpty) return null;
                      if (cutoffSlot != null &&
                          !settingsSlotCutoffValid(cutoffSlot, s)) {
                        return l.settingsSlotCutoffBefore;
                      }
                      if (s.isEmpty ||
                          pattern != null && !RegExp(pattern).hasMatch(s) ||
                          money && settingsPaise(s) == null) {
                        return l.onboardingInvalid;
                      }
                      if (coordinate != null) {
                        final n = num.tryParse(s);
                        if (n == null || !n.isFinite || n.abs() > coordinate) {
                          return l.onboardingInvalid;
                        }
                      }
                      return null;
                    })));
    Future<void> save() async {
      setState(() => deliveryError = null);
      if (!form.currentState!.validate() || p == null) return;
      if (section == 'business') {
        if (c('businessName').text.trim() != p.businessName &&
            !await confirm()) {
          return;
        }
        await m.save(
            'business',
            VendorBusinessEditDto(
                    version: p.settings.version,
                    businessName: c('businessName').text.trim(),
                    gstin: c('gstin').text.trim().toUpperCase(),
                    addressLine: c('addressLine').text.trim(),
                    city: c('city').text.trim(),
                    state: c('state').text.trim(),
                    pincode: c('pincode').text.trim(),
                    latitude: num.parse(c('latitude').text.trim()),
                    longitude: num.parse(c('longitude').text.trim()),
                    shopPhotoMediaId: p.shopPhotoMediaId)
                .toJson());
      } else {
        final slots = c('slots')
            .text
            .split('\n')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
        if (perSlotCutoffs &&
            (slots.isEmpty ||
                slots.any((slot) => !settingsSlotCutoffValid(
                    slot, c('slotCutoff:$slot').text.trim())))) {
          setState(() => deliveryError = l.settingsSlotCutoffBefore);
          return;
        }
        await m.save(
            'delivery',
            VendorDeliveryDto(
                    version: p.settings.version,
                    deliveryChargePaise:
                        settingsPaise(c('charge').text.trim())!,
                    minOrderPaise: settingsPaise(c('minimum').text.trim())!,
                    timeSlots: slots,
                    slotCutoffs: perSlotCutoffs
                        ? slots
                            .map((slot) => DeliverySlotCutoff(
                                timeSlot: slot,
                                cutoff: c('slotCutoff:$slot').text.trim()))
                            .toList()
                        : const [],
                    acceptingToday: sameDay,
                    sameDayCutoff:
                        perSlotCutoffs || c('cutoff').text.trim().isEmpty
                            ? null
                            : c('cutoff').text.trim())
                .toJson());
      }
    }

    return VendorSettingsReferenceFrame(
        section: section,
        contentMaxWidth: 960,
        title: section == 'business'
            ? l.settingsBusiness
            : section == 'delivery'
                ? l.settingsDelivery
                : l.vendorProfileTitle,
        subtitle: section == null ? l.vendorProfileSubtitle : null,
        headerIcon: section == 'delivery'
            ? Icons.local_shipping_outlined
            : Icons.person_outline,
        appBarActions: [
          SbIconButton(
              icon: Icons.refresh,
              semanticLabel: l.onboardingRefresh,
              onPressed: m.busy ? null : m.load)
        ],
        body: RefreshIndicator(
            onRefresh: m.load,
            child: SbListView(
                physics: const AlwaysScrollableScrollPhysics(),
                spacing: 8,
                padding: const EdgeInsets.all(12),
                children: [
                  if (m.busy) const SbSkeleton(lines: 2),
                  if (m.failure != null)
                    Semantics(
                        liveRegion: true, child: Text(m.failure!.toMessage(l))),
                  if (m.stale && p != null) Text(l.settingsOffline),
                  if (m.cacheUnavailable) Text(l.dashCacheUnavailable),
                  if (section == null && p != null)
                    VendorProfileIdentity(
                        business: p,
                        onEdit: () async {
                          await context.push('/vendor/settings/business');
                          await m.load();
                        }),
                  if (m.pending) ...[
                    Text(l.settingsFrozen),
                    SbButton(
                        label: l.settingsRetry,
                        onPressed:
                            m.busy || m.stale || m.terminal ? null : m.retry),
                    if (m.terminal)
                      SbButton(
                          label: l.settingsReviewConflict,
                          onPressed: m.busy ? null : m.reviewConflict)
                  ],
                  if (section == null) ...[
                    row(l.regCompleteProfile, '/vendor/registration-profile'),
                    row(l.settingsProfile, '/account/profile'),
                    row(l.settingsBusiness, '/vendor/settings/business'),
                    row(l.settingsKyc, '/vendor/settings/kyc'),
                    row(l.dashPlans, '/vendor/plans'),
                    row(l.areaTitle, const ServiceAreaRoute().location),
                    row(l.settingsDelivery, '/vendor/settings/delivery'),
                    row(l.notificationsPreferences,
                        const CommonRoute(CommonPage.notifications).location),
                    row(l.dashSubscriptions, '/vendor/subscription-settings'),
                    row(l.authPrivacy, '/account/legal/PRIVACY'),
                    row(l.authTerms, '/account/legal/TERMS'),
                    row(l.dashHelp, '/account/help'),
                    row(l.settingsSwitch,
                        const CommonRoute(CommonPage.switchRole).location),
                    Card(
                        margin: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: const BorderSide(color: Color(0xFFBD241C))),
                        child: ListTile(
                            minVerticalPadding: 8,
                            leading: const Icon(Icons.logout,
                                color: Color(0xFFBD241C)),
                            title: Text(l.authLogout,
                                style:
                                    const TextStyle(color: Color(0xFFBD241C))),
                            onTap: m.busy
                                ? null
                                : () async {
                                    await ref
                                        .read(sessionProvider.notifier)
                                        .logout();
                                    if (!context.mounted) return;
                                    final failure =
                                        ref.read(sessionProvider).failure;
                                    if (failure != null) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(SnackBar(
                                              content:
                                                  Text(failure.toMessage(l))));
                                    }
                                  })),
                    row(l.settingsDelete,
                        const AccountDeletionRoute().location),
                  ] else if (p != null)
                    Form(
                        key: form,
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 8,
                            children: [
                              if (section == 'business') ...[
                                Text(l.settingsReverifyWarning),
                                LocationAssist(
                                    pincode: c('pincode'),
                                    city: c('city'),
                                    state: c('state'),
                                    query: () => [
                                          'addressLine',
                                          'city',
                                          'state',
                                          'pincode'
                                        ].map((key) => c(key).text).join(', '),
                                    latitude: c('latitude'),
                                    longitude: c('longitude'),
                                    enabled: !m.busy && !m.stale && !m.pending,
                                    onBusy: (value) =>
                                        setState(() => locating = value)),
                                input('businessName', l.onboardingBusinessName,
                                    max: 80),
                                input('gstin', l.onboardingGstin,
                                    max: 15,
                                    optional: true,
                                    pattern:
                                        r'^\d{2}[A-Z]{5}\d{4}[A-Z][1-9A-Z]Z[0-9A-Z]$'),
                                input('addressLine', l.onboardingAddress,
                                    max: 200),
                                input('city', l.onboardingCity),
                                input('state', l.onboardingState),
                                input('pincode', l.onboardingPincode,
                                    max: 6, pattern: r'^[1-9]\d{5}$'),
                                input('latitude', l.onboardingLatitude,
                                    coordinate: 90),
                                input('longitude', l.onboardingLongitude,
                                    coordinate: 180),
                              ] else ...[
                                Text(l.settingsDeliveryInfo),
                                input('charge', l.settingsCharge,
                                    money: true, max: 12),
                                input('minimum', l.settingsMinimum,
                                    money: true, max: 12),
                                Text(l.settingsSlotHelp),
                                input('slots', l.settingsSlots,
                                    max: 200,
                                    optional: true,
                                    lines: 4,
                                    onChanged: (_) => setState(() {})),
                                SwitchListTile(
                                    title: Text(l.settingsSameDay),
                                    value: sameDay,
                                    onChanged: disabled
                                        ? null
                                        : (v) => setState(() => sameDay = v)),
                                SwitchListTile(
                                    title: Text(l.settingsPerSlotCutoffs),
                                    value: perSlotCutoffs,
                                    onChanged: disabled
                                        ? null
                                        : (value) => setState(
                                            () => perSlotCutoffs = value)),
                                if (perSlotCutoffs) ...[
                                  Text(l.settingsSlotCutoffHelp),
                                  for (final slot in c('slots')
                                      .text
                                      .split('\n')
                                      .map((s) => s.trim())
                                      .where((s) => RegExp(
                                              r'^(?:[01]\d|2[0-3]):[0-5]\d-(?:[01]\d|2[0-3]):[0-5]\d$')
                                          .hasMatch(s))
                                      .toSet())
                                    input('slotCutoff:$slot',
                                        l.settingsSlotCutoff(slot),
                                        max: 5, cutoffSlot: slot),
                                ] else
                                  input('cutoff', l.settingsCutoff,
                                      max: 5,
                                      optional: !sameDay,
                                      pattern: r'^(?:[01]\d|2[0-3]):[0-5]\d$'),
                                if (deliveryError != null)
                                  Semantics(
                                      liveRegion: true,
                                      child: Text(deliveryError!)),
                                row(l.availabilityTitle,
                                    '/vendor/availability'),
                              ],
                              SbButton(
                                  label: l.settingsSave,
                                  onPressed: disabled ? null : save),
                            ])),
                ])));
  }
}
