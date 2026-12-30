import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import '../l10n/l10n.dart';
import '../storage/device_location.dart';

/// Pincode coordinates describe an area. Existing precise values stay intact.
class PincodeAutofill extends StatefulWidget {
  const PincodeAutofill(
      {required this.pincode,
      required this.city,
      required this.latitude,
      required this.longitude,
      this.state,
      this.compact = false,
      required this.enabled,
      this.onChanged,
      this.onBusy,
      super.key});
  final TextEditingController pincode, city, latitude, longitude;
  final TextEditingController? state;
  final bool enabled;
  final bool compact;
  final VoidCallback? onChanged;
  final ValueChanged<bool>? onBusy;
  @override
  State<PincodeAutofill> createState() => _PincodeAutofillState();
}

class _PincodeAutofillState extends State<PincodeAutofill> {
  final device = const DeviceLocation();
  final owned = <TextEditingController, String>{};
  Timer? timer;
  late String pin;
  int revision = 0;
  bool busy = false, unavailable = false, approximate = false;
  List<LocationMatch> matches = [];
  @override
  void initState() {
    super.initState();
    pin = widget.pincode.text.trim();
    widget.pincode.addListener(changed);
  }

  @override
  void didUpdateWidget(PincodeAutofill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pincode != widget.pincode) {
      if (busy) {
        unawaited(device.cancel().catchError((Object _) {}));
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onBusy?.call(false);
        });
        busy = false;
      }
      oldWidget.pincode.removeListener(changed);
      widget.pincode.addListener(changed);
      timer?.cancel();
      revision++;
      pin = widget.pincode.text.trim();
      owned.clear();
      matches = [];
      unavailable = approximate = false;
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    revision++;
    widget.pincode.removeListener(changed);
    if (busy) unawaited(device.cancel().catchError((Object _) {}));
    super.dispose();
  }

  void changed() {
    final value = widget.pincode.text.trim();
    if (pin == value) return;
    pin = value;
    revision++;
    timer?.cancel();
    if (busy) {
      unawaited(device.cancel().catchError((Object _) {}));
      widget.onBusy?.call(false);
    }
    setState(() {
      busy = unavailable = approximate = false;
      matches = [];
    });
    if (RegExp(r'^[1-9]\d{5}$').hasMatch(pin)) {
      timer = Timer(const Duration(milliseconds: 650), lookup);
    }
  }

  bool writable(TextEditingController field,
          Map<TextEditingController, String> before) =>
      field.text == before[field] &&
      (field.text.trim().isEmpty || owned[field] == field.text);

  void apply(LocationMatch row, Map<TextEditingController, String> before,
      {bool replace = false}) {
    var edited = false;
    void fill(TextEditingController field, String? value) {
      if (value == null ||
          value.isEmpty ||
          (!replace && !writable(field, before))) {
        return;
      }
      edited |= field.text != value;
      field.text = value;
      owned[field] = value;
    }

    fill(widget.city, row.city);
    if (widget.state case final state?) {
      fill(state, row.state);
    }
    // Never mix a precise coordinate with one derived from the pincode.
    if (replace ||
        (writable(widget.latitude, before) &&
            writable(widget.longitude, before))) {
      fill(widget.latitude, '${row.latitude}');
      fill(widget.longitude, '${row.longitude}');
    }
    if (edited) widget.onChanged?.call();
    setState(() {
      approximate = edited || approximate;
      if (replace ||
          (widget.city.text == row.city &&
              widget.latitude.text == '${row.latitude}' &&
              widget.longitude.text == '${row.longitude}')) {
        matches = [];
      }
    });
  }

  Future<void> lookup() async {
    if (!mounted ||
        !widget.enabled ||
        busy ||
        !RegExp(r'^[1-9]\d{5}$').hasMatch(pin)) {
      return;
    }
    final generation = revision, requestedPin = pin;
    final before = {
      for (final field in [
        widget.city,
        widget.latitude,
        widget.longitude,
        if (widget.state != null) widget.state!
      ])
        field: field.text
    };
    setState(() {
      busy = true;
      unavailable = false;
      matches = [];
    });
    widget.onBusy?.call(true);
    try {
      final rows = await device
          .pincode(requestedPin)
          .timeout(const Duration(seconds: 15));
      if (!mounted || generation != revision || !widget.enabled) return;
      final unique = <String, LocationMatch>{
        for (final row in rows)
          '${row.city}|${row.state}|${row.latitude}|${row.longitude}': row
      }.values.toList();
      setState(() {
        matches = unique;
        unavailable = unique.isEmpty;
      });
      if (unique.length == 1) apply(unique.single, before);
    } catch (error) {
      if (mounted && generation == revision) {
        if (error is TimeoutException) {
          unawaited(device.cancel().catchError((Object _) {}));
        }
        setState(() => unavailable = true);
      }
    } finally {
      if (mounted && generation == revision) {
        setState(() => busy = false);
        widget.onBusy?.call(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          if (!widget.compact)
            Text(l.pincodeAutofillHelp,
                style: Theme.of(context).textTheme.bodySmall),
          if (busy) const LinearProgressIndicator(),
          if (approximate)
            Semantics(
                liveRegion: true,
                child: Text(l.pincodeApproximate,
                    style: Theme.of(context).textTheme.bodySmall)),
          if (matches.isNotEmpty) ...[
            Text(l.pincodeChooseArea),
            for (final (index, row) in matches.indexed)
              TextButton.icon(
                  key: ValueKey('pincode-choice-$index'),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: widget.enabled && !busy
                      ? () => apply(row, {}, replace: true)
                      : null,
                  icon: const Icon(Icons.location_on_outlined),
                  label: Text(row.label)),
          ],
          if (unavailable) ...[
            Semantics(liveRegion: true, child: Text(l.pincodeUnavailable)),
            SbButton(
                label: l.authRetry,
                variant: SbButtonVariant.tertiary,
                onPressed: widget.enabled && !busy ? lookup : null),
          ],
          if (!unavailable &&
              !approximate &&
              matches.isEmpty &&
              !busy &&
              RegExp(r'^[1-9]\d{5}$').hasMatch(pin))
            SbButton(
                label: l.pincodeLookup,
                variant: SbButtonVariant.tertiary,
                onPressed: widget.enabled ? lookup : null),
        ]);
  }
}
