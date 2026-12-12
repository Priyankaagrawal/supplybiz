//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'delivery_slot_cutoff.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DeliverySlotCutoff {
  /// Returns a new [DeliverySlotCutoff] instance.
  DeliverySlotCutoff({
    required this.timeSlot,
    required this.cutoff,
  });

  /// Configured IST HH:mm-HH:mm delivery slot.
  @JsonKey(
    name: r'timeSlot',
    required: true,
    includeIfNull: false,
  )
  final String timeSlot;

  /// IST HH:mm same-day order cutoff; must be before this slot starts.
  @JsonKey(
    name: r'cutoff',
    required: true,
    includeIfNull: false,
  )
  final String cutoff;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeliverySlotCutoff &&
          other.timeSlot == timeSlot &&
          other.cutoff == cutoff;

  @override
  int get hashCode => timeSlot.hashCode + cutoff.hashCode;

  factory DeliverySlotCutoff.fromJson(Map<String, dynamic> json) =>
      _$DeliverySlotCutoffFromJson(json);

  Map<String, dynamic> toJson() => _$DeliverySlotCutoffToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
