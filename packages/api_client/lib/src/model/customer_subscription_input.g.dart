// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_subscription_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerSubscriptionInput _$CustomerSubscriptionInputFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'CustomerSubscriptionInput',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'weekdays',
            'startDate',
            'timeSlot',
            'paymentMethod',
            'vendorId',
            'addressId'
          ],
        );
        final val = CustomerSubscriptionInput(
          weekdays: $checkedConvert('weekdays',
              (v) => (v as List<dynamic>).map((e) => e as num).toList()),
          startDate:
              $checkedConvert('startDate', (v) => DateTime.parse(v as String)),
          endDate: $checkedConvert(
              'endDate', (v) => v == null ? null : DateTime.parse(v as String)),
          timeSlot: $checkedConvert('timeSlot', (v) => v as String),
          paymentMethod: $checkedConvert(
              'paymentMethod',
              (v) => $enumDecode(
                  _$CustomerSubscriptionInputPaymentMethodEnumEnumMap, v)),
          productId: $checkedConvert('productId', (v) => v as String?),
          qty: $checkedConvert('qty', (v) => (v as num?)?.toInt()),
          items: $checkedConvert(
              'items',
              (v) => (v as List<dynamic>?)
                  ?.map((e) =>
                      SubscriptionItemInput.fromJson(e as Map<String, dynamic>))
                  .toList()),
          vendorId: $checkedConvert('vendorId', (v) => v as String),
          addressId: $checkedConvert('addressId', (v) => v as String),
        );
        return val;
      },
    );

Map<String, dynamic> _$CustomerSubscriptionInputToJson(
        CustomerSubscriptionInput instance) =>
    <String, dynamic>{
      'weekdays': instance.weekdays,
      'startDate': instance.startDate.toIso8601String(),
      if (instance.endDate?.toIso8601String() case final value?)
        'endDate': value,
      'timeSlot': instance.timeSlot,
      'paymentMethod': _$CustomerSubscriptionInputPaymentMethodEnumEnumMap[
          instance.paymentMethod]!,
      if (instance.productId case final value?) 'productId': value,
      if (instance.qty case final value?) 'qty': value,
      if (instance.items?.map((e) => e.toJson()).toList() case final value?)
        'items': value,
      'vendorId': instance.vendorId,
      'addressId': instance.addressId,
    };

const _$CustomerSubscriptionInputPaymentMethodEnumEnumMap = {
  CustomerSubscriptionInputPaymentMethodEnum.CASH: 'CASH',
  CustomerSubscriptionInputPaymentMethodEnum.UPI: 'UPI',
  CustomerSubscriptionInputPaymentMethodEnum.WALLET: 'WALLET',
};
