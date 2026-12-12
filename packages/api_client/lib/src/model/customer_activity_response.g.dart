// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_activity_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerActivityResponse _$CustomerActivityResponseFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'CustomerActivityResponse',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'ordersTotal',
            'paymentsTotal',
            'subscriptionsTotal',
            'purchaseTotalPaise',
            'duePaise',
            'orders',
            'payments',
            'subscriptions',
            'ordersHasMore',
            'paymentsHasMore',
            'subscriptionsHasMore'
          ],
        );
        final val = CustomerActivityResponse(
          ordersTotal:
              $checkedConvert('ordersTotal', (v) => (v as num).toInt()),
          paymentsTotal:
              $checkedConvert('paymentsTotal', (v) => (v as num).toInt()),
          subscriptionsTotal:
              $checkedConvert('subscriptionsTotal', (v) => (v as num).toInt()),
          purchaseTotalPaise:
              $checkedConvert('purchaseTotalPaise', (v) => v as String),
          duePaise: $checkedConvert('duePaise', (v) => v as String),
          orders: $checkedConvert(
              'orders',
              (v) => (v as List<dynamic>)
                  .map((e) =>
                      CustomerActivityOrder.fromJson(e as Map<String, dynamic>))
                  .toList()),
          payments: $checkedConvert(
              'payments',
              (v) => (v as List<dynamic>)
                  .map((e) => CustomerActivityPayment.fromJson(
                      e as Map<String, dynamic>))
                  .toList()),
          subscriptions: $checkedConvert(
              'subscriptions',
              (v) => (v as List<dynamic>)
                  .map((e) => CustomerActivitySubscription.fromJson(
                      e as Map<String, dynamic>))
                  .toList()),
          ordersHasMore: $checkedConvert('ordersHasMore', (v) => v as bool),
          paymentsHasMore: $checkedConvert('paymentsHasMore', (v) => v as bool),
          subscriptionsHasMore:
              $checkedConvert('subscriptionsHasMore', (v) => v as bool),
        );
        return val;
      },
    );

Map<String, dynamic> _$CustomerActivityResponseToJson(
        CustomerActivityResponse instance) =>
    <String, dynamic>{
      'ordersTotal': instance.ordersTotal,
      'paymentsTotal': instance.paymentsTotal,
      'subscriptionsTotal': instance.subscriptionsTotal,
      'purchaseTotalPaise': instance.purchaseTotalPaise,
      'duePaise': instance.duePaise,
      'orders': instance.orders.map((e) => e.toJson()).toList(),
      'payments': instance.payments.map((e) => e.toJson()).toList(),
      'subscriptions': instance.subscriptions.map((e) => e.toJson()).toList(),
      'ordersHasMore': instance.ordersHasMore,
      'paymentsHasMore': instance.paymentsHasMore,
      'subscriptionsHasMore': instance.subscriptionsHasMore,
    };
