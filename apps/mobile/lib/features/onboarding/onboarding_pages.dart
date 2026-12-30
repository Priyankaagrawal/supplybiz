// S-V-01–04: resumable category, business, private KYC and manual-review status.
import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../../core/widgets/remaining_reference.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/l10n/l10n.dart';
import '../../core/widgets/location_assist.dart';
import '../../core/network/app_failure.dart';
import '../../core/storage/onboarding_device.dart';
import 'mask_document.dart';
import '../../core/router/guards.dart';
import '../../core/router/routes.dart';
import 'onboarding_controller.dart';
import 'vendor_registration_page.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage(
      {super.key, this.reverification = false, this.kycOnly = false});
  final bool reverification;
  final bool kycOnly;
  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final form = GlobalKey<FormState>();
  final fields = <String, TextEditingController>{};
  int? editing;
  String? category;
  bool picking = false, secure = false, locating = false;
  final secureOwner = const Uuid().v4();
  String? localError;
  final pending = <String, (Uint8List, bool, String)>{};
  @override
  void initState() {
    super.initState();
    if (widget.reverification || widget.kycOnly) editing = 3;
    _secure();
  }

  Future<void> _secure() async {
    try {
      await const OnboardingDevice().secure(true, secureOwner);
      if (mounted) setState(() => secure = true);
    } catch (_) {
      if (mounted) setState(() => localError = 'secure');
    }
  }

  @override
  void dispose() {
    for (final controller in fields.values) {
      controller.dispose();
    }
    pending.clear();
    // Leaving the screen must proceed even if its native Activity was destroyed.
    const OnboardingDevice()
        .secure(false, secureOwner)
        .catchError((Object _) {});
    super.dispose();
  }

  TextEditingController controller(String key, OnboardingController model) =>
      fields.putIfAbsent(
          key, () => TextEditingController(text: model.values[key] ?? ''));
  Widget field(OnboardingController model, String key, String label,
      {int min = 1,
      int max = 120,
      String? pattern,
      bool optional = false,
      bool secret = false,
      bool numeric = false,
      bool decimal = false}) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 0),
        child: SbFieldLabel(
            label: label,
            controller: controller(key, model),
            maxLength: max,
            child: TextFormField(
              controller: controller(key, model),
              enabled: !model.busy &&
                  !model.revisionPending &&
                  !picking &&
                  secure &&
                  !locating,
              decoration: InputDecoration(
                  prefixIcon: Icon(remainingFieldIcon(key)),
                  counterText: SbFieldLabel.counterText(controller(key, model)),
                  border: const OutlineInputBorder()),
              obscureText: secret,
              enableSuggestions: !secret,
              autocorrect: false,
              keyboardType: decimal
                  ? const TextInputType.numberWithOptions(
                      decimal: true, signed: true)
                  : numeric
                      ? TextInputType.number
                      : TextInputType.text,
              maxLength: max,
              onChanged: (value) => model.edit(key, value),
              validator: (value) {
                final text = (value ?? '').trim();
                if (optional && text.isEmpty) return null;
                if (text.length < min ||
                    text.length > max ||
                    (pattern != null && !RegExp(pattern).hasMatch(text))) {
                  return context.l10n.onboardingInvalid;
                }
                if (decimal) {
                  final number = num.tryParse(text);
                  final limit = key == 'latitude' ? 90 : 180;
                  if (number == null ||
                      !number.isFinite ||
                      number < -limit ||
                      number > limit) {
                    return context.l10n.onboardingInvalid;
                  }
                }
                if (key == 'accountNumberConfirmation' &&
                    text != model.values['accountNumber']?.trim()) {
                  return context.l10n.onboardingAccountMismatch;
                }
                return null;
              },
            )));
  }

  Future<void> _preview(
      OnboardingController model, String field, String label) async {
    try {
      final bytes = await model.content(model.values[field]!);
      final pdf =
          bytes.length >= 5 && String.fromCharCodes(bytes.take(5)) == '%PDF-';
      final display =
          pdf ? await const OnboardingDevice().previewPdf(bytes) : bytes;
      if (mounted && display != null) {
        await showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
                    title: Text(label),
                    content: SingleChildScrollView(
                        child: Image.memory(display, semanticLabel: label)),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(context.l10n.onboardingClose))
                    ]));
      }
    } catch (_) {
      if (mounted) setState(() => localError = 'preview');
    }
  }

  Future<void> _pick(
      OnboardingController model, String field, String label) async {
    setState(() {
      picking = true;
      localError = null;
    });
    try {
      var selected = pending[field];
      if (selected == null) {
        final file = await const OnboardingDevice().pick();
        if (!mounted || file == null) return;
        var bytes = file['bytes'] as Uint8List;
        final pdf = file['pdf'] as bool;
        if (field.startsWith('aadhaar')) {
          final masked = await showDialog<Uint8List>(
              context: context,
              barrierDismissible: false,
              builder: (_) =>
                  MaskDocument(bytes: bytes, pdf: pdf, label: label));
          if (!mounted || masked == null) return;
          bytes = masked;
        }
        selected = (bytes, pdf, const Uuid().v4());
        pending[field] = selected;
      }
      await model.upload(field, selected.$1,
          pdf: selected.$2, key: selected.$3);
      if (model.failure == null ||
          (model.failure is! NetworkFailure &&
              model.failure is! TimeoutFailure &&
              model.failure is! ServerFailure)) {
        pending.remove(field);
      }
    } catch (_) {
      if (mounted) setState(() => localError = 'file');
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  Widget attachment(OnboardingController model, String key, String label) =>
      Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
              color: const Color(0xFFFFF9F3),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: const Color(0xFFFFBA8A))),
          child: Row(children: [
            const Icon(Icons.upload_file_outlined,
                color: remainingOrange, size: 25),
            const SizedBox(width: 9),
            Expanded(
                child:
                    Text(label, style: Theme.of(context).textTheme.titleSmall)),
            RemainingIconAction(
                label: Text(pending.containsKey(key)
                            ? context.l10n.onboardingRetryUpload(label)
                            : context.l10n.onboardingUpload(label))
                        .data ??
                    label,
                icon: Icons.add,
                onPressed:
                    model.busy || model.revisionPending || picking || !secure
                        ? null
                        : () => _pick(model, key, label)),
            if (model.values[key]?.isNotEmpty == true)
              RemainingIconAction(
                  label: context.l10n.onboardingView(label),
                  icon: Icons.visibility_outlined,
                  onPressed: model.busy || picking
                      ? null
                      : () => _preview(model, key, label)),
          ]));
  Future<void> _save(OnboardingController model, int step) async {
    if (widget.reverification && step == 3) {
      if (!model.revisionPending && !form.currentState!.validate()) return;
      final accepted = await showDialog<bool>(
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
                        child: Text(context.l10n.settingsConfirm))
                  ]));
      if (accepted != true) return;
      await model.submit();
      if (mounted && model.failure == null) Navigator.pop(context);
      return;
    }
    if (step == 1) {
      if (category == null) return;
      await model.saveCategory(category!);
    } else {
      if (!form.currentState!.validate()) return;
      if (step == 3 &&
          ['aadhaarFrontMediaId', 'aadhaarBackMediaId', 'panMediaId']
              .any((key) => model.values[key]?.isNotEmpty != true)) {
        setState(() => localError = 'documents');
        return;
      }
      if (step == 2) {
        await model.saveBusiness();
      } else {
        await model.submit();
      }
    }
    if (mounted && model.failure == null) {
      setState(() {
        editing = step == 2 && model.complete && model.canSubmit ? 3 : null;
        localError = null;
      });
      if (step == 3) const OnboardingRoute(OnboardingStep.status).go(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.reverification && !widget.kycOnly) {
      return const VendorRegistrationPage();
    }
    final model = ref.watch(
        widget.reverification ? reverificationProvider : onboardingProvider);
    final l = context.l10n;
    final step = editing ?? model.step;
    final disabled = model.busy || picking || !secure || locating;
    final primaryAction = FilledButton(
        onPressed: disabled ||
                (step == 1 &&
                    category == null &&
                    model.values['categoryId'] == null)
            ? null
            : () {
                category ??= model.values['categoryId'];
                _save(model, step);
              },
        child: Text(step == 3 ? l.onboardingSubmit : l.onboardingContinue));
    return RemainingReferencePage(
        title: l.remainingVendorKycTitle,
        subtitle: l.remainingVendorKycSubtitle,
        bottomNavigationBar: step < 4 && secure && model.ready
            ? RemainingFooter(child: primaryAction)
            : null,
        icon: Icons.verified_user_outlined,
        role: RemainingRole.vendor,
        appBar: SbAppBar(title: Text(l.routeOnboarding), actions: [
          IconButton(
              tooltip: l.routeSettings,
              onPressed: model.busy || picking
                  ? null
                  : () => const CommonRoute(CommonPage.settings).go(context),
              icon: const Icon(Icons.manage_accounts_outlined)),
        ]),
        body: SafeArea(
            child: !secure
                ? Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(l.onboardingSecureError),
                    FilledButton(onPressed: _secure, child: Text(l.authRetry)),
                  ]))
                : !model.ready
                    ? Center(
                        child: model.failure == null
                            ? const CircularProgressIndicator()
                            : Column(mainAxisSize: MainAxisSize.min, children: [
                                Text(model.failure!.toMessage(l)),
                                FilledButton(
                                    onPressed: model.load,
                                    child: Text(l.authRetry))
                              ]))
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(14),
                        child: Form(
                            key: form,
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: 8,
                                children: [
                                  Semantics(
                                      label: l.onboardingStep(step),
                                      child: const SizedBox.shrink()),
                                  const SizedBox(height: 16),
                                  if (model.failure != null)
                                    Semantics(
                                        liveRegion: true,
                                        child:
                                            Text(model.failure!.toMessage(l))),
                                  if (localError != null)
                                    Semantics(
                                        liveRegion: true,
                                        child: Text(switch (localError) {
                                          'secure' => l.onboardingSecureError,
                                          'documents' =>
                                            l.onboardingDocumentsRequired,
                                          'preview' => l.onboardingPreviewError,
                                          _ => l.onboardingFileError,
                                        })),
                                  if (localError == 'secure')
                                    FilledButton(
                                        onPressed: _secure,
                                        child: Text(l.authRetry)),
                                  if (model.busy || picking)
                                    const LinearProgressIndicator(),
                                  if (step == 1) ...[
                                    Text(l.onboardingCategory),
                                    if (model.categories.isEmpty)
                                      Text(l.onboardingNoCategories),
                                    RadioGroup<String>(
                                        groupValue: category ??
                                            model.values['categoryId'],
                                        onChanged: (value) {
                                          if (!disabled && value != null) {
                                            setState(() {
                                              category = value;
                                              model.edit('categoryId', value);
                                            });
                                          }
                                        },
                                        child: Column(children: [
                                          for (final item in model.categories)
                                            Card(
                                                child: RadioListTile<String>(
                                                    enabled: !disabled,
                                                    title: Text(item.name),
                                                    secondary: const Icon(
                                                        Icons.store_outlined),
                                                    value: item.id)),
                                        ])),
                                  ],
                                  if (step == 2) ...[
                                    LocationAssist(
                                        compact: true,
                                        pincode: controller('pincode', model),
                                        city: controller('city', model),
                                        state: controller('state', model),
                                        query: () => [
                                              'addressLine',
                                              'city',
                                              'state',
                                              'pincode'
                                            ]
                                                .map((key) =>
                                                    controller(key, model).text)
                                                .join(', '),
                                        latitude: controller('latitude', model),
                                        longitude:
                                            controller('longitude', model),
                                        enabled: !model.busy &&
                                            !model.revisionPending &&
                                            !picking &&
                                            secure,
                                        onBusy: (value) =>
                                            setState(() => locating = value),
                                        onChanged: () {
                                          for (final key in [
                                            'city',
                                            'state',
                                            'latitude',
                                            'longitude'
                                          ]) {
                                            model.edit(key,
                                                controller(key, model).text);
                                          }
                                        }),
                                    field(model, 'businessName',
                                        l.onboardingBusinessName,
                                        min: 2, max: 80),
                                    field(model, 'gstin', l.onboardingGstin,
                                        max: 15,
                                        optional: true,
                                        pattern:
                                            r'^\d{2}[A-Z]{5}\d{4}[A-Z][1-9A-Z]Z[0-9A-Z]$'),
                                    field(model, 'addressLine',
                                        l.onboardingAddress,
                                        min: 5, max: 200),
                                    field(model, 'city', l.onboardingCity),
                                    field(model, 'state', l.onboardingState),
                                    field(model, 'pincode', l.onboardingPincode,
                                        max: 6,
                                        numeric: true,
                                        pattern: r'^[1-9]\d{5}$'),
                                    field(
                                        model, 'latitude', l.onboardingLatitude,
                                        decimal: true),
                                    field(model, 'longitude',
                                        l.onboardingLongitude,
                                        decimal: true),
                                    attachment(model, 'shopPhotoMediaId',
                                        l.onboardingShopPhoto),
                                  ],
                                  if (step == 3) ...[
                                    Text(l.regKycBenefits),
                                    if (widget.reverification) ...[
                                      Text(l.settingsReverifyWarning),
                                      if (model.revisionPending)
                                        Text(l.settingsFrozen),
                                      if (model.revisionConflict)
                                        FilledButton(
                                            onPressed: disabled
                                                ? null
                                                : model.reviewRevision,
                                            child:
                                                Text(l.settingsReviewConflict)),
                                    ],
                                    RemainingNotice(l.onboardingSecurityNote,
                                        blue: true),
                                    RemainingNotice(l.onboardingMaskGuide),
                                    RemainingSection(
                                        title: l.remainingDocuments,
                                        icon: Icons.badge_outlined,
                                        children: [
                                          attachment(
                                              model,
                                              'aadhaarFrontMediaId',
                                              l.onboardingAadhaarFront),
                                          attachment(
                                              model,
                                              'aadhaarBackMediaId',
                                              l.onboardingAadhaarBack),
                                          attachment(model, 'panMediaId',
                                              l.onboardingPanPhoto),
                                          field(model, 'pan', l.onboardingPan,
                                              max: 10,
                                              pattern: r'^[A-Z]{5}\d{4}[A-Z]$'),
                                        ]),
                                    RemainingSection(
                                        title: l.remainingBankDetails,
                                        icon: Icons.account_balance_outlined,
                                        children: [
                                          field(model, 'holderName',
                                              l.onboardingHolder,
                                              min: 2),
                                          field(model, 'bankName',
                                              l.onboardingBank,
                                              min: 2),
                                          field(model, 'accountNumber',
                                              l.onboardingAccount,
                                              max: 18,
                                              numeric: true,
                                              secret: true,
                                              pattern: r'^\d{9,18}$'),
                                          field(
                                              model,
                                              'accountNumberConfirmation',
                                              l.onboardingConfirmAccount,
                                              max: 18,
                                              numeric: true,
                                              secret: true,
                                              pattern: r'^\d{9,18}$'),
                                          field(model, 'ifsc', l.onboardingIfsc,
                                              max: 11,
                                              pattern:
                                                  r'^[A-Z]{4}0[A-Z0-9]{6}$'),
                                          field(model, 'upiId', l.onboardingUpi,
                                              max: 321,
                                              optional: true,
                                              pattern:
                                                  r'^[\w.\-]{2,256}@[a-zA-Z]{2,64}$'),
                                        ]),
                                  ],
                                  if (step < 4) ...[
                                    if (step == 3 && !widget.reverification)
                                      TextButton(
                                          onPressed: disabled
                                              ? null
                                              : () =>
                                                  setState(() => editing = 2),
                                          child:
                                              Text(l.onboardingEditBusiness)),
                                    const SizedBox(height: 16),
                                  ],
                                  if (step >= 4) ...[
                                    VerificationStatus(model: model),
                                    if (model.submission?.status == 'REJECTED')
                                      FilledButton(
                                          onPressed: disabled
                                              ? null
                                              : () =>
                                                  setState(() => editing = 3),
                                          child: Text(l.onboardingResubmit)),
                                    OutlinedButton(
                                        onPressed: disabled ? null : model.load,
                                        child: Text(l.onboardingRefresh)),
                                    FilledButton(
                                        onPressed: disabled
                                            ? null
                                            : () => const VendorHomeRoute()
                                                .go(context),
                                        child: Text(l.routeHomeAction)),
                                  ],
                                ])))));
  }
}

class VerificationStatus extends StatelessWidget {
  const VerificationStatus({required this.model, super.key});
  final OnboardingController model;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final status = model.submission?.status ?? model.profile?.kycStatus;
    return Semantics(
        liveRegion: true,
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(
                  switch (status) {
                    'VERIFIED' => l.onboardingVerified,
                    'REJECTED' => l.onboardingRejected,
                    'MANUAL_REVIEW' || 'PENDING' => l.onboardingReview,
                    _ => l.onboardingNotVerified
                  },
                  style: Theme.of(context).textTheme.titleMedium),
              if (status != 'VERIFIED') Text(l.onboardingHidden),
              if (model.submission != null) ...[
                Text(l.onboardingManualMethod),
                Text(l.onboardingProviderNotRun),
                Text(l.onboardingMaskedAccount(model.submission!.accountLast4)),
                if (model.submission!.reason != null)
                  Text(model.submission!.reason!),
              ],
            ]));
  }
}
