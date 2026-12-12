# supplybiz_api_client.model.VendorSettingsResponse

## Load the model package
```dart
import 'package:supplybiz_api_client/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**slotCutoffs** | [**List&lt;DeliverySlotCutoff&gt;**](DeliverySlotCutoff.md) | Per-slot same-day cutoffs; legacy responses may omit this list. | [optional]
**sameDayCutoff** | **String** | IST HH:mm; older replay snapshots may omit it. | [optional]
**pincodes** | **List&lt;String&gt;** | Present on fresh reads/writes; older onboarding replay snapshots may omit it. | [optional]
**serviceRadiusKm** | **int** |  |
**deliveryChargePaise** | **int** |  |
**minOrderPaise** | **int** |  |
**timeSlots** | **List&lt;String&gt;** |  |
**autoAcceptSubscriptions** | **bool** |  |
**acceptingToday** | **bool** |  |
**deliveryPaused** | **bool** |  |
**allowKhataOrders** | **bool** |  |
**version** | **int** |  |

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


