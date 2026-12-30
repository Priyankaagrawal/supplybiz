import 'dart:async';

import 'package:flutter/material.dart';
import '../../core/widgets/remaining_reference.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../core/l10n/l10n.dart';
import '../../core/router/route_widgets.dart';
import '../../core/router/routes.dart';
import 'session_controller.dart';
import '../../core/auth/sms_retriever.dart';

final authEnabledProvider = Provider<bool>((ref) => false);

/// S-COM-03/04/05 and authenticated session actions. OTP shares the Login introduction and six-digit verification.
class AuthPage extends ConsumerStatefulWidget {
  const AuthPage(this.title, {super.key});
  final RouteTitle title;
  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final _mobile = TextEditingController();
  final _otp = TextEditingController();
  bool _consent = false;
  bool _preparing = false;
  Timer? _timer;
  final _sms = SmsRetriever();
  @override
  void initState() {
    super.initState();
    if (!ref.read(authEnabledProvider)) return;
    _mobile.text = ref.read(sessionProvider).mobile;
    if (widget.title == RouteTitle.login) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ref.read(sessionProvider).ready) {
          unawaited(ref.read(sessionProvider.notifier).loadConsent());
        }
      });
    }
    if (widget.title == RouteTitle.otp &&
        ref.read(sessionProvider).channel == 'SMS') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_sms.start((code) {
            if (mounted && ref.read(sessionProvider).challenge) {
              _otp.text = code;
              unawaited(ref.read(sessionProvider.notifier).verify(code));
            }
          }));
        }
      });
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sms.stop();
    _mobile.dispose();
    _otp.dispose();
    super.dispose();
  }

  Future<void> _send(String channel) async {
    if (_preparing || ref.read(sessionProvider).busy) return;
    setState(() => _preparing = true);
    String? hash;
    if (channel == 'SMS') {
      hash = await _sms.start((code) {
        if (mounted && ref.read(sessionProvider).challenge) {
          _otp.text = code;
          unawaited(ref.read(sessionProvider.notifier).verify(code));
        }
      });
    }
    if (!mounted) return;
    await ref.read(sessionProvider.notifier).send(_mobile.text, channel,
        consentAccepted: _consent || ref.read(sessionProvider).challenge,
        appHash: hash);
    if (mounted) setState(() => _preparing = false);
    if (mounted &&
        ref.read(sessionProvider).challenge &&
        ref.read(sessionProvider).failure == null) {
      _otp.clear();
      const OtpRoute().go(context);
    }
  }

  Future<void> _selectRole(String role) async {
    await ref.read(sessionProvider.notifier).selectRole(role);
    if (!mounted || widget.title != RouteTitle.settings) return;
    final state = ref.read(sessionProvider);
    if (state.failure != null || state.user?.activeRole?.value != role) return;
    if (role == 'VENDOR') {
      const VendorHomeRoute().go(context);
    } else {
      const CustomerHomeRoute().go(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(authEnabledProvider)) {
      return RoutePlaceholder(title: widget.title);
    }
    final state = ref.watch(sessionProvider);
    final controller = ref.read(sessionProvider.notifier);
    ref.listen(sessionProvider, (previous, next) {
      if (widget.title == RouteTitle.login &&
          next.ready &&
          previous?.ready != true &&
          !next.busy) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) unawaited(controller.loadConsent());
        });
      }
    });
    final l10n = context.l10n;
    final otp = widget.title == RouteTitle.otp;
    final role = widget.title == RouteTitle.role ||
        widget.title == RouteTitle.switchRole;
    final config = controller.config;
    final remaining =
        state.retryAt?.difference(DateTime.now()).inMilliseconds ?? 0;
    final wait = remaining <= 0 ? 0 : (remaining + 999) ~/ 1000;
    final failure = state.failure;
    final error = switch (failure?.code) {
      'OTP_INVALID' => l10n.authWrongOtp,
      'OTP_EXPIRED' => l10n.authExpiredOtp,
      'OTP_ATTEMPTS_EXCEEDED' => l10n.authExhaustedOtp,
      'OTP_PROVIDER_UNAVAILABLE' => l10n.authDeliveryUnavailable,
      'CONSENT_OUTDATED' || 'CONSENT_REQUIRED' => l10n.authConsentUpdated,
      'CONSENT_UNAVAILABLE' ||
      'LEGAL_NOT_PUBLISHED' =>
        l10n.authLegalUnavailable,
      _ => failure?.toMessage(l10n),
    };
    if (widget.title == RouteTitle.loading && !state.ready) {
      return SbScaffold(
          body: SafeArea(
              child: Center(
                  child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const ExcludeSemantics(
                            child: Icon(Icons.local_drink_rounded,
                                size: 96, color: SbColors.primary)),
                        const SizedBox(height: 18),
                        Text(l10n.appName,
                            style: Theme.of(context).textTheme.headlineLarge),
                        const SizedBox(height: 24),
                        if (state.busy || failure == null) ...[
                          const SizedBox(
                              width: 120, child: LinearProgressIndicator()),
                          const SizedBox(height: 12),
                          Text(l10n.routeLoading),
                        ] else ...[
                          Text(error ?? l10n.startupError,
                              textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          SbButton(
                              label: l10n.authRetry,
                              onPressed: controller.restore),
                          const SizedBox(height: 12),
                          SbButton(
                              label: l10n.authLogout,
                              onPressed: controller.clear,
                              variant: SbButtonVariant.secondary),
                        ],
                      ])))));
    }
    Widget roleControls(
            List<Widget> children) =>
        widget.title == RouteTitle.settings ||
                widget.title == RouteTitle.switchRole
            ? RemainingRolePanel(
                name: state.user?.name,
                mobile: state.user?.mobile,
                activeRole: state.user?.activeRole?.value,
                children: children.where((w) => w is! SizedBox).toList())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: children);
    Widget frame({required SbAppBar appBar, required Widget body}) =>
        widget.title == RouteTitle.settings ||
                widget.title == RouteTitle.switchRole
            ? RemainingReferencePage(
                role: RemainingRole.account,
                title: l10n.remainingSharedCommonSettingsTitle,
                subtitle: l10n.remainingSharedCommonSettingsSubtitle,
                icon: Icons.manage_accounts_outlined,
                appBar: appBar,
                body: body)
            : SbScaffold(appBar: appBar, body: body);
    return frame(
      appBar: SbAppBar(
          title: Text(routeLabel(context, widget.title)),
          leading: otp && state.challenge
              ? SbIconButton(
                  icon: Icons.arrow_back_ios_new_rounded,
                  semanticLabel: l10n.authChangeNumber,
                  onPressed: state.busy
                      ? null
                      : () {
                          controller.changeNumber();
                          const LoginRoute().go(context);
                        })
              : null),
      body: SafeArea(
          child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
              child: AutofillGroup(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      if (error != null)
                        Semantics(
                            liveRegion: true,
                            child: Text(error,
                                style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.error))),
                      if (failure?.code == 'RATE_LIMITED' && wait > 0)
                        Text(l10n.authResendWait(wait)),
                      if (!state.ready) ...[
                        if (state.busy || failure == null)
                          const LinearProgressIndicator(),
                        if (!state.busy && failure != null) ...[
                          SbButton(
                              label: l10n.authRetry,
                              onPressed: controller.restore),
                          SbButton(
                              label: l10n.authLogout,
                              onPressed: controller.clear,
                              variant: SbButtonVariant.secondary),
                        ],
                      ] else if (state.user != null || role) ...[
                        roleControls([
                          if (state.user != null)
                            SbButton(
                                label: l10n.settingsDelete,
                                onPressed: state.busy
                                    ? null
                                    : () => const AccountDeletionRoute()
                                        .push<void>(context),
                                variant: SbButtonVariant.tertiary),
                          if (widget.title == RouteTitle.switchRole)
                            SbButton(
                                label: l10n.routeHomeAction,
                                variant: SbButtonVariant.tertiary,
                                onPressed: state.busy
                                    ? null
                                    : AppRoutingScope.of(context)
                                        .controller
                                        .cancelPending),
                          SbButton(
                              label: l10n.authCustomer,
                              loading: state.busy,
                              onPressed: () => _selectRole('CUSTOMER')),
                          const SizedBox(height: 12),
                          SbButton(
                              label: l10n.authVendor,
                              loading: state.busy,
                              onPressed: () => _selectRole('VENDOR')),
                          const SizedBox(height: 24),
                          SbButton(
                              label: l10n.authLogout,
                              loading: state.busy,
                              onPressed: controller.logout,
                              variant: SbButtonVariant.secondary),
                          const SizedBox(height: 12),
                          SbButton(
                              label: l10n.authLogoutAll,
                              loading: state.busy,
                              onPressed: () => controller.logout(all: true),
                              variant: SbButtonVariant.secondary),
                        ]),
                      ] else if (otp && state.challenge) ...[
                        _LoginIntroduction(
                            icon: Icons.lock_outline_rounded,
                            title: l10n.authVerifyTitle,
                            subtitle: l10n.authVerifySubtitle),
                        SbPanel(children: [
                          Text(
                              '${state.channel == 'SMS' ? l10n.authSms : l10n.authWhatsapp} · +91 ${state.mobile}')
                        ]),
                        SbOtpField(
                            controller: _otp,
                            enabled: !state.busy,
                            onChanged: (code) {
                              setState(() {});
                              if (code.length == 6) {
                                unawaited(controller.verify(code));
                              }
                            }),
                        SbButton(
                            label: l10n.authVerify,
                            loading: state.busy,
                            onPressed: !state.busy && _otp.text.length == 6
                                ? () => controller.verify(_otp.text)
                                : null),
                        SbActionGroup(children: [
                          SbButton(
                              label: wait > 0
                                  ? l10n.authResendWait(wait)
                                  : l10n.authResend,
                              onPressed: wait > 0 || state.busy
                                  ? null
                                  : () => _send(state.channel),
                              variant: SbButtonVariant.tertiary),
                          SbButton(
                              label: l10n.authChangeNumber,
                              onPressed: state.busy
                                  ? null
                                  : () {
                                      controller.changeNumber();
                                      const LoginRoute().go(context);
                                    },
                              variant: SbButtonVariant.tertiary),
                        ]),
                      ] else ...[
                        _LoginIntroduction(
                            title: l10n.authWelcomeTitle,
                            subtitle: l10n.authWelcomeSubtitle),
                        SbFieldLabel(
                            label: l10n.authMobile,
                            child: TextField(
                                controller: _mobile,
                                enabled: !state.busy,
                                keyboardType: TextInputType.phone,
                                autofillHints: const [
                                  AutofillHints.telephoneNumberNational
                                ],
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'[0-9\s]')),
                                  LengthLimitingTextInputFormatter(20)
                                ],
                                decoration: InputDecoration(
                                    hintText: l10n.authMobile,
                                    prefixIcon: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12),
                                        child: Center(
                                            widthFactor: 1,
                                            child: Text('+91',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium))),
                                    errorText: _mobile.text.isNotEmpty &&
                                            !RegExp(r'^[6-9]\d{9}$').hasMatch(
                                                _mobile.text.replaceAll(
                                                    RegExp(r'\s'), ''))
                                        ? l10n.authInvalidMobile
                                        : null),
                                onChanged: (_) => setState(() {}))),
                        if (!config.consentAvailable)
                          Text(l10n.authLegalUnavailable),
                        if ((!config.consentAvailable ||
                                !controller.hasPublishedConsent) &&
                            !state.busy)
                          SbButton(
                              label: l10n.authRetry,
                              onPressed: controller.loadConsent),
                        Material(
                            key: const ValueKey('login-consent'),
                            type: MaterialType.transparency,
                            child: CheckboxListTile(
                                tileColor: Colors.transparent,
                                value: _consent,
                                onChanged: config.consentAvailable &&
                                        controller.hasPublishedConsent &&
                                        !state.busy
                                    ? (value) => setState(
                                        () => _consent = value ?? false)
                                    : null,
                                title: Text(l10n.authConsent),
                                contentPadding: EdgeInsets.zero,
                                controlAffinity:
                                    ListTileControlAffinity.leading)),
                        SbButton(
                            label: l10n.authSend,
                            icon: Icons.sms_outlined,
                            loading: state.busy || _preparing,
                            onPressed: _valid(config) && wait <= 0
                                ? () => _send('SMS')
                                : null),
                        SbButton(
                            label: l10n.authWhatsapp,
                            icon: Icons.chat_bubble_outline_rounded,
                            loading: state.busy || _preparing,
                            onPressed: _valid(config) && wait <= 0
                                ? () => _send('WHATSAPP')
                                : null,
                            variant: SbButtonVariant.tertiary),
                        Material(
                            color: SbColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            clipBehavior: Clip.antiAlias,
                            child: ExpansionTile(
                                tilePadding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                backgroundColor: SbColors.surface,
                                collapsedBackgroundColor: SbColors.surface,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                                collapsedShape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                                childrenPadding: const EdgeInsets.all(8),
                                title: Text(l10n.authLegalDetails,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium),
                                children: [
                                  SbButton(
                                      label: l10n.authTerms,
                                      onPressed: () => context.push<void>(
                                          '/common/legal?type=TERMS'),
                                      variant: SbButtonVariant.tertiary),
                                  SbButton(
                                      label: l10n.authPrivacy,
                                      onPressed: () => context.push<void>(
                                          '/common/legal?type=PRIVACY'),
                                      variant: SbButtonVariant.tertiary),
                                  SbButton(
                                      label: l10n.helpPublishedLegal,
                                      onPressed: () =>
                                          const CommonRoute(CommonPage.legal)
                                              .push<void>(context),
                                      variant: SbButtonVariant.tertiary),
                                ])),
                        Text(l10n.authTrust,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                      Text(
                          switch (
                              AppRoutingScope.of(context).environment.name) {
                            'dev' => l10n.developmentEnvironment,
                            'staging' => l10n.stagingEnvironment,
                            _ => l10n.productionEnvironment,
                          },
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(color: SbColors.onSurfaceVariant)),
                    ]),
              ))),
    );
  }

  bool _valid(AuthConfig config) =>
      _consent &&
      config.consentAvailable &&
      RegExp(r'^[6-9]\d{9}$')
          .hasMatch(_mobile.text.replaceAll(RegExp(r'\s'), ''));
}

/// Login-specific introduction: the decorative graphic must not displace the
/// phone field and consent, or consume space needed by large text.
class _LoginIntroduction extends StatelessWidget {
  const _LoginIntroduction(
      {required this.title,
      required this.subtitle,
      this.icon = Icons.phone_android_rounded});
  final IconData icon;
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => Padding(
      key: const ValueKey('login-introduction'),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        if (MediaQuery.textScalerOf(context).scale(14) <= 21) ...[
          ExcludeSemantics(
              child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                      color: SbColors.primaryContainer,
                      borderRadius: BorderRadius.circular(18)),
                  child: Icon(icon, size: 30, color: SbColors.primaryStrong))),
          const SizedBox(width: 14),
        ],
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Semantics(
              header: true,
              child: Text(title,
                  style: Theme.of(context).textTheme.headlineSmall)),
          const SizedBox(height: 6),
          Text(subtitle,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: SbColors.onSurfaceVariant)),
        ])),
      ]));
}
