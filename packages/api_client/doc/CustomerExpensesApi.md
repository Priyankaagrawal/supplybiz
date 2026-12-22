# supplybiz_api_client.api.CustomerExpensesApi

## Load the API package
```dart
import 'package:supplybiz_api_client/api.dart';
```

All URIs are relative to *http://localhost:3000*

Method | HTTP request | Description
------------- | ------------- | -------------
[**customerExpensesControllerCreate**](CustomerExpensesApi.md#customerexpensescontrollercreate) | **POST** /api/v1/customer/expenses |
[**customerExpensesControllerDelete**](CustomerExpensesApi.md#customerexpensescontrollerdelete) | **DELETE** /api/v1/customer/expenses/{id} |
[**customerExpensesControllerList**](CustomerExpensesApi.md#customerexpensescontrollerlist) | **GET** /api/v1/customer/expenses |
[**customerExpensesControllerPatch**](CustomerExpensesApi.md#customerexpensescontrollerpatch) | **PATCH** /api/v1/customer/expenses/{id} |


# **customerExpensesControllerCreate**
> ExpenseMutation customerExpensesControllerCreate(idempotencyKey, expenseInput)



### Example
```dart
import 'package:supplybiz_api_client/api.dart';

final api = SupplybizApiClient().getCustomerExpensesApi();
final String idempotencyKey = idempotencyKey_example; // String |
final ExpenseInput expenseInput = ; // ExpenseInput |

try {
    final response = api.customerExpensesControllerCreate(idempotencyKey, expenseInput);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CustomerExpensesApi->customerExpensesControllerCreate: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  |
 **expenseInput** | [**ExpenseInput**](ExpenseInput.md)|  |

### Return type

[**ExpenseMutation**](ExpenseMutation.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **customerExpensesControllerDelete**
> ExpenseMutation customerExpensesControllerDelete(idempotencyKey, id, expenseVersion)



### Example
```dart
import 'package:supplybiz_api_client/api.dart';

final api = SupplybizApiClient().getCustomerExpensesApi();
final String idempotencyKey = idempotencyKey_example; // String |
final String id = id_example; // String |
final ExpenseVersion expenseVersion = ; // ExpenseVersion |

try {
    final response = api.customerExpensesControllerDelete(idempotencyKey, id, expenseVersion);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CustomerExpensesApi->customerExpensesControllerDelete: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  |
 **id** | **String**|  |
 **expenseVersion** | [**ExpenseVersion**](ExpenseVersion.md)|  |

### Return type

[**ExpenseMutation**](ExpenseMutation.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **customerExpensesControllerList**
> ExpenseList customerExpensesControllerList(limit, offset, month, kind, source_, view)



### Example
```dart
import 'package:supplybiz_api_client/api.dart';

final api = SupplybizApiClient().getCustomerExpensesApi();
final int limit = 56; // int |
final int offset = 56; // int |
final String month = month_example; // String | Calendar month YYYY-MM; defaults to server IST current month.
final String kind = kind_example; // String | Defaults to EXPENSE for legacy clients; combined screen requests ALL.
final String source_ = source__example; // String |
final String view = view_example; // String |

try {
    final response = api.customerExpensesControllerList(limit, offset, month, kind, source_, view);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CustomerExpensesApi->customerExpensesControllerList: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **int**|  | [optional] [default to 20]
 **offset** | **int**|  | [optional] [default to 0]
 **month** | **String**| Calendar month YYYY-MM; defaults to server IST current month. | [optional]
 **kind** | **String**| Defaults to EXPENSE for legacy clients; combined screen requests ALL. | [optional]
 **source_** | **String**|  | [optional]
 **view** | **String**|  | [optional]

### Return type

[**ExpenseList**](ExpenseList.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **customerExpensesControllerPatch**
> ExpenseMutation customerExpensesControllerPatch(idempotencyKey, id, expensePatch)



### Example
```dart
import 'package:supplybiz_api_client/api.dart';

final api = SupplybizApiClient().getCustomerExpensesApi();
final String idempotencyKey = idempotencyKey_example; // String |
final String id = id_example; // String |
final ExpensePatch expensePatch = ; // ExpensePatch |

try {
    final response = api.customerExpensesControllerPatch(idempotencyKey, id, expensePatch);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CustomerExpensesApi->customerExpensesControllerPatch: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  |
 **id** | **String**|  |
 **expensePatch** | [**ExpensePatch**](ExpensePatch.md)|  |

### Return type

[**ExpenseMutation**](ExpenseMutation.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

