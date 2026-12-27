# supplybiz_api_client.model.VendorProfileResponse

## Load the model package
```dart
import 'package:supplybiz_api_client/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**registered** | **bool** |  | [optional]
**profileComplete** | **bool** |  | [optional]
**ownerName** | **String** |  | [optional]
**mobile** | **String** |  | [optional]
**profileUpdatedAt** | [**DateTime**](DateTime.md) |  | [optional]
**bankAccountLast4** | **String** |  | [optional]
**trialStartsAt** | [**DateTime**](DateTime.md) |  | [optional]
**trialEndsAt** | [**DateTime**](DateTime.md) |  | [optional]
**lifecycleStatuses** | **List&lt;String&gt;** |  | [optional]
**id** | **String** |  |
**categoryId** | **String** |  |
**onboardingStep** | **int** | Next onboarding screen: 2 business, 3 KYC, 4 status. Never regresses. |
**kycStatus** | **String** |  |
**businessName** | **String** |  |
**gstin** | **String** |  |
**addressLine** | **String** |  |
**city** | **String** |  |
**state** | **String** |  |
**pincode** | **String** |  |
**latitude** | **num** |  |
**longitude** | **num** |  |
**shopPhotoMediaId** | **String** |  |
**settings** | [**VendorSettingsResponse**](VendorSettingsResponse.md) |  |

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


