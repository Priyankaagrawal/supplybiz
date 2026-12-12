//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:supplybiz_api_client/src/model/vendor_order_address.dart';
import 'package:supplybiz_api_client/src/model/order_line_input.dart';
import 'package:json_annotation/json_annotation.dart';

part 'vendor_order_quote_input.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class VendorOrderQuoteInput {
  /// Returns a new [VendorOrderQuoteInput] instance.
  VendorOrderQuoteInput({
    required this.deliveryDate,
    required this.timeSlot,
    required this.paymentMode,
    required this.items,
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
  final VendorOrderQuoteInputPaymentModeEnum paymentMode;

  @JsonKey(
    name: r'items',
    required: true,
    includeIfNull: false,
  )
  final List<OrderLineInput> items;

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
      other is VendorOrderQuoteInput &&
          other.deliveryDate == deliveryDate &&
          other.timeSlot == timeSlot &&
          other.paymentMode == paymentMode &&
          other.items == items &&
          other.vendorCustomerId == vendorCustomerId &&
          other.address == address;

  @override
  int get hashCode =>
      deliveryDate.hashCode +
      timeSlot.hashCode +
      paymentMode.hashCode +
      items.hashCode +
      vendorCustomerId.hashCode +
      address.hashCode;

  factory VendorOrderQuoteInput.fromJson(Map<String, dynamic> json) =>
      _$VendorOrderQuoteInputFromJson(json);

  Map<String, dynamic> toJson() => _$VendorOrderQuoteInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum VendorOrderQuoteInputPaymentModeEnum {
  @JsonValue(r'POD_CASH')
  POD_CASH(r'POD_CASH'),
  @JsonValue(r'POD_UPI')
  POD_UPI(r'POD_UPI');

  const VendorOrderQuoteInputPaymentModeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
