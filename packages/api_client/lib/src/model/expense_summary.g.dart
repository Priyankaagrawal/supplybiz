// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseSummary _$ExpenseSummaryFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ExpenseSummary',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'totalPaise',
            'orderPaise',
            'subscriptionPaise',
            'manualPaise',
            'upcomingPaise',
            'upcomingCount'
          ],
        );
        final val = ExpenseSummary(
          totalPaise: $checkedConvert('totalPaise', (v) => v as String),
          orderPaise: $checkedConvert('orderPaise', (v) => v as String),
          subscriptionPaise:
              $checkedConvert('subscriptionPaise', (v) => v as String),
          manualPaise: $checkedConvert('manualPaise', (v) => v as String),
          upcomingPaise: $checkedConvert('upcomingPaise', (v) => v as String),
          upcomingCount:
              $checkedConvert('upcomingCount', (v) => (v as num).toInt()),
        );
        return val;
      },
    );

Map<String, dynamic> _$ExpenseSummaryToJson(ExpenseSummary instance) =>
    <String, dynamic>{
      'totalPaise': instance.totalPaise,
      'orderPaise': instance.orderPaise,
      'subscriptionPaise': instance.subscriptionPaise,
      'manualPaise': instance.manualPaise,
      'upcomingPaise': instance.upcomingPaise,
      'upcomingCount': instance.upcomingCount,
    };
