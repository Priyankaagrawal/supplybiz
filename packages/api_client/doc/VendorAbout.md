# supplybiz_api_client.model.VendorAbout

## Load the model package
```dart
import 'package:supplybiz_api_client/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  |
**businessName** | **String** |  |
**categoryId** | **String** |  |
**shopPhotoMediaId** | **String** |  |
**badges** | **List&lt;String&gt;** | Includes exactly one KYC label: VERIFIED or UNVERIFIED. Verification is informational. |
**distanceMeters** | **num** |  |
**completedOrders30Days** | **int** |  |
**favorite** | **bool** |  |
**serviceable** | **bool** | False when outside the delivery radius and supported pincodes. Browsing is allowed; ordering and subscriptions remain blocked. | [optional] [default to true]
**address** | **String** |  |
**city** | **String** |  |
**state** | **String** |  |
**pincode** | **String** |  |
**deliveryChargePaise** | **int** |  |
**minOrderPaise** | **int** |  |
**openingHours** | **Map&lt;String, Object&gt;** | Unconfigured until business-hours settings exist. |
**holidays** | [**List&lt;VendorAboutHolidaysInner&gt;**](VendorAboutHolidaysInner.md) |  |

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


