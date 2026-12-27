//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'vendor_bank_profile_dto.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class VendorBankProfileDto {
  /// Returns a new [VendorBankProfileDto] instance.
  VendorBankProfileDto({
    required this.holderName,
    required this.bankName,
    required this.accountNumber,
    required this.accountNumberConfirmation,
    required this.ifsc,
  });

  @JsonKey(
    name: r'holderName',
    required: true,
    includeIfNull: false,
  )
  final String holderName;

  @JsonKey(
    name: r'bankName',
    required: true,
    includeIfNull: false,
  )
  final String bankName;

  @JsonKey(
    name: r'accountNumber',
    required: true,
    includeIfNull: false,
  )
  final String accountNumber;

  @JsonKey(
    name: r'accountNumberConfirmation',
    required: true,
    includeIfNull: false,
  )
  final String accountNumberConfirmation;

  @JsonKey(
    name: r'ifsc',
    required: true,
    includeIfNull: false,
  )
  final String ifsc;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VendorBankProfileDto &&
          other.holderName == holderName &&
          other.bankName == bankName &&
          other.accountNumber == accountNumber &&
          other.accountNumberConfirmation == accountNumberConfirmation &&
          other.ifsc == ifsc;

  @override
  int get hashCode =>
      holderName.hashCode +
      bankName.hashCode +
      accountNumber.hashCode +
      accountNumberConfirmation.hashCode +
      ifsc.hashCode;

  factory VendorBankProfileDto.fromJson(Map<String, dynamic> json) =>
      _$VendorBankProfileDtoFromJson(json);

  Map<String, dynamic> toJson() => _$VendorBankProfileDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
