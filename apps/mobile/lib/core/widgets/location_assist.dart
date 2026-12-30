// T-193 UX follow-up: shared explicit location selection, no automatic saves.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ui_kit/ui_kit.dart';
import '../l10n/l10n.dart';
import '../storage/device_location.dart';
import 'pincode_autofill.dart';

class LocationAssist extends StatefulWidget {
  const LocationAssist(
      {required this.query,
      required this.latitude,
      required this.longitude,
      this.pincode,
      this.city,
      this.state,
      this.enabled = true,
      this.compact = false,
      this.onChanged,
      this.onBusy,
      super.key});
  final String Function() query;
  final TextEditingController latitude, longitude;
  final TextEditingController? pincode, city, state;
  final bool enabled;
  final bool compact;
  final VoidCallback? onChanged;
  final ValueChanged<bool>? onBusy;
  @override
  State<LocationAssist> createState() => _LocationAssistState();
}

class _LocationAssistState extends State<LocationAssist>
    with AutomaticKeepAliveClientMixin<LocationAssist> {
  @override
  bool get wantKeepAlive => true;
  bool busy = false;
  bool postalBusy = false;
  String? error;
  List<LocationMatch> matches = [];
  final device = const DeviceLocation();

  @override
  void dispose() {
    if (busy) device.cancel().catchError((Object _) {});
    super.dispose();
  }

  void select(double lat, double lng) {
    widget.latitude.text = '$lat';
    widget.longitude.text = '$lng';
    widget.onChanged?.call();
    setState(() {
      matches = [];
      error = null;
    });
  }

  Future<void> run({bool gps = false}) async {
    if (busy || !widget.enabled) return;
    final l = context.l10n, query = widget.query().trim();
    if (!gps && query.replaceAll(RegExp(r'[,\s]'), '').length < 5) {
      setState(() => error = l.locationQueryRequired);
      return;
    }
    setState(() {
      busy = true;
      error = null;
      matches = [];
    });
    widget.onBusy?.call(true);
    try {
      if (gps) {
        final point = await device.current();
        if (mounted) select(point.$1, point.$2);
      } else {
        final rows =
            await device.search(query).timeout(const Duration(seconds: 15));
        if (mounted) {
          setState(() {
            matches = rows;
            if (rows.isEmpty) error = l.locationNoResults;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => error = gps
            ? e is PlatformException && e.code == 'LOCATION_DENIED'
                ? l.locationDenied
                : l.locationUnavailable
            : l.locationSearchUnavailable);
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
        widget.onBusy?.call(false);
      }
    }
  }

  Future<void> map() async {
    final l = context.l10n;
    final lat = double.tryParse(widget.latitude.text.trim());
    final lng = double.tryParse(widget.longitude.text.trim());
    if (lat == null ||
        lng == null ||
        !lat.isFinite ||
        !lng.isFinite ||
        lat.abs() > 90 ||
        lng.abs() > 180) {
      return;
    }
    try {
      final opened = await device.openMap(lat, lng);
      if (mounted && !opened) setState(() => error = l.locationMapUnavailable);
    } catch (_) {
      if (mounted) setState(() => error = l.locationMapUnavailable);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l = context.l10n;
    return Semantics(
        container: true,
        explicitChildNodes: true,
        child: Material(
            type: MaterialType.transparency,
            child: _AssistPanel(compact: widget.compact, children: [
              if (widget.pincode != null && widget.city != null)
                PincodeAutofill(
                    compact: widget.compact,
                    pincode: widget.pincode!,
                    city: widget.city!,
                    state: widget.state,
                    latitude: widget.latitude,
                    longitude: widget.longitude,
                    enabled: widget.enabled && !busy,
                    onChanged: widget.onChanged,
                    onBusy: (value) {
                      setState(() => postalBusy = value);
                      widget.onBusy?.call(value);
                    }),
              if (!widget.compact) Text(l.locationHelp),
              if (!widget.compact)
                Text(l.locationPermission,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600)),
              if (error != null)
                Semantics(liveRegion: true, child: Text(error!)),
              Wrap(spacing: 8, children: [
                _LocationAction(
                    label: l.locationSearch,
                    icon: Icons.search,
                    onPressed: widget.enabled && !busy && !postalBusy
                        ? () => run()
                        : null),
                _LocationAction(
                    label: l.areaGps,
                    icon: Icons.my_location,
                    onPressed: widget.enabled && !busy && !postalBusy
                        ? () => run(gps: true)
                        : null),
              ]),
              if (busy) const LinearProgressIndicator(),
              for (final row in matches)
                _LocationAction(
                    onPressed: widget.enabled && !busy
                        ? () => select(row.latitude, row.longitude)
                        : null,
                    icon: Icons.location_on_outlined,
                    label: row.label),
              ListenableBuilder(
                  listenable:
                      Listenable.merge([widget.latitude, widget.longitude]),
                  builder: (context, _) {
                    final lat = double.tryParse(widget.latitude.text.trim());
                    final lng = double.tryParse(widget.longitude.text.trim());
                    if (lat == null ||
                        lng == null ||
                        !lat.isFinite ||
                        !lng.isFinite ||
                        lat.abs() > 90 ||
                        lng.abs() > 180) {
                      return const SizedBox.shrink();
                    }
                    return SbButton(
                        label: l.locationMap,
                        variant: SbButtonVariant.tertiary,
                        onPressed: widget.enabled && !busy ? map : null);
                  }),
              if (widget.compact)
                Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                        onPressed: () => showDialog<void>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                                    scrollable: true,
                                    title: Text(l.remainingLocationAssistance),
                                    content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        spacing: 12,
                                        children: [
                                          Text(l.locationHelp),
                                          Text(l.locationPermission)
                                        ]),
                                    actions: [
                                      TextButton(
                                          onPressed: () =>
                                              Navigator.of(dialogContext).pop(),
                                          child: Text(l.onboardingClose))
                                    ])),
                        child: Text(l.uiDetails,
                            style: const TextStyle(
                                decoration: TextDecoration.underline)))),
            ])));
  }
}

/// Own the full 48dp accessibility target as well as the native keyboard action.
class _LocationAction extends StatelessWidget {
  const _LocationAction(
      {required this.label, required this.icon, required this.onPressed});
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => TextButton.icon(
      style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 3),
          textStyle: const TextStyle(
              fontFamily: 'Manrope',
              package: 'ui_kit',
              fontSize: 11,
              fontWeight: FontWeight.w800,
              decoration: TextDecoration.underline)),
      onPressed: onPressed,
      icon: ExcludeSemantics(child: Icon(icon)),
      label: Text(label));
}

class _AssistPanel extends StatelessWidget {
  const _AssistPanel({required this.children, required this.compact});
  final List<Widget> children;
  final bool compact;
  @override
  Widget build(BuildContext context) => compact
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: children)
      : SbPanel(padding: 12, gap: 4, children: children);
}
