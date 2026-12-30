// S-C-02 / T-207: pincode-assisted draft with explicit selection and GPS/manual review.
import 'package:flutter/material.dart';
import '../../core/widgets/remaining_reference.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';
import '../../core/l10n/l10n.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/location_assist.dart';
import 'home_controller.dart';

class CustomerLocationPage extends ConsumerWidget {
  const CustomerLocationPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final model = ref.watch(homeProvider);
    return HomeLocationForm(
        key: ValueKey(model.owner), initial: model.location);
  }
}

class HomeLocationForm extends ConsumerStatefulWidget {
  const HomeLocationForm({this.initial, super.key});
  final HomeLocation? initial;
  @override
  ConsumerState<HomeLocationForm> createState() => _HomeLocationFormState();
}

class _HomeLocationFormState extends ConsumerState<HomeLocationForm> {
  final form = GlobalKey<FormState>(),
      fields = <String, TextEditingController>{};
  bool locating = false;
  @override
  void initState() {
    super.initState();
    final v = widget.initial;
    for (final e in {
      'address': v?.address ?? '',
      'city': v?.city ?? '',
      'pincode': v?.pincode ?? '',
      'latitude': v?.latitude.toString() ?? '',
      'longitude': v?.longitude.toString() ?? ''
    }.entries) {
      fields[e.key] = TextEditingController(text: e.value);
    }
  }

  @override
  void dispose() {
    for (final c in fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> choose(HomeLocation location) async {
    final saved = await ref.read(homeProvider).select(location);
    if (!saved || !mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      const CustomerHomeRoute().go(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = ref.watch(homeProvider),
        l = context.l10n,
        enabled = !model.busy && !locating;
    final labels = {
      'address': l.homeArea,
      'city': l.onboardingCity,
      'pincode': l.onboardingPincode,
      'latitude': l.onboardingLatitude,
      'longitude': l.onboardingLongitude
    };
    final primaryAction = SbButton(
        label: l.homeUseLocation,
        onPressed: enabled
            ? () {
                if (form.currentState!.validate()) {
                  choose(HomeLocation(
                      address: fields['address']!.text.trim(),
                      city: fields['city']!.text.trim(),
                      pincode: fields['pincode']!.text.trim(),
                      latitude: double.parse(fields['latitude']!.text.trim()),
                      longitude:
                          double.parse(fields['longitude']!.text.trim())));
                }
              }
            : null);
    return RemainingReferencePage(
        bottomNavigationBar: RemainingFooter(child: primaryAction),
        icon: Icons.place_outlined,
        role: RemainingRole.customer,
        appBar: SbAppBar(title: Text(l.homeChooseLocation)),
        body: SafeArea(
            child: Form(
                key: form,
                child: SbListView(padding: const EdgeInsets.all(14), children: [
                  RemainingNotice(l.homeLocationHelp),
                  if (model.busy) const SbSkeleton(),
                  if (model.failure != null)
                    Semantics(
                        liveRegion: true,
                        child: Text(model.failure!.toMessage(l))),
                  RemainingSection(
                      title: l.remainingLocationAssistance,
                      icon: Icons.my_location,
                      children: [
                        Builder(builder: (context) {
                          final entry = labels.entries
                              .firstWhere((e) => e.key == 'pincode');
                          return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 0),
                              child: SbFieldLabel(
                                  showCounter: false,
                                  label: entry.value,
                                  controller: fields[entry.key],
                                  maxLength: entry.key == 'address'
                                      ? 200
                                      : entry.key == 'city'
                                          ? 100
                                          : entry.key == 'pincode'
                                              ? 6
                                              : 25,
                                  child: TextFormField(
                                      key: ValueKey('home-${entry.key}'),
                                      controller: fields[entry.key],
                                      enabled: enabled,
                                      maxLength: entry.key == 'address'
                                          ? 200
                                          : entry.key == 'city'
                                              ? 100
                                              : entry.key == 'pincode'
                                                  ? 6
                                                  : 25,
                                      decoration: InputDecoration(
                                          prefixIcon: Icon(
                                              remainingFieldIcon(entry.key)),
                                          counterText: SbFieldLabel.counterText(
                                              fields[entry.key]),
                                          border: const OutlineInputBorder()),
                                      autocorrect: false,
                                      keyboardType: {'latitude', 'longitude'}
                                              .contains(entry.key)
                                          ? const TextInputType
                                              .numberWithOptions(
                                              decimal: true, signed: true)
                                          : entry.key == 'pincode'
                                              ? TextInputType.number
                                              : TextInputType.text,
                                      validator: (value) =>
                                          validHomeLocationField(
                                                  entry.key, value ?? '')
                                              ? null
                                              : l.customersInvalid)));
                        }),
                        LocationAssist(
                            compact: true,
                            pincode: fields['pincode']!,
                            city: fields['city']!,
                            query: () => [
                                  fields['address']!.text,
                                  fields['city']!.text,
                                  fields['pincode']!.text
                                ].join(', '),
                            latitude: fields['latitude']!,
                            longitude: fields['longitude']!,
                            enabled: !model.busy,
                            onBusy: (value) =>
                                setState(() => locating = value)),
                      ]),
                  RemainingSection(
                      title: l.remainingAddressDetails,
                      icon: Icons.place_outlined,
                      children: [
                        RemainingFields(fields: {
                          for (final entry in labels.entries)
                            if (entry.key != 'pincode')
                              entry.key: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 0),
                                  child: SbFieldLabel(
                                      showCounter: false,
                                      label: entry.value,
                                      controller: fields[entry.key],
                                      maxLength: entry.key == 'address'
                                          ? 200
                                          : entry.key == 'city'
                                              ? 100
                                              : entry.key == 'pincode'
                                                  ? 6
                                                  : 25,
                                      child: TextFormField(
                                          key: ValueKey('home-${entry.key}'),
                                          controller: fields[entry.key],
                                          enabled: enabled,
                                          maxLength: entry.key == 'address'
                                              ? 200
                                              : entry.key == 'city'
                                                  ? 100
                                                  : entry.key == 'pincode'
                                                      ? 6
                                                      : 25,
                                          decoration: InputDecoration(
                                              prefixIcon: Icon(
                                                  remainingFieldIcon(
                                                      entry.key)),
                                              counterText:
                                                  SbFieldLabel.counterText(
                                                      fields[entry.key]),
                                              border:
                                                  const OutlineInputBorder()),
                                          autocorrect: false,
                                          keyboardType: {
                                            'latitude',
                                            'longitude'
                                          }.contains(entry.key)
                                              ? const TextInputType
                                                  .numberWithOptions(
                                                  decimal: true, signed: true)
                                              : entry.key == 'pincode'
                                                  ? TextInputType.number
                                                  : TextInputType.text,
                                          validator: (value) =>
                                              validHomeLocationField(
                                                      entry.key, value ?? '')
                                                  ? null
                                                  : l.customersInvalid)))
                        }),
                        const SizedBox(height: 12),
                      ]),
                  const SizedBox(height: 20),
                  Semantics(
                      header: true,
                      child: Text(l.homeSavedAddresses,
                          style: Theme.of(context).textTheme.titleLarge)),
                  SbButton(
                      label: l.addressTitle,
                      variant: SbButtonVariant.secondary,
                      onPressed: enabled
                          ? () async {
                              await const CustomerAddressesRoute()
                                  .push<void>(context);
                              if (mounted) {
                                await ref.read(homeProvider).load();
                              }
                            }
                          : null),
                  for (final row in model.addresses)
                    SbButton(
                        label:
                            '${row.label}: ${row.line1}, ${row.line2}, ${row.city}, ${row.pincode}',
                        variant: SbButtonVariant.secondary,
                        onPressed: enabled
                            ? () => choose(HomeLocation.saved(row))
                            : null),
                ]))));
  }
}

bool validHomeLocationField(String field, String raw) {
  final value = raw.trim();
  if (field == 'latitude' || field == 'longitude') {
    final n = double.tryParse(value);
    return n != null &&
        n.isFinite &&
        n.abs() <= (field == 'latitude' ? 90 : 180);
  }
  if (field == 'pincode') return RegExp(r'^[1-9]\d{5}$').hasMatch(value);
  return value.isNotEmpty && value.length <= (field == 'address' ? 200 : 100);
}
