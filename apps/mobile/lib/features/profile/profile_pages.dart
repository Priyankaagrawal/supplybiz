// T-126 / S-C-27/33/36; T-197 approved Expenses access. No deferred finance/referral/payment-method navigation.
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/config/app_config.dart';
import '../../core/l10n/l10n.dart';
import '../../core/router/routes.dart';
import '../../core/storage/onboarding_device.dart';
import '../auth/session_controller.dart';
import 'profile_controller.dart';
import 'customer_profile_reference.dart';
import 'customer_profile_overview.dart';
import '../../core/widgets/customer_account_reference.dart';

class AccountProfilePage extends ConsumerStatefulWidget {
  const AccountProfilePage({super.key, this.section, this.customer = false});
  final String? section;
  final bool customer;
  @override
  ConsumerState<AccountProfilePage> createState() => _ProfileState();
}

class _ProfileState extends ConsumerState<AccountProfilePage> {
  ProfileController? initialized;
  final form = GlobalKey<FormState>(),
      name = TextEditingController(),
      email = TextEditingController();
  String? synced, localError;
  bool picking = false;
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    super.dispose();
  }

  Future<void> photo(ProfileController m) async {
    setState(() => picking = true);
    try {
      final value = await const OnboardingDevice().pick();
      if (!mounted || value == null) return;
      if (value['pdf'] == true) {
        setState(() => localError = context.l10n.profilePhotoOnly);
        return;
      }
      await m.upload(value['bytes'] as Uint8List);
    } catch (_) {
      if (mounted) {
        setState(() => localError = context.l10n.onboardingFileError);
      }
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  Future<void> logout() async {
    await ref.read(sessionProvider.notifier).logout();
    if (!mounted) return;
    final f = ref.read(sessionProvider).failure;
    if (f != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(f.toMessage(context.l10n))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = ref.watch(profileProvider),
        l = context.l10n,
        p = m.profile,
        edit = widget.section == 'edit',
        settings = widget.section == 'settings';
    if (initialized != m) {
      initialized = m;
      if (p == null || m.stale) Future.microtask(m.load);
    }
    final stamp = '${p?.id}:${p?.updatedAt}:${m.pendingKey}';
    if (p != null && synced != stamp) {
      synced = stamp;
      final body = m.pendingBody;
      name.text = body?['name'] as String? ?? p.name ?? '';
      email.text = body?['email'] as String? ?? p.email ?? '';
    }
    final disabled = m.busy || picking || m.stale || m.pending;
    final overview = widget.customer && !edit && !settings && p != null
        ? ref.watch(customerProfileOverviewProvider)
        : const AsyncValue<CustomerProfileOverview>.loading();
    final address = overview.asData?.value.address;
    final location = address == null
        ? null
        : [address.city, address.state]
            .where((s) => s.trim().isNotEmpty)
            .join(', ');
    Widget row(String label, String? path) => widget.customer
        ? CustomerProfileMenuRow(
            title: label,
            icon: path?.contains('address') == true
                ? Icons.location_on_outlined
                : path?.contains('expenses') == true
                    ? Icons.currency_rupee
                    : path?.contains('settings') == true
                        ? Icons.settings_outlined
                        : path?.contains('about') == true
                            ? Icons.info_outline
                            : path?.contains('help') == true
                                ? Icons.help_outline
                                : Icons.person_outline,
            subtitle: path == null ? l.dashAvailableSoon : null,
            onTap: path == null ? null : () => context.push(path))
        : SbMenuRow(
            title: label,
            icon: path?.contains('address') == true
                ? Icons.location_on_outlined
                : path?.contains('settings') == true
                    ? Icons.settings_outlined
                    : Icons.person_outline,
            subtitle: path == null ? l.dashAvailableSoon : null,
            onTap: path == null ? null : () => context.push(path));
    Widget avatar() => Semantics(
        image: true,
        label: l.profilePhoto,
        child: SizedBox(
            height: 96,
            width: 96,
            child: m.photo == null
                ? const Icon(Icons.person_outline, size: 64)
                : Image.memory(m.photo!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.person_outline, size: 64))));
    Widget frame({required SbAppBar appBar, required Widget body}) =>
        widget.customer
            ? CustomerAccountReferenceFrame(appBar: appBar, body: body)
            : SbScaffold(appBar: appBar, body: body);
    return frame(
        appBar: SbAppBar(
            actions: widget.customer && !edit && !settings
                ? [
                    IconButton(
                        tooltip: l.notificationsPreferences,
                        onPressed: () => context.push(
                            const CommonRoute(CommonPage.notifications)
                                .location),
                        icon: const Icon(Icons.notifications_outlined)),
                    IconButton(
                        tooltip: l.routeSettings,
                        onPressed: () => context.push('/account/settings'),
                        icon: const Icon(Icons.settings_outlined))
                  ]
                : widget.customer
                    ? [
                        IconButton(
                            tooltip: l.onboardingRefresh,
                            onPressed: m.busy || picking ? null : m.load,
                            icon: const Icon(Icons.refresh))
                      ]
                    : null,
            title: Text(edit
                ? l.profileEdit
                : settings
                    ? l.routeSettings
                    : widget.customer
                        ? l.customerProfileTitle
                        : l.navProfile)),
        body: SafeArea(
            child: RefreshIndicator(
                onRefresh: () async {
                  await m.load();
                  if (widget.customer) {
                    ref.invalidate(customerProfileOverviewProvider);
                  }
                },
                child: SbListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: SbInsets.screen,
                    children: [
                      if (m.busy || picking) const SbSkeleton(lines: 2),
                      if (m.failure != null)
                        Semantics(
                            liveRegion: true,
                            child: Text(m.failure!.toMessage(l))),
                      if (m.stale && p != null) Text(l.profileOffline),
                      if (m.cacheUnavailable) Text(l.dashCacheUnavailable),
                      if (m.photoUnavailable) Text(l.profilePhotoUnavailable),
                      if (localError != null) Text(localError!),
                      if (!widget.customer)
                        SbButton(
                            variant: SbButtonVariant.tertiary,
                            label: l.onboardingRefresh,
                            onPressed: m.busy || picking ? null : m.load),
                      if (m.pending) ...[
                        Text(l.settingsFrozen),
                        SbButton(
                            label: l.settingsRetry,
                            onPressed: m.busy || m.stale || m.terminal
                                ? null
                                : m.retry),
                        if (m.terminal)
                          SbButton(
                              label: l.settingsReviewConflict,
                              onPressed: m.busy ? null : m.review)
                      ],
                      if (edit && p != null) ...[
                        avatar(),
                        SbActionGroup(children: [
                          SbButton(
                              label: l.profileChoosePhoto,
                              onPressed: disabled ? null : () => photo(m)),
                          SbButton(
                              label: l.profileRemovePhoto,
                              onPressed: disabled || m.selectedPhoto == null
                                  ? null
                                  : m.removePhoto)
                        ]),
                        if (m.photoStaged) Text(l.profilePhotoStaged),
                        Text(l.profileEmailNote),
                        Form(
                            key: form,
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: 4,
                                children: [
                                  SbFieldLabel(
                                      label: l.profileName,
                                      controller: name,
                                      maxLength: 120,
                                      child: TextFormField(
                                          controller: name,
                                          enabled: !disabled,
                                          maxLength: 120,
                                          decoration: InputDecoration(
                                            counterText:
                                                SbFieldLabel.counterText(name),
                                          ),
                                          validator: (s) =>
                                              (s ?? '').trim().isEmpty
                                                  ? l.onboardingInvalid
                                                  : null)),
                                  SbFieldLabel(
                                      label: l.profileEmail,
                                      controller: email,
                                      maxLength: 254,
                                      child: TextFormField(
                                          controller: email,
                                          enabled: !disabled,
                                          maxLength: 254,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          autocorrect: false,
                                          decoration: InputDecoration(
                                            counterText:
                                                SbFieldLabel.counterText(email),
                                          ),
                                          validator: (s) {
                                            final v = (s ?? '').trim();
                                            return v.isEmpty ||
                                                    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                                        .hasMatch(v)
                                                ? null
                                                : l.onboardingInvalid;
                                          })),
                                  Text(l.profileMobile),
                                  SelectableText(p.mobile),
                                  Text(l.profileMobileReadOnly),
                                  SbButton(
                                      label: l.profileSave,
                                      onPressed: disabled
                                          ? null
                                          : () {
                                              if (form.currentState!
                                                  .validate()) {
                                                m.save(name.text, email.text);
                                              }
                                            }),
                                ])),
                      ] else if (settings) ...[
                        row(
                            l.notificationsPreferences,
                            const CommonRoute(CommonPage.notifications)
                                .location),
                        row(l.profileSwitchRole,
                            const CommonRoute(CommonPage.switchRole).location),
                        row(l.dashHelp, '/account/help'),
                        row(l.profileAbout, '/account/about'),
                        SbButton(
                            label: l.profileClearCache,
                            onPressed: m.busy
                                ? null
                                : () async {
                                    final yes = await showDialog<bool>(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                                scrollable: true,
                                                title:
                                                    Text(l.profileClearCache),
                                                content:
                                                    Text(l.profileCacheHelp),
                                                actions: [
                                                  TextButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                              ctx, false),
                                                      child: Text(
                                                          l.settingsCancel)),
                                                  FilledButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                              ctx, true),
                                                      child: Text(
                                                          l.profileClearCache))
                                                ]));
                                    if (yes == true) await m.clearCache();
                                  }),
                        row(l.settingsDelete,
                            const AccountDeletionRoute().location),
                        SbButton(
                            label: l.authLogout,
                            onPressed: m.busy ? null : logout),
                      ] else if (p != null) ...[
                        if (widget.customer)
                          CustomerProfileIdentity(
                              avatar: avatar(),
                              name: p.name ?? l.profileNameMissing,
                              mobile: p.mobile,
                              email: p.email,
                              location: location,
                              onEdit: () =>
                                  context.push('/account/profile/edit'))
                        else
                          SbPanel(children: [
                            Row(children: [
                              ClipOval(
                                  child: SizedBox(
                                      width: 64, height: 64, child: avatar())),
                              const SizedBox(width: 14),
                              Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      spacing: 4,
                                      children: [
                                    Text(p.name ?? l.profileNameMissing,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge),
                                    SelectableText(p.mobile),
                                    Text(p.email ?? l.profileNoEmail),
                                  ])),
                            ])
                          ]),
                      ] else if (!m.busy)
                        Text(l.profileUnavailable),
                      if (!edit && !settings) ...[
                        if (widget.customer) ...[
                          CustomerProfileStats(data: overview),
                          if (overview.hasError)
                            Row(children: [
                              Expanded(
                                  child:
                                      Text(l.customerRefOverviewUnavailable)),
                              TextButton(
                                  onPressed: () => ref.invalidate(
                                      customerProfileOverviewProvider),
                                  child: Text(l.authRetry))
                            ]),
                          CustomerProfileMenuGroup(children: [
                            CustomerProfileMenuRow(
                                title: l.customerRefMyAccount,
                                subtitle: l.customerRefAccountHelp,
                                icon: Icons.person_outline,
                                onTap: () =>
                                    context.push('/account/profile/edit')),
                            row(l.customerRefDeliveryAddresses,
                                const CustomerAddressesRoute().location),
                            row(l.expensesTitle,
                                const CustomerExpensesRoute().location),
                            CustomerProfileMenuRow(
                                title: l.customerRefNotifications,
                                subtitle: l.customerRefNotificationHelp,
                                icon: Icons.notifications_outlined,
                                onTap: () => context.push(
                                    const CommonRoute(CommonPage.notifications)
                                        .location)),
                            row(l.customerRefHelpSupport, '/account/help'),
                            row(l.profileAbout, '/account/about'),
                          ]),
                          OutlinedButton.icon(
                              onPressed: m.busy ? null : logout,
                              icon: const Icon(Icons.logout),
                              label: Text(l.authLogout),
                              style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFFE22B11),
                                  side: const BorderSide(
                                      color: Color(0xFFE84822)),
                                  shape: const StadiumBorder(),
                                  minimumSize:
                                      const Size(double.infinity, 48))),
                        ] else ...[
                          if (!widget.customer || p == null)
                            row(l.profileEdit, '/account/profile/edit'),
                          if (widget.customer)
                            row(l.expensesTitle,
                                const CustomerExpensesRoute().location),
                          if (widget.customer)
                            row(l.profileAddresses,
                                const CustomerAddressesRoute().location),
                          row(l.routeSettings, '/account/settings'),
                          row(l.profileAbout, '/account/about'),
                        ],
                      ],
                      if (!edit && !settings && !widget.customer)
                        row(l.dashHelp, '/account/help'),
                    ]))));
  }
}

final profileVersionProvider = FutureProvider.autoDispose<String>(
    (ref) => ref.read(androidAppInfoProvider).version());

class ProfileAboutPage extends ConsumerWidget {
  const ProfileAboutPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n,
        version = ref.watch(profileVersionProvider).asData?.value;
    return SbScaffold(
        appBar: SbAppBar(title: Text(l.profileAbout)),
        body: SafeArea(
            child: SbListView(padding: SbInsets.screen, children: [
          Text(l.appName, style: Theme.of(context).textTheme.headlineSmall),
          Text(l.profileVersion(version ?? l.profileUnknownVersion)),
          SbButton(
              label: l.profileLicenses,
              onPressed: () => showLicensePage(
                  context: context,
                  applicationName: l.appName,
                  applicationVersion: version)),
          SbButton(
              variant: SbButtonVariant.tertiary,
              label: l.authTerms,
              onPressed: () => context.push('/account/legal/TERMS')),
          SbButton(
              variant: SbButtonVariant.tertiary,
              label: l.authPrivacy,
              onPressed: () => context.push('/account/legal/PRIVACY')),
        ])));
  }
}

class ProfileLegalPage extends ConsumerStatefulWidget {
  const ProfileLegalPage(
      {required this.type, this.allowSwitch = false, super.key});
  final String type;
  final bool allowSwitch;
  @override
  ConsumerState<ProfileLegalPage> createState() => _LegalState();
}

class _LegalState extends ConsumerState<ProfileLegalPage> {
  ProfileLegalController? initialized;
  String? selectedType;
  @override
  void didUpdateWidget(ProfileLegalPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.type != widget.type) {
      selectedType = null;
      initialized = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = selectedType ?? widget.type;
    final m = ref.watch(profileLegalProvider(type)),
        l = context.l10n,
        v = m.value;
    if (initialized != m) {
      initialized = m;
      if (m.value == null || m.stale) Future.microtask(m.load);
    }
    return SbScaffold(
        appBar: SbAppBar(
            title: Text(type == 'TERMS' ? l.authTerms : l.authPrivacy)),
        body: SafeArea(
            child: SbListView(padding: SbInsets.screen, children: [
          if (widget.allowSwitch)
            SbActionGroup(children: [
              SbButton(
                  variant: SbButtonVariant.tertiary,
                  label: l.authTerms,
                  onPressed: m.busy || type == 'TERMS'
                      ? null
                      : () => setState(() => selectedType = 'TERMS')),
              SbButton(
                  variant: SbButtonVariant.tertiary,
                  label: l.authPrivacy,
                  onPressed: m.busy || type == 'PRIVACY'
                      ? null
                      : () => setState(() => selectedType = 'PRIVACY')),
            ]),
          if (m.busy) const SbSkeleton(lines: 3),
          if (m.failure != null)
            Text(m.failure!.code == 'LEGAL_NOT_PUBLISHED'
                ? l.legalPendingContent
                : l.profileLegalUnavailable),
          if (m.stale && v != null) Text(l.profileLegalStale),
          if (!m.busy)
            SbButton(
                label: m.failure != null || m.stale
                    ? l.authRetry
                    : l.notificationsRefresh,
                variant: SbButtonVariant.secondary,
                onPressed: m.load),
          if (v != null) ...[
            Text(v.title, style: Theme.of(context).textTheme.titleLarge),
            Text(l.profileLegalVersion(v.version)),
            SelectableText(v.text)
          ],
        ])));
  }
}
