//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:supplybiz_api_client/src/model/vendor_order_address.dart';
import 'package:json_annotation/json_annotation.dart';

part 'vendor_order_options_input.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class VendorOrderOptionsInput {
  /// Returns a new [VendorOrderOptionsInput] instance.
  VendorOrderOptionsInput({
    required this.vendorCustomerId,
    required this.address,
  });

  @JsonKey(
    name: r'vendorCustomerId',
    required: true,
    includeIfNull: false,
  )
  final String vendorCustomerId;

  /// Explicit delivery snapshot; does not read or change the customer account address book.
  @JsonKey(
    name: r'address',
    required: true,
    includeIfNull: false,
  )
  final VendorOrderAddress address;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VendorOrderOptionsInput &&
          other.vendorCustomerId == vendorCustomerId &&
          other.address == address;

  @override
  int get hashCode => vendorCustomerId.hashCode + address.hashCode;

  factory VendorOrderOptionsInput.fromJson(Map<String, dynamic> json) =>
      _$VendorOrderOptionsInputFromJson(json);

  Map<String, dynamic> toJson() => _$VendorOrderOptionsInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
