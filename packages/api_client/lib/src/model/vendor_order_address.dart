//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'vendor_order_address.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class VendorOrderAddress {
  /// Returns a new [VendorOrderAddress] instance.
  VendorOrderAddress({
    required this.label,
    required this.line1,
    required this.line2,
    this.landmark,
    required this.city,
    required this.state,
    required this.pincode,
    required this.latitude,
    required this.longitude,
  });

  @JsonKey(
    name: r'label',
    required: true,
    includeIfNull: false,
  )
  final String label;

  /// House or flat.
  @JsonKey(
    name: r'line1',
    required: true,
    includeIfNull: false,
  )
  final String line1;

  /// Street or area.
  @JsonKey(
    name: r'line2',
    required: true,
    includeIfNull: false,
  )
  final String line2;

  @JsonKey(
    name: r'landmark',
    required: false,
    includeIfNull: false,
  )
  final String? landmark;

  @JsonKey(
    name: r'city',
    required: true,
    includeIfNull: false,
  )
  final String city;

  @JsonKey(
    name: r'state',
    required: true,
    includeIfNull: false,
  )
  final String state;

  @JsonKey(
    name: r'pincode',
    required: true,
    includeIfNull: false,
  )
  final String pincode;

  // minimum: -90
  // maximum: 90
  @JsonKey(
    name: r'latitude',
    required: true,
    includeIfNull: false,
  )
  final num latitude;

  // minimum: -180
  // maximum: 180
  @JsonKey(
    name: r'longitude',
    required: true,
    includeIfNull: false,
  )
  final num longitude;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VendorOrderAddress &&
          other.label == label &&
          other.line1 == line1 &&
          other.line2 == line2 &&
          other.landmark == landmark &&
          other.city == city &&
          other.state == state &&
          other.pincode == pincode &&
          other.latitude == latitude &&
          other.longitude == longitude;

  @override
  int get hashCode =>
      label.hashCode +
      line1.hashCode +
      line2.hashCode +
      landmark.hashCode +
      city.hashCode +
      state.hashCode +
      pincode.hashCode +
      latitude.hashCode +
      longitude.hashCode;

  factory VendorOrderAddress.fromJson(Map<String, dynamic> json) =>
      _$VendorOrderAddressFromJson(json);

  Map<String, dynamic> toJson() => _$VendorOrderAddressToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
