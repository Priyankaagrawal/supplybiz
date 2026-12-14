//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'subscription_item_input.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SubscriptionItemInput {
  /// Returns a new [SubscriptionItemInput] instance.
  SubscriptionItemInput({
    required this.productId,
    required this.qty,
  });

  @JsonKey(
    name: r'productId',
    required: true,
    includeIfNull: false,
  )
  final String productId;

  // minimum: 1
  // maximum: 2147483647
  @JsonKey(
    name: r'qty',
    required: true,
    includeIfNull: false,
  )
  final int qty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubscriptionItemInput &&
          other.productId == productId &&
          other.qty == qty;

  @override
  int get hashCode => productId.hashCode + qty.hashCode;

  factory SubscriptionItemInput.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionItemInputFromJson(json);

  Map<String, dynamic> toJson() => _$SubscriptionItemInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
