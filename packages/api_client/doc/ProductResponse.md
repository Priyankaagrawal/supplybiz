# supplybiz_api_client.model.ProductResponse

## Load the model package
```dart
import 'package:supplybiz_api_client/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  |
**name** | **String** |  |
**productType** | **String** |  |
**milkType** | **String** |  |
**unitValue** | **num** |  |
**unitType** | **String** |  |
**sellingPricePaise** | **int** |  |
**subscriptionPricePaise** | **int** |  |
**stockQty** | **int** |  |
**stockTracked** | **bool** | False on BASIC/STANDARD: stockQty is retained history, not an availability limit. Omission on older servers means tracked stock. | [optional] [default to true]
**moq** | **int** |  |
**description** | **String** |  |
**imageMediaId** | **String** |  |
**isActive** | **bool** |  |
**version** | **int** |  |

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


