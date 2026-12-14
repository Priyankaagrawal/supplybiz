//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:supplybiz_api_client/src/model/subscription_item_input.dart';
import 'package:json_annotation/json_annotation.dart';

part 'customer_subscription_input.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerSubscriptionInput {
  /// Returns a new [CustomerSubscriptionInput] instance.
  CustomerSubscriptionInput({
    required this.weekdays,
    required this.startDate,
    this.endDate,
    required this.timeSlot,
    required this.paymentMethod,
    this.productId,
    this.qty,
    this.items,
    required this.vendorId,
    required this.addressId,
  });

  /// ISO weekdays 1=Monday through 7=Sunday, unique.
  @JsonKey(
    name: r'weekdays',
    required: true,
    includeIfNull: false,
  )
  final List<num> weekdays;

  @JsonKey(
    name: r'startDate',
    required: true,
    includeIfNull: false,
  )
  final DateTime startDate;

  @JsonKey(
    name: r'endDate',
    required: false,
    includeIfNull: false,
  )
  final DateTime? endDate;

  @JsonKey(
    name: r'timeSlot',
    required: true,
    includeIfNull: false,
  )
  final String timeSlot;

  /// External payment preference; postpaid Khata, no funds held or prepaid charge.
  @JsonKey(
    name: r'paymentMethod',
    required: true,
    includeIfNull: false,
  )
  final CustomerSubscriptionInputPaymentMethodEnum paymentMethod;

  /// Legacy single-product input. Supply either productId/qty or items.
  @JsonKey(
    name: r'productId',
    required: false,
    includeIfNull: false,
  )
  final String? productId;

  // minimum: 1
  // maximum: 2147483647
  @JsonKey(
    name: r'qty',
    required: false,
    includeIfNull: false,
  )
  final int? qty;

  /// One vendor, shared schedule/address. Atomic creation; max 50 distinct products.
  @JsonKey(
    name: r'items',
    required: false,
    includeIfNull: false,
  )
  final List<SubscriptionItemInput>? items;

  @JsonKey(
    name: r'vendorId',
    required: true,
    includeIfNull: false,
  )
  final String vendorId;

  @JsonKey(
    name: r'addressId',
    required: true,
    includeIfNull: false,
  )
  final String addressId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomerSubscriptionInput &&
          other.weekdays == weekdays &&
          other.startDate == startDate &&
          other.endDate == endDate &&
          other.timeSlot == timeSlot &&
          other.paymentMethod == paymentMethod &&
          other.productId == productId &&
          other.qty == qty &&
          other.items == items &&
          other.vendorId == vendorId &&
          other.addressId == addressId;

  @override
  int get hashCode =>
      weekdays.hashCode +
      startDate.hashCode +
      endDate.hashCode +
      timeSlot.hashCode +
      paymentMethod.hashCode +
      productId.hashCode +
      qty.hashCode +
      items.hashCode +
      vendorId.hashCode +
      addressId.hashCode;

  factory CustomerSubscriptionInput.fromJson(Map<String, dynamic> json) =>
      _$CustomerSubscriptionInputFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerSubscriptionInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// External payment preference; postpaid Khata, no funds held or prepaid charge.
enum CustomerSubscriptionInputPaymentMethodEnum {
  @JsonValue(r'CASH')
  CASH(r'CASH'),
  @JsonValue(r'UPI')
  UPI(r'UPI'),
  @JsonValue(r'WALLET')
  WALLET(r'WALLET');

  const CustomerSubscriptionInputPaymentMethodEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
