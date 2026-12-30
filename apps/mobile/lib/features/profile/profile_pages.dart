// T-126 / S-C-27/33/36; T-197 approved Expenses access. No deferred finance/referral/payment-method navigation.
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../core/widgets/remaining_reference.dart';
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
                    : path?.contains('notification') == true
                        ? Icons.notifications_none_outlined
                        : path?.contains('switch') == true
                            ? Icons.swap_horiz
                            : path?.contains('about') == true
                                ? Icons.info_outline
                                : path?.contains('help') == true
                                    ? Icons.help_outline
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
                ? (widget.customer
                    ? const Icon(Icons.person_outline, size: 64)
                    : CircleAvatar(
                        backgroundColor: remainingPeach,
                        foregroundColor: remainingOrange,
                        child: Text(
                            (p?.name ?? '')
                                .trim()
                                .split(RegExp(r'\s+'))
                                .where((s) => s.isNotEmpty)
                                .take(2)
                                .map((s) => s.characters.first)
                                .join(),
                            style: const TextStyle(
                                fontSize: 26, fontWeight: FontWeight.w800))))
                : Image.memory(m.photo!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.person_outline, size: 64))));
    final editSave = SbButton(
        icon: Icons.check,
        label: l.profileSave,
        onPressed: disabled
            ? null
            : () {
                if (form.currentState!.validate()) {
                  m.save(name.text, email.text);
                }
              });
    final settingsLogout = SbButton(
        variant: SbButtonVariant.secondary,
        label: l.authLogout,
        onPressed: m.busy ? null : logout);
    Widget frame(
            {required SbAppBar appBar, required Widget body, Widget? footer}) =>
        widget.customer
            ? CustomerAccountReferenceFrame(
                appBar: appBar,
                body: footer == null
                    ? body
                    : Column(children: [Expanded(child: body), footer]))
            : RemainingReferencePage(
                bottomNavigationBar: footer,
                role: RemainingRole.account,
                title: edit
                    ? l.remainingSharedAccountEditTitle
                    : settings
                        ? l.remainingSharedAccountSettingsTitle
                        : l.remainingSharedAccountProfileTitle,
                subtitle: edit
                    ? l.remainingSharedAccountEditSubtitle
                    : settings
                        ? l.remainingSharedAccountSettingsSubtitle
                        : l.remainingSharedAccountProfileSubtitle,
                icon: edit
                    ? Icons.edit_outlined
                    : settings
                        ? Icons.settings_outlined
                        : Icons.person_outline,
                appBar: appBar,
                body: body);
    return frame(
        footer: edit && p != null
            ? RemainingFooter(child: editSave)
            : settings
                ? RemainingFooter(child: settingsLogout)
                : null,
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
                    : [
                        RemainingIconAction(
                            label: l.onboardingRefresh,
                            icon: Icons.refresh,
                            onPressed: m.busy || picking ? null : m.load)
                      ],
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
                      if (!widget.customer) const SizedBox.shrink(),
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
                        RemainingSection(children: [
                          Stack(alignment: Alignment.topCenter, children: [
                            Center(
                                child: SizedBox(
                                    width: 84,
                                    height: 84,
                                    child: Stack(
                                        fit: StackFit.expand,
                                        clipBehavior: Clip.none,
                                        children: [
                                          Align(alignment: Alignment.topLeft,
                                              child: SizedBox.square(dimension: 75, child: avatar())),
                                          Positioned(
                                              bottom: 0,
                                              right: 0,
                                              child: IconButton.filled(
                                                  tooltip: l.profileChoosePhoto,
                                                  onPressed: disabled
                                                      ? null
                                                      : () => photo(m),
                                                  style: IconButton.styleFrom(
                                                      backgroundColor:
                                                          remainingOrange,
                                                      foregroundColor:
                                                          Colors.white,
                                                      minimumSize:
                                                          const Size(48, 48)),
                                                  icon: const Icon(
                                                      Icons.camera_alt_outlined,
                                                      size: 21))),
                                        ]))),
                            Align(
                                alignment: Alignment.topRight,
                                child: RemainingIconAction(
                                    label: l.profileRemovePhoto,
                                    icon: Icons.delete_outline,
                                    onPressed:
                                        disabled || m.selectedPhoto == null
                                            ? null
                                            : m.removePhoto)),
                          ]),
                          Center(
                              child: Text(l.profilePhoto,
                                  style:
                                      Theme.of(context).textTheme.bodySmall)),
                        ]),
                        if (m.photoStaged) Text(l.profilePhotoStaged),
                        Form(
                            key: form,
                            child: RemainingSection(
                                trailing: Tooltip(
                                    message: l.profileEmailNote,
                                    child: const SizedBox.square(
                                        dimension: 48,
                                        child: Icon(Icons.info_outline,
                                            color: remainingOrange, size: 20))),
                                title: l.remainingPersonalDetails,
                                icon: Icons.person_outline,
                                children: [
                                  SbFieldLabel(
                                      showCounter: false,
                                      label: l.profileName,
                                      controller: name,
                                      maxLength: 120,
                                      child: TextFormField(
                                          controller: name,
                                          enabled: !disabled,
                                          maxLength: 120,
                                          decoration: InputDecoration(
                                              counterText:
                                                  SbFieldLabel.counterText(
                                                      name)),
                                          validator: (s) =>
                                              (s ?? '').trim().isEmpty
                                                  ? l.onboardingInvalid
                                                  : null)),
                                  SbFieldLabel(
                                      showCounter: false,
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
                                                  SbFieldLabel.counterText(
                                                      email)),
                                          validator: (s) {
                                            final v = (s ?? '').trim();
                                            return v.isEmpty ||
                                                    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                                        .hasMatch(v)
                                                ? null
                                                : l.onboardingInvalid;
                                          })),
                                  RemainingFact(
                                      icon: Icons.phone_outlined,
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          spacing: 4,
                                          children: [
                                            Text(l.profileMobile,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleSmall),
                                            SelectableText(p.mobile),
                                            Text(l.profileMobileReadOnly,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall),
                                          ]))
                                ])),
                      ] else if (settings) ...[
                        RemainingMenu(children: [
                          row(
                              l.notificationsPreferences,
                              const CommonRoute(CommonPage.notifications)
                                  .location),
                          row(
                              l.profileSwitchRole,
                              const CommonRoute(CommonPage.switchRole)
                                  .location),
                          row(l.dashHelp, '/account/help'),
                          row(l.profileAbout, '/account/about'),
                        ]),
                        RemainingSection(
                            title: l.remainingDeviceData,
                            icon: Icons.storage_outlined,
                            children: [
                              Text(l.profileCacheHelp,
                                  style: Theme.of(context).textTheme.bodySmall),
                              SbButton(
                                  variant: SbButtonVariant.tertiary,
                                  label: l.profileClearCache,
                                  onPressed: m.busy
                                      ? null
                                      : () async {
                                          final yes = await showDialog<bool>(
                                              context: context,
                                              builder: (ctx) => AlertDialog(
                                                      scrollable: true,
                                                      title: Text(
                                                          l.profileClearCache),
                                                      content: Text(
                                                          l.profileCacheHelp),
                                                      actions: [
                                                        TextButton(
                                                            onPressed: () =>
                                                                Navigator.pop(
                                                                    ctx, false),
                                                            child: Text(l
                                                                .settingsCancel)),
                                                        FilledButton(
                                                            onPressed: () =>
                                                                Navigator.pop(
                                                                    ctx, true),
                                                            child: Text(l
                                                                .profileClearCache))
                                                      ]));
                                          if (yes == true) await m.clearCache();
                                        })
                            ]),
                        row(l.settingsDelete,
                            const AccountDeletionRoute().location),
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
                          RemainingSection(children: [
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
                          RemainingMenu(children: [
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
                            row(l.dashHelp, '/account/help'),
                          ]),
                        ],
                      ],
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
    return RemainingReferencePage(
        role: RemainingRole.account,
        title: l.remainingSharedAboutTitle,
        subtitle: l.remainingSharedAboutSubtitle,
        icon: Icons.info_outline,
        appBar: SbAppBar(title: Text(l.profileAbout)),
        body: SafeArea(
            child: SbListView(padding: SbInsets.screen, children: [
          RemainingSection(tint: true, children: [
            Center(
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                  const Icon(Icons.shopping_bag_outlined,
                      color: remainingOrange, size: 30),
                  Text(l.appName,
                      style: Theme.of(context).textTheme.titleMedium),
                  Text(l.profileVersion(version ?? l.profileUnknownVersion),
                      style: Theme.of(context).textTheme.bodySmall)
                ]))
          ]),
          RemainingMenu(children: [
            SbMenuRow(
                title: l.profileLicenses,
                icon: Icons.code_outlined,
                onTap: () => showLicensePage(
                    context: context,
                    applicationName: l.appName,
                    applicationVersion: version)),
            SbMenuRow(
                title: l.authTerms,
                icon: Icons.description_outlined,
                onTap: () => context.push('/account/legal/TERMS')),
            SbMenuRow(
                title: l.authPrivacy,
                icon: Icons.shield_outlined,
                onTap: () => context.push('/account/legal/PRIVACY')),
          ]),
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
    return RemainingReferencePage(
        role: RemainingRole.account,
        title: type == 'TERMS' ? l.remainingSharedLegalTitle : l.authPrivacy,
        subtitle: l.remainingSharedLegalSubtitle,
        icon: Icons.description_outlined,
        appBar: SbAppBar(actions: [
          RemainingIconAction(
              label: m.failure != null || m.stale
                  ? l.authRetry
                  : l.notificationsRefresh,
              icon: Icons.refresh,
              onPressed: m.load)
        ], title: Text(type == 'TERMS' ? l.authTerms : l.authPrivacy)),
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
          if (!m.busy) const SizedBox.shrink(),
          if (v != null)
            RemainingSection(icon: Icons.description_outlined, children: [
              Text(v.title, style: Theme.of(context).textTheme.titleLarge),
              Text(l.profileLegalVersion(v.version)),
              SelectableText(v.text)
            ]),
        ])));
  }
}
