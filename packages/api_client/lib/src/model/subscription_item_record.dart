//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'subscription_item_record.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SubscriptionItemRecord {
  /// Returns a new [SubscriptionItemRecord] instance.
  SubscriptionItemRecord({
    required this.productId,
    required this.qty,
    required this.productName,
    required this.unitPricePaise,
    required this.moq,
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

  @JsonKey(
    name: r'productName',
    required: true,
    includeIfNull: false,
  )
  final String productName;

  /// Current per-pack subscription price in integer paise.
  @JsonKey(
    name: r'unitPricePaise',
    required: true,
    includeIfNull: false,
  )
  final String unitPricePaise;

  @JsonKey(
    name: r'moq',
    required: true,
    includeIfNull: false,
  )
  final int moq;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubscriptionItemRecord &&
          other.productId == productId &&
          other.qty == qty &&
          other.productName == productName &&
          other.unitPricePaise == unitPricePaise &&
          other.moq == moq;

  @override
  int get hashCode =>
      productId.hashCode +
      qty.hashCode +
      productName.hashCode +
      unitPricePaise.hashCode +
      moq.hashCode;

  factory SubscriptionItemRecord.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionItemRecordFromJson(json);

  Map<String, dynamic> toJson() => _$SubscriptionItemRecordToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
