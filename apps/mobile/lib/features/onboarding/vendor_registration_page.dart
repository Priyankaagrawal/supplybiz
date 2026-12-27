// T-222 / S-V-02–05 / ADR-053. Existing login and OTP are unchanged.
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:uuid/uuid.dart';
import '../../core/l10n/l10n.dart';
import '../../core/storage/onboarding_device.dart';
import '../../core/widgets/location_assist.dart';
import '../auth/session_controller.dart';
import '../auth/auth_pages.dart' show authEnabledProvider;
import 'onboarding_controller.dart';

const _orange = Color(0xFFFF5900);

class VendorRegistrationPage extends ConsumerStatefulWidget {
  const VendorRegistrationPage({this.optionalProfile = false, super.key});
  final bool optionalProfile;
  @override
  ConsumerState<VendorRegistrationPage> createState() => _RegistrationState();
}

class _RegistrationState extends ConsumerState<VendorRegistrationPage> {
  final locationDetails = ExpansibleController();
  final form = GlobalKey<FormState>(),
      fields = <String, TextEditingController>{};
  bool locating = false, picking = false, secure = false, bank = false;
  final secureOwner = const Uuid().v4();
  (Uint8List, bool, String)? pendingPhoto;
  String? error;
  @override
  void initState() {
    super.initState();
    if (widget.optionalProfile) {
      protect();
    } else {
      secure = true;
    }
  }

  Future<void> protect() async {
    try {
      await const OnboardingDevice().secure(true, secureOwner);
      if (mounted) setState(() => secure = true);
    } catch (_) {
      if (mounted) setState(() => error = context.l10n.onboardingSecureError);
    }
  }

  @override
  void dispose() {
    locationDetails.dispose();
    for (final c in fields.values) {
      c.dispose();
    }
    if (widget.optionalProfile) {
      const OnboardingDevice()
          .secure(false, secureOwner)
          .catchError((Object _) {});
    }
    super.dispose();
  }

  TextEditingController c(
          String key, OnboardingController m) =>
      fields.putIfAbsent(
          key,
          () => TextEditingController(
              text: m.values[key] ??
                  (key == 'ownerName' ? m.profile?.ownerName : null) ??
                  ''));
  void home(OnboardingController m) {
    m.finishRegistrationReview();
    context.go('/vendor/home');
  }

  Widget field(OnboardingController m, String key, String label,
          {int min = 1,
          int max = 120,
          String? pattern,
          bool numeric = false,
          bool secret = false,
          int lines = 1}) =>
      SbFieldLabel(
          label: label,
          child: TextFormField(
              key: ValueKey('registration:$key'),
              controller: c(key, m),
              enabled: !m.busy && !picking && !locating && secure,
              obscureText: secret,
              enableSuggestions: !secret,
              autocorrect: !secret,
              maxLines: lines,
              keyboardType: numeric ? TextInputType.number : TextInputType.text,
              decoration: const InputDecoration(),
              onChanged: (v) => m.edit(key, v),
              validator: (v) {
                final s = (v ?? '').trim();
                return s.length < min ||
                        s.length > max ||
                        (pattern != null && !RegExp(pattern).hasMatch(s))
                    ? context.l10n.onboardingInvalid
                    : null;
              }));
  Future<void> save(OnboardingController m) async {
    for (final entry in fields.entries) {
      m.edit(entry.key, entry.value.text);
    }
    if (!widget.optionalProfile &&
        (c('state', m).text.trim().isEmpty ||
            double.tryParse(c('latitude', m).text) == null ||
            double.tryParse(c('longitude', m).text) == null)) {
      locationDetails.expand();
    }
    if (!form.currentState!.validate()) return;
    setState(() => error = null);
    if (widget.optionalProfile) {
      if (bank &&
          c('accountNumber', m).text !=
              c('accountNumberConfirmation', m).text) {
        setState(() => error = context.l10n.regBankMismatch);
        return;
      }
      await m.saveOptionalProfile(saveBank: bank);
      if (mounted && m.failure == null) {
        home(m);
      }
    } else {
      await m.register();
    }
  }

  Future<void> photo(OnboardingController m) async {
    setState(() => picking = true);
    try {
      var p = pendingPhoto;
      if (p == null) {
        final f = await const OnboardingDevice().pick();
        if (!mounted || f == null) return;
        p = (f['bytes'] as Uint8List, f['pdf'] as bool, const Uuid().v4());
        pendingPhoto = p;
      }
      await m.upload('shopPhotoMediaId', p.$1, pdf: p.$2, key: p.$3);
      if (m.failure == null) pendingPhoto = null;
    } catch (_) {
      if (mounted) setState(() => error = context.l10n.onboardingFileError);
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = ref.watch(onboardingProvider), l = context.l10n;
    final disabled = m.busy || picking || locating || !secure;
    final success = m.registrationReview && !widget.optionalProfile;
    final title = widget.optionalProfile
        ? l.regCompleteProfile
        : success
            ? l.regComplete
            : l.regBusinessTitle;
    final mobile =
        m.profile?.mobile ?? ref.watch(sessionProvider).user?.mobile ?? '';
    final selectedCategory =
        m.categories.any((row) => row.id == m.values['categoryId'])
            ? m.values['categoryId']
            : null;
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
            toolbarHeight: 76,
            foregroundColor: Colors.white,
            backgroundColor: _orange,
            flexibleSpace: const DecoratedBox(
                decoration: BoxDecoration(
                    gradient: LinearGradient(
                        colors: [Color(0xFFFF8A00), Color(0xFFFF4500)]))),
            title: Row(children: [
              const Icon(Icons.shopping_bag_outlined, size: 32),
              const SizedBox(width: 10),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(l.appName,
                        style: const TextStyle(
                            fontSize: 23, fontWeight: FontWeight.w800)),
                    Text(title, style: const TextStyle(fontSize: 12))
                  ]))
            ]),
            actions: [
              IconButton(
                  tooltip: l.routeSettings,
                  onPressed:
                      disabled ? null : () => context.go('/common/settings'),
                  icon: const Icon(Icons.manage_accounts_outlined))
            ]),
        body: SafeArea(
            child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: !m.ready
                        ? Center(
                            child: m.failure == null
                                ? const CircularProgressIndicator()
                                : Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                        Text(m.failure!.toMessage(l)),
                                        TextButton(
                                            onPressed: m.load,
                                            child: Text(l.authRetry))
                                      ]))
                        : !secure
                            ? Center(
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                    Text(l.onboardingSecureError),
                                    TextButton(
                                        onPressed: protect,
                                        child: Text(l.authRetry))
                                  ]))
                            : SingleChildScrollView(
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    spacing: 12,
                                    children: [
                                      if (m.busy || picking || locating)
                                        const LinearProgressIndicator(),
                                      if (m.failure != null)
                                        Semantics(
                                            liveRegion: true,
                                            child:
                                                Text(m.failure!.toMessage(l))),
                                      if (error != null)
                                        Semantics(
                                            liveRegion: true,
                                            child: Text(error!)),
                                      if (success) ...[
                                        const Icon(Icons.check_circle_outline,
                                            color: Color(0xFF078A24), size: 58),
                                        Text(l.regSuccess,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineSmall,
                                            textAlign: TextAlign.center),
                                        Text(l.regTrialActive,
                                            textAlign: TextAlign.center),
                                        _Box(children: [
                                          Text(l.regVendorId),
                                          SelectableText(m.profile!.id,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleLarge),
                                          const Divider(),
                                          Text(l.regBasicTrial,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium),
                                          if (m.profile!.trialEndsAt != null)
                                            Text(l.regTrialUntil(m
                                                .profile!.trialEndsAt!
                                                .toUtc()
                                                .add(const Duration(
                                                    hours: 5, minutes: 30))
                                                .toIso8601String()
                                                .substring(0, 16)
                                                .replaceAll('T', ' ')))
                                        ]),
                                        Text(l.regKycNotRequired),
                                        _primary(
                                            l.onboardingContinue,
                                            disabled
                                                ? null
                                                : () {
                                                    m.finishRegistrationReview();
                                                    context.go(
                                                        '/vendor/registration-profile');
                                                  }),
                                      ] else if (widget.optionalProfile) ...[
                                        Row(children: [
                                          Expanded(
                                              child: Text(l.regCompleteProfile,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .headlineSmall)),
                                          TextButton(
                                              onPressed: disabled
                                                  ? null
                                                  : () => home(m),
                                              child: Text(l.regSkip))
                                        ]),
                                        Text(l.regOptionalHelp),
                                        Form(
                                            key: form,
                                            child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.stretch,
                                                spacing: 12,
                                                children: [
                                                  _Box(children: [
                                                    ListTile(
                                                        contentPadding:
                                                            EdgeInsets.zero,
                                                        leading: const Icon(
                                                            Icons
                                                                .photo_camera_outlined,
                                                            color: _orange),
                                                        title: Text(l
                                                            .onboardingShopPhoto),
                                                        trailing: m
                                                                    .values[
                                                                        'shopPhotoMediaId']
                                                                    ?.isNotEmpty ==
                                                                true
                                                            ? const Icon(
                                                                Icons
                                                                    .check_circle_outline,
                                                                color: Colors
                                                                    .green)
                                                            : null),
                                                    if (m
                                                            .values[
                                                                'shopPhotoMediaId']
                                                            ?.isNotEmpty ==
                                                        true)
                                                      FutureBuilder<Uint8List>(
                                                          future: m.content(m.values[
                                                              'shopPhotoMediaId']!),
                                                          builder: (context, s) => s
                                                                  .hasData
                                                              ? Image.memory(s.data!,
                                                                  height: 100,
                                                                  fit: BoxFit
                                                                      .contain,
                                                                  errorBuilder: (_,
                                                                          __,
                                                                          ___) =>
                                                                      Text(l.onboardingPreviewError))
                                                              : const SizedBox.shrink()),
                                                    OutlinedButton.icon(
                                                        onPressed: disabled
                                                            ? null
                                                            : () => photo(m),
                                                        icon: const Icon(Icons
                                                            .camera_alt_outlined),
                                                        label: Text(
                                                            l.regAddShopPhoto))
                                                  ]),
                                                  _Box(children: [
                                                    ExpansionTile(
                                                        tilePadding:
                                                            EdgeInsets.zero,
                                                        initiallyExpanded: true,
                                                        maintainState: true,
                                                        leading: const Icon(
                                                            Icons
                                                                .person_outline,
                                                            color: _orange),
                                                        title: Text(
                                                            l.regOwnerDetails),
                                                        children: [
                                                          field(m, 'ownerName',
                                                              l.regOwnerName,
                                                              min: 2)
                                                        ])
                                                  ]),
                                                  _Box(children: [
                                                    ExpansionTile(
                                                        tilePadding:
                                                            EdgeInsets.zero,
                                                        maintainState: true,
                                                        leading: const Icon(
                                                            Icons
                                                                .account_balance_outlined,
                                                            color: _orange),
                                                        title: Text(
                                                            l.regBankDetails),
                                                        subtitle: m.profile
                                                                    ?.bankAccountLast4 ==
                                                                null
                                                            ? null
                                                            : Text(l.onboardingMaskedAccount(m
                                                                .profile!
                                                                .bankAccountLast4!)),
                                                        children: [
                                                          SwitchListTile(
                                                              contentPadding:
                                                                  EdgeInsets
                                                                      .zero,
                                                              title: Text(
                                                                  l.regAddBank),
                                                              value: bank,
                                                              onChanged: disabled
                                                                  ? null
                                                                  : (v) => setState(
                                                                      () => bank =
                                                                          v)),
                                                          if (bank) ...[
                                                            field(
                                                                m,
                                                                'holderName',
                                                                l.onboardingHolder,
                                                                min: 2),
                                                            field(m, 'bankName',
                                                                l.onboardingBank,
                                                                min: 2),
                                                            field(
                                                                m,
                                                                'accountNumber',
                                                                l
                                                                    .onboardingAccount,
                                                                min: 9,
                                                                max: 18,
                                                                pattern:
                                                                    r'^\d{9,18}$',
                                                                numeric: true,
                                                                secret: true),
                                                            field(
                                                                m,
                                                                'accountNumberConfirmation',
                                                                l
                                                                    .onboardingConfirmAccount,
                                                                min: 9,
                                                                max: 18,
                                                                pattern:
                                                                    r'^\d{9,18}$',
                                                                numeric: true,
                                                                secret: true),
                                                            field(m, 'ifsc',
                                                                l.onboardingIfsc,
                                                                max: 11,
                                                                pattern:
                                                                    r'^[A-Z]{4}0[A-Z0-9]{6}$')
                                                          ],
                                                          Text(l.regBankHelp)
                                                        ])
                                                  ]),
                                                ])),
                                        _primary(l.regSaveDashboard,
                                            disabled ? null : () => save(m)),
                                        TextButton(
                                            onPressed:
                                                disabled ? null : () => home(m),
                                            child: Text(l.regLater)),
                                      ] else ...[
                                        Text(l.regBusinessTitle,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineSmall),
                                        Text(l.regBusinessHelp),
                                        _Box(children: [
                                          Row(children: [
                                            const Icon(Icons.verified_outlined,
                                                color: Colors.green),
                                            const SizedBox(width: 8),
                                            Expanded(child: Text(mobile)),
                                            Text(l.regMobileVerified,
                                                style: const TextStyle(
                                                    color: Colors.green))
                                          ])
                                        ]),
                                        Form(
                                            key: form,
                                            child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.stretch,
                                                spacing: 12,
                                                children: [
                                                  field(m, 'ownerName',
                                                      l.regOwnerName,
                                                      min: 2),
                                                  field(m, 'businessName',
                                                      l.onboardingBusinessName,
                                                      min: 2, max: 80),
                                                  SbFieldLabel(
                                                      label: l.regCategory,
                                                      child: DropdownButtonFormField<
                                                              String>(
                                                          key: ValueKey(
                                                              'registration-category:$selectedCategory'),
                                                          initialValue:
                                                              selectedCategory,
                                                          isExpanded: true,
                                                          items: [
                                                            for (final row
                                                                in m.categories)
                                                              DropdownMenuItem(
                                                                  value: row.id,
                                                                  child: Text(
                                                                      row.name))
                                                          ],
                                                          onChanged: disabled
                                                              ? null
                                                              : (v) {
                                                                  if (v !=
                                                                      null) {
                                                                    m.edit(
                                                                        'categoryId',
                                                                        v);
                                                                  }
                                                                },
                                                          validator: (v) => v ==
                                                                  null
                                                              ? l.onboardingInvalid
                                                              : null)),
                                                  field(m, 'pincode',
                                                      l.onboardingPincode,
                                                      max: 6,
                                                      numeric: true,
                                                      pattern: r'^[1-9]\d{5}$'),
                                                  field(m, 'addressLine',
                                                      l.onboardingAddress,
                                                      min: 5,
                                                      max: 200,
                                                      lines: 2),
                                                  field(m, 'city', l.regCity),
                                                  ExpansionTile(
                                                      title: Text(
                                                          l.regLocationDetails),
                                                      maintainState: true,
                                                      controller:
                                                          locationDetails,
                                                      children: [
                                                        LocationAssist(
                                                            pincode:
                                                                c('pincode', m),
                                                            city: c('city', m),
                                                            state:
                                                                c('state', m),
                                                            latitude: c(
                                                                'latitude', m),
                                                            longitude: c(
                                                                'longitude', m),
                                                            enabled: !m.busy &&
                                                                !picking &&
                                                                secure,
                                                            query: () => [
                                                                  'addressLine',
                                                                  'city',
                                                                  'state',
                                                                  'pincode'
                                                                ]
                                                                    .map((k) =>
                                                                        c(k, m)
                                                                            .text)
                                                                    .join(', '),
                                                            onBusy: (v) =>
                                                                setState(() =>
                                                                    locating = v),
                                                            onChanged: () {
                                                              for (final k in [
                                                                'city',
                                                                'state',
                                                                'latitude',
                                                                'longitude'
                                                              ]) {
                                                                m.edit(
                                                                    k,
                                                                    c(k, m)
                                                                        .text);
                                                              }
                                                              setState(() {});
                                                            }),
                                                        field(m, 'state',
                                                            l.onboardingState),
                                                        _coordinate(
                                                            m,
                                                            'latitude',
                                                            l.onboardingLatitude,
                                                            90),
                                                        _coordinate(
                                                            m,
                                                            'longitude',
                                                            l.onboardingLongitude,
                                                            180)
                                                      ]),
                                                ])),
                                        _primary(l.regCreate,
                                            disabled ? null : () => save(m)),
                                        Text(l.regLaterHelp,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                            textAlign: TextAlign.center),
                                      ]
                                    ]))))));
  }

  Widget _coordinate(
          OnboardingController m, String key, String label, double bound) =>
      SbFieldLabel(
          label: label,
          child: TextFormField(
              controller: c(key, m),
              enabled: !m.busy && !locating,
              keyboardType: const TextInputType.numberWithOptions(
                  decimal: true, signed: true),
              onChanged: (v) => m.edit(key, v),
              validator: (v) {
                final n = double.tryParse(v ?? '');
                return n == null || !n.isFinite || n.abs() > bound
                    ? context.l10n.onboardingInvalid
                    : null;
              }));
  Widget _primary(String label, VoidCallback? tap) => FilledButton(
      onPressed: tap,
      style: FilledButton.styleFrom(
          backgroundColor: _orange,
          minimumSize: const Size(double.infinity, 48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      child: Text(label));
}

class _Box extends StatelessWidget {
  const _Box({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Card(
      margin: EdgeInsets.zero,
      child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: children)));
}

class VendorProfileCompletionCard extends ConsumerWidget {
  const VendorProfileCompletionCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(authEnabledProvider)) {
      return const SizedBox.shrink();
    }
    final m = ref.watch(onboardingProvider), l = context.l10n;
    if (!m.registered || m.profile?.profileComplete == true) {
      return const SizedBox.shrink();
    }
    return _Box(children: [
      Text(l.regCompleteProfile,
          style: Theme.of(context).textTheme.titleMedium),
      Text(l.regCompletionHelp),
      Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
              onPressed: () => context.push('/vendor/registration-profile'),
              icon: const Icon(Icons.person_outline),
              label: Text(l.regCompleteProfile)))
    ]);
  }
}
