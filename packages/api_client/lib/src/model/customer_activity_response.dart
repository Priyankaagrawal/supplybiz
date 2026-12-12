//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:supplybiz_api_client/src/model/customer_activity_subscription.dart';
import 'package:supplybiz_api_client/src/model/customer_activity_payment.dart';
import 'package:supplybiz_api_client/src/model/customer_activity_order.dart';
import 'package:json_annotation/json_annotation.dart';

part 'customer_activity_response.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerActivityResponse {
  /// Returns a new [CustomerActivityResponse] instance.
  CustomerActivityResponse({
    required this.ordersTotal,
    required this.paymentsTotal,
    required this.subscriptionsTotal,
    required this.purchaseTotalPaise,
    required this.duePaise,
    required this.orders,
    required this.payments,
    required this.subscriptions,
    required this.ordersHasMore,
    required this.paymentsHasMore,
    required this.subscriptionsHasMore,
  });

  @JsonKey(
    name: r'ordersTotal',
    required: true,
    includeIfNull: false,
  )
  final int ordersTotal;

  @JsonKey(
    name: r'paymentsTotal',
    required: true,
    includeIfNull: false,
  )
  final int paymentsTotal;

  @JsonKey(
    name: r'subscriptionsTotal',
    required: true,
    includeIfNull: false,
  )
  final int subscriptionsTotal;

  /// Delivered order value plus customer-linked POS sales. Not payments received.
  @JsonKey(
    name: r'purchaseTotalPaise',
    required: true,
    includeIfNull: false,
  )
  final String purchaseTotalPaise;

  /// Signed debit minus credit from the owned immutable ledger; negative means credit.
  @JsonKey(
    name: r'duePaise',
    required: true,
    includeIfNull: false,
  )
  final String duePaise;

  @JsonKey(
    name: r'orders',
    required: true,
    includeIfNull: false,
  )
  final List<CustomerActivityOrder> orders;

  @JsonKey(
    name: r'payments',
    required: true,
    includeIfNull: false,
  )
  final List<CustomerActivityPayment> payments;

  @JsonKey(
    name: r'subscriptions',
    required: true,
    includeIfNull: false,
  )
  final List<CustomerActivitySubscription> subscriptions;

  @JsonKey(
    name: r'ordersHasMore',
    required: true,
    includeIfNull: false,
  )
  final bool ordersHasMore;

  @JsonKey(
    name: r'paymentsHasMore',
    required: true,
    includeIfNull: false,
  )
  final bool paymentsHasMore;

  @JsonKey(
    name: r'subscriptionsHasMore',
    required: true,
    includeIfNull: false,
  )
  final bool subscriptionsHasMore;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomerActivityResponse &&
          other.ordersTotal == ordersTotal &&
          other.paymentsTotal == paymentsTotal &&
          other.subscriptionsTotal == subscriptionsTotal &&
          other.purchaseTotalPaise == purchaseTotalPaise &&
          other.duePaise == duePaise &&
          other.orders == orders &&
          other.payments == payments &&
          other.subscriptions == subscriptions &&
          other.ordersHasMore == ordersHasMore &&
          other.paymentsHasMore == paymentsHasMore &&
          other.subscriptionsHasMore == subscriptionsHasMore;

  @override
  int get hashCode =>
      ordersTotal.hashCode +
      paymentsTotal.hashCode +
      subscriptionsTotal.hashCode +
      purchaseTotalPaise.hashCode +
      duePaise.hashCode +
      orders.hashCode +
      payments.hashCode +
      subscriptions.hashCode +
      ordersHasMore.hashCode +
      paymentsHasMore.hashCode +
      subscriptionsHasMore.hashCode;

  factory CustomerActivityResponse.fromJson(Map<String, dynamic> json) =>
      _$CustomerActivityResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerActivityResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
