// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vendor_profile_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VendorProfileResponse _$VendorProfileResponseFromJson(
        Map<String, dynamic> json) =>
    $checkedCreate(
      'VendorProfileResponse',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'id',
            'categoryId',
            'onboardingStep',
            'kycStatus',
            'businessName',
            'gstin',
            'addressLine',
            'city',
            'state',
            'pincode',
            'latitude',
            'longitude',
            'shopPhotoMediaId',
            'settings'
          ],
        );
        final val = VendorProfileResponse(
          registered: $checkedConvert('registered', (v) => v as bool?),
          profileComplete:
              $checkedConvert('profileComplete', (v) => v as bool?),
          ownerName: $checkedConvert('ownerName', (v) => v as String?),
          mobile: $checkedConvert('mobile', (v) => v as String?),
          profileUpdatedAt: $checkedConvert('profileUpdatedAt',
              (v) => v == null ? null : DateTime.parse(v as String)),
          bankAccountLast4:
              $checkedConvert('bankAccountLast4', (v) => v as String?),
          trialStartsAt: $checkedConvert('trialStartsAt',
              (v) => v == null ? null : DateTime.parse(v as String)),
          trialEndsAt: $checkedConvert('trialEndsAt',
              (v) => v == null ? null : DateTime.parse(v as String)),
          lifecycleStatuses: $checkedConvert('lifecycleStatuses',
              (v) => (v as List<dynamic>?)?.map((e) => e as String).toList()),
          id: $checkedConvert('id', (v) => v as String),
          categoryId: $checkedConvert('categoryId', (v) => v as String),
          onboardingStep:
              $checkedConvert('onboardingStep', (v) => (v as num).toInt()),
          kycStatus: $checkedConvert('kycStatus', (v) => v as String),
          businessName: $checkedConvert('businessName', (v) => v as String?),
          gstin: $checkedConvert('gstin', (v) => v as String?),
          addressLine: $checkedConvert('addressLine', (v) => v as String?),
          city: $checkedConvert('city', (v) => v as String?),
          state: $checkedConvert('state', (v) => v as String?),
          pincode: $checkedConvert('pincode', (v) => v as String?),
          latitude: $checkedConvert('latitude', (v) => v as num?),
          longitude: $checkedConvert('longitude', (v) => v as num?),
          shopPhotoMediaId:
              $checkedConvert('shopPhotoMediaId', (v) => v as String?),
          settings: $checkedConvert(
              'settings',
              (v) =>
                  VendorSettingsResponse.fromJson(v as Map<String, dynamic>)),
        );
        return val;
      },
    );

Map<String, dynamic> _$VendorProfileResponseToJson(
        VendorProfileResponse instance) =>
    <String, dynamic>{
      if (instance.registered case final value?) 'registered': value,
      if (instance.profileComplete case final value?) 'profileComplete': value,
      if (instance.ownerName case final value?) 'ownerName': value,
      if (instance.mobile case final value?) 'mobile': value,
      if (instance.profileUpdatedAt?.toIso8601String() case final value?)
        'profileUpdatedAt': value,
      if (instance.bankAccountLast4 case final value?)
        'bankAccountLast4': value,
      if (instance.trialStartsAt?.toIso8601String() case final value?)
        'trialStartsAt': value,
      if (instance.trialEndsAt?.toIso8601String() case final value?)
        'trialEndsAt': value,
      if (instance.lifecycleStatuses case final value?)
        'lifecycleStatuses': value,
      'id': instance.id,
      'categoryId': instance.categoryId,
      'onboardingStep': instance.onboardingStep,
      'kycStatus': instance.kycStatus,
      'businessName': instance.businessName,
      'gstin': instance.gstin,
      'addressLine': instance.addressLine,
      'city': instance.city,
      'state': instance.state,
      'pincode': instance.pincode,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'shopPhotoMediaId': instance.shopPhotoMediaId,
      'settings': instance.settings.toJson(),
    };
