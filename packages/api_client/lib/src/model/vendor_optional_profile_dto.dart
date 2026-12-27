//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:supplybiz_api_client/src/model/vendor_bank_profile_dto.dart';
import 'package:json_annotation/json_annotation.dart';

part 'vendor_optional_profile_dto.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class VendorOptionalProfileDto {
  /// Returns a new [VendorOptionalProfileDto] instance.
  VendorOptionalProfileDto({
    required this.expectedUpdatedAt,
    required this.ownerName,
    required this.shopPhotoMediaId,
    this.bank,
  });

  @JsonKey(
    name: r'expectedUpdatedAt',
    required: true,
    includeIfNull: false,
  )
  final DateTime expectedUpdatedAt;

  @JsonKey(
    name: r'ownerName',
    required: true,
    includeIfNull: false,
  )
  final String ownerName;

  @JsonKey(
    name: r'shopPhotoMediaId',
    required: true,
    includeIfNull: true,
  )
  final String? shopPhotoMediaId;

  @JsonKey(
    name: r'bank',
    required: false,
    includeIfNull: false,
  )
  final VendorBankProfileDto? bank;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VendorOptionalProfileDto &&
          other.expectedUpdatedAt == expectedUpdatedAt &&
          other.ownerName == ownerName &&
          other.shopPhotoMediaId == shopPhotoMediaId &&
          other.bank == bank;

  @override
  int get hashCode =>
      expectedUpdatedAt.hashCode +
      ownerName.hashCode +
      (shopPhotoMediaId == null ? 0 : shopPhotoMediaId.hashCode) +
      bank.hashCode;

  factory VendorOptionalProfileDto.fromJson(Map<String, dynamic> json) =>
      _$VendorOptionalProfileDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VendorOptionalProfileDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
