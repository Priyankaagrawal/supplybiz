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
          earningPaise: $checkedConvert('earningPaise', (v) => v as String?),
          balancePaise: $checkedConvert('balancePaise', (v) => v as String?),
          allTimeTotalPaise:
              $checkedConvert('allTimeTotalPaise', (v) => v as String?),
          allUpcomingCount:
              $checkedConvert('allUpcomingCount', (v) => (v as num?)?.toInt()),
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
      if (instance.earningPaise case final value?) 'earningPaise': value,
      if (instance.balancePaise case final value?) 'balancePaise': value,
      if (instance.allTimeTotalPaise case final value?)
        'allTimeTotalPaise': value,
      if (instance.allUpcomingCount case final value?)
        'allUpcomingCount': value,
      'totalPaise': instance.totalPaise,
      'orderPaise': instance.orderPaise,
      'subscriptionPaise': instance.subscriptionPaise,
      'manualPaise': instance.manualPaise,
      'upcomingPaise': instance.upcomingPaise,
      'upcomingCount': instance.upcomingCount,
    };
