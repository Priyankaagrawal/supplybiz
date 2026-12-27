//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'vendor_registration_dto.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class VendorRegistrationDto {
  /// Returns a new [VendorRegistrationDto] instance.
  VendorRegistrationDto({
    required this.categoryId,
    required this.ownerName,
    required this.businessName,
    required this.addressLine,
    required this.city,
    required this.pincode,
    required this.state,
    required this.latitude,
    required this.longitude,
  });

  @JsonKey(
    name: r'categoryId',
    required: true,
    includeIfNull: false,
  )
  final String categoryId;

  @JsonKey(
    name: r'ownerName',
    required: true,
    includeIfNull: false,
  )
  final String ownerName;

  @JsonKey(
    name: r'businessName',
    required: true,
    includeIfNull: false,
  )
  final String businessName;

  @JsonKey(
    name: r'addressLine',
    required: true,
    includeIfNull: false,
  )
  final String addressLine;

  @JsonKey(
    name: r'city',
    required: true,
    includeIfNull: false,
  )
  final String city;

  @JsonKey(
    name: r'pincode',
    required: true,
    includeIfNull: false,
  )
  final String pincode;

  @JsonKey(
    name: r'state',
    required: true,
    includeIfNull: false,
  )
  final String state;

  @JsonKey(
    name: r'latitude',
    required: true,
    includeIfNull: false,
  )
  final num latitude;

  @JsonKey(
    name: r'longitude',
    required: true,
    includeIfNull: false,
  )
  final num longitude;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VendorRegistrationDto &&
          other.categoryId == categoryId &&
          other.ownerName == ownerName &&
          other.businessName == businessName &&
          other.addressLine == addressLine &&
          other.city == city &&
          other.pincode == pincode &&
          other.state == state &&
          other.latitude == latitude &&
          other.longitude == longitude;

  @override
  int get hashCode =>
      categoryId.hashCode +
      ownerName.hashCode +
      businessName.hashCode +
      addressLine.hashCode +
      city.hashCode +
      pincode.hashCode +
      state.hashCode +
      latitude.hashCode +
      longitude.hashCode;

  factory VendorRegistrationDto.fromJson(Map<String, dynamic> json) =>
      _$VendorRegistrationDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VendorRegistrationDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
