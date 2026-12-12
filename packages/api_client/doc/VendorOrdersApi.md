# supplybiz_api_client.api.VendorOrdersApi

## Load the API package
```dart
import 'package:supplybiz_api_client/api.dart';
```

All URIs are relative to *http://localhost:3000*

Method | HTTP request | Description
------------- | ------------- | -------------
[**vendorOrdersControllerCreate**](VendorOrdersApi.md#vendororderscontrollercreate) | **POST** /api/v1/vendor/orders |
[**vendorOrdersControllerDetail**](VendorOrdersApi.md#vendororderscontrollerdetail) | **GET** /api/v1/vendor/orders/{id} |
[**vendorOrdersControllerList**](VendorOrdersApi.md#vendororderscontrollerlist) | **GET** /api/v1/vendor/orders |
[**vendorOrdersControllerOptions**](VendorOrdersApi.md#vendororderscontrolleroptions) | **POST** /api/v1/vendor/orders/checkout-options |
[**vendorOrdersControllerQuote**](VendorOrdersApi.md#vendororderscontrollerquote) | **POST** /api/v1/vendor/orders/quote |
[**vendorOrdersControllerTransition**](VendorOrdersApi.md#vendororderscontrollertransition) | **POST** /api/v1/vendor/orders/{id}/transitions |


# **vendorOrdersControllerCreate**
> OrderResult vendorOrdersControllerCreate(idempotencyKey, vendorOrderPlaceInput)



### Example
```dart
import 'package:supplybiz_api_client/api.dart';

final api = SupplybizApiClient().getVendorOrdersApi();
final String idempotencyKey = idempotencyKey_example; // String |
final VendorOrderPlaceInput vendorOrderPlaceInput = ; // VendorOrderPlaceInput |

try {
    final response = api.vendorOrdersControllerCreate(idempotencyKey, vendorOrderPlaceInput);
    print(response);
} on DioException catch (e) {
    print('Exception when calling VendorOrdersApi->vendorOrdersControllerCreate: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  |
 **vendorOrderPlaceInput** | [**VendorOrderPlaceInput**](VendorOrderPlaceInput.md)|  |

### Return type

[**OrderResult**](OrderResult.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **vendorOrdersControllerDetail**
> OrderDetail vendorOrdersControllerDetail(id)



### Example
```dart
import 'package:supplybiz_api_client/api.dart';

final api = SupplybizApiClient().getVendorOrdersApi();
final String id = id_example; // String |

try {
    final response = api.vendorOrdersControllerDetail(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling VendorOrdersApi->vendorOrdersControllerDetail: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  |

### Return type

[**OrderDetail**](OrderDetail.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **vendorOrdersControllerList**
> OrderList vendorOrdersControllerList(status, tab, q, date, limit, offset)



### Example
```dart
import 'package:supplybiz_api_client/api.dart';

final api = SupplybizApiClient().getVendorOrdersApi();
final String status = status_example; // String |
final String tab = tab_example; // String |
final String q = q_example; // String |
final DateTime date = 2013-10-20; // DateTime |
final int limit = 56; // int |
final int offset = 56; // int |

try {
    final response = api.vendorOrdersControllerList(status, tab, q, date, limit, offset);
    print(response);
} on DioException catch (e) {
    print('Exception when calling VendorOrdersApi->vendorOrdersControllerList: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **status** | **String**|  | [optional]
 **tab** | **String**|  | [optional]
 **q** | **String**|  | [optional]
 **date** | **DateTime**|  | [optional]
 **limit** | **int**|  | [optional] [default to 20]
 **offset** | **int**|  | [optional] [default to 0]

### Return type

[**OrderList**](OrderList.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **vendorOrdersControllerOptions**
> CheckoutOptions vendorOrdersControllerOptions(vendorOrderOptionsInput)



### Example
```dart
import 'package:supplybiz_api_client/api.dart';

final api = SupplybizApiClient().getVendorOrdersApi();
final VendorOrderOptionsInput vendorOrderOptionsInput = ; // VendorOrderOptionsInput |

try {
    final response = api.vendorOrdersControllerOptions(vendorOrderOptionsInput);
    print(response);
} on DioException catch (e) {
    print('Exception when calling VendorOrdersApi->vendorOrdersControllerOptions: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **vendorOrderOptionsInput** | [**VendorOrderOptionsInput**](VendorOrderOptionsInput.md)|  |

### Return type

[**CheckoutOptions**](CheckoutOptions.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **vendorOrdersControllerQuote**
> OrderQuote vendorOrdersControllerQuote(vendorOrderQuoteInput)



### Example
```dart
import 'package:supplybiz_api_client/api.dart';

final api = SupplybizApiClient().getVendorOrdersApi();
final VendorOrderQuoteInput vendorOrderQuoteInput = ; // VendorOrderQuoteInput |

try {
    final response = api.vendorOrdersControllerQuote(vendorOrderQuoteInput);
    print(response);
} on DioException catch (e) {
    print('Exception when calling VendorOrdersApi->vendorOrdersControllerQuote: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **vendorOrderQuoteInput** | [**VendorOrderQuoteInput**](VendorOrderQuoteInput.md)|  |

### Return type

[**OrderQuote**](OrderQuote.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **vendorOrdersControllerTransition**
> OrderResult vendorOrdersControllerTransition(id, idempotencyKey, orderTransitionInput)



### Example
```dart
import 'package:supplybiz_api_client/api.dart';

final api = SupplybizApiClient().getVendorOrdersApi();
final String id = id_example; // String |
final String idempotencyKey = idempotencyKey_example; // String |
final OrderTransitionInput orderTransitionInput = ; // OrderTransitionInput |

try {
    final response = api.vendorOrdersControllerTransition(id, idempotencyKey, orderTransitionInput);
    print(response);
} on DioException catch (e) {
    print('Exception when calling VendorOrdersApi->vendorOrdersControllerTransition: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  |
 **idempotencyKey** | **String**|  |
 **orderTransitionInput** | [**OrderTransitionInput**](OrderTransitionInput.md)|  |

### Return type

[**OrderResult**](OrderResult.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

