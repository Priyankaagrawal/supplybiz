# supplybiz_api_client.model.VendorOrderPlaceInput

## Load the model package
```dart
import 'package:supplybiz_api_client/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**deliveryDate** | [**DateTime**](DateTime.md) |  |
**timeSlot** | **String** |  |
**paymentMode** | **String** |  |
**items** | [**List&lt;OrderLineInput&gt;**](OrderLineInput.md) |  |
**expectedTotalPaise** | **String** | Reviewed quote total, exact integer paise as decimal string. |
**vendorCustomerId** | **String** |  |
**address** | [**VendorOrderAddress**](VendorOrderAddress.md) | Explicit delivery snapshot; does not read or change the customer account address book. |

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


