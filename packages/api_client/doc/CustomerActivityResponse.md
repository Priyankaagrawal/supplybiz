# supplybiz_api_client.model.CustomerActivityResponse

## Load the model package
```dart
import 'package:supplybiz_api_client/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**ordersTotal** | **int** |  |
**paymentsTotal** | **int** |  |
**subscriptionsTotal** | **int** |  |
**purchaseTotalPaise** | **String** | Delivered order value plus customer-linked POS sales. Not payments received. |
**duePaise** | **String** | Signed debit minus credit from the owned immutable ledger; negative means credit. |
**orders** | [**List&lt;CustomerActivityOrder&gt;**](CustomerActivityOrder.md) |  |
**payments** | [**List&lt;CustomerActivityPayment&gt;**](CustomerActivityPayment.md) |  |
**subscriptions** | [**List&lt;CustomerActivitySubscription&gt;**](CustomerActivitySubscription.md) |  |
**ordersHasMore** | **bool** |  |
**paymentsHasMore** | **bool** |  |
**subscriptionsHasMore** | **bool** |  |

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


