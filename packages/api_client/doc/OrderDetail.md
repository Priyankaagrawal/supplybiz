# supplybiz_api_client.model.OrderDetail

## Load the model package
```dart
import 'package:supplybiz_api_client/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**customerDisplayName** | **String** | Customer name on the authenticated Vendor owned-order list. | [optional]
**customerDisplayMobile** | **String** | Customer contact on the authenticated Vendor owned-order list. | [optional]
**itemSummary** | **List&lt;String&gt;** |  | [optional]
**id** | **String** |  |
**orderNo** | **String** |  |
**vendorId** | **String** |  |
**status** | **String** |  |
**version** | **int** |  |
**deliveryDate** | [**DateTime**](DateTime.md) |  |
**timeSlot** | **String** |  |
**totalPaise** | **String** |  |
**paymentMode** | **String** |  |
**paymentStatus** | **String** |  |
**source_** | **String** |  |
**createdAt** | **String** |  |
**vendorMobile** | **String** | Owned order vendor contact for dialer handoff. | [optional]
**vendorName** | **String** |  |
**customerName** | **String** |  |
**customerMobile** | **String** |  |
**address** | [**AddressResponse**](AddressResponse.md) |  |
**items** | [**List&lt;OrderPricedLine&gt;**](OrderPricedLine.md) |  |
**timeline** | [**List&lt;OrderStatusEvent&gt;**](OrderStatusEvent.md) |  |
**subtotalPaise** | **String** |  |
**deliveryChargePaise** | **String** |  |
**discountPaise** | **String** |  |
**rejectReason** | **String** |  |
**cancelReason** | **String** |  |
**failReason** | **String** |  |

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


