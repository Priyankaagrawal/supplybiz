//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:supplybiz_api_client/src/model/vendor_order_address.dart';
import 'package:supplybiz_api_client/src/model/order_line_input.dart';
import 'package:json_annotation/json_annotation.dart';

part 'vendor_order_place_input.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class VendorOrderPlaceInput {
  /// Returns a new [VendorOrderPlaceInput] instance.
  VendorOrderPlaceInput({
    required this.deliveryDate,
    required this.timeSlot,
    required this.paymentMode,
    required this.items,
    required this.expectedTotalPaise,
    required this.vendorCustomerId,
    required this.address,
  });

  @JsonKey(
    name: r'deliveryDate',
    required: true,
    includeIfNull: false,
  )
  final DateTime deliveryDate;

  @JsonKey(
    name: r'timeSlot',
    required: true,
    includeIfNull: false,
  )
  final String timeSlot;

  @JsonKey(
    name: r'paymentMode',
    required: true,
    includeIfNull: false,
  )
  final VendorOrderPlaceInputPaymentModeEnum paymentMode;

  @JsonKey(
    name: r'items',
    required: true,
    includeIfNull: false,
  )
  final List<OrderLineInput> items;

  /// Reviewed quote total, exact integer paise as decimal string.
  @JsonKey(
    name: r'expectedTotalPaise',
    required: true,
    includeIfNull: false,
  )
  final String expectedTotalPaise;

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
      other is VendorOrderPlaceInput &&
          other.deliveryDate == deliveryDate &&
          other.timeSlot == timeSlot &&
          other.paymentMode == paymentMode &&
          other.items == items &&
          other.expectedTotalPaise == expectedTotalPaise &&
          other.vendorCustomerId == vendorCustomerId &&
          other.address == address;

  @override
  int get hashCode =>
      deliveryDate.hashCode +
      timeSlot.hashCode +
      paymentMode.hashCode +
      items.hashCode +
      expectedTotalPaise.hashCode +
      vendorCustomerId.hashCode +
      address.hashCode;

  factory VendorOrderPlaceInput.fromJson(Map<String, dynamic> json) =>
      _$VendorOrderPlaceInputFromJson(json);

  Map<String, dynamic> toJson() => _$VendorOrderPlaceInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum VendorOrderPlaceInputPaymentModeEnum {
  @JsonValue(r'POD_CASH')
  POD_CASH(r'POD_CASH'),
  @JsonValue(r'POD_UPI')
  POD_UPI(r'POD_UPI');

  const VendorOrderPlaceInputPaymentModeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
