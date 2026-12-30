# supplybiz_api_client.api.CategoryBannersApi

## Load the API package
```dart
import 'package:supplybiz_api_client/api.dart';
```

All URIs are relative to *http://localhost:3000*

Method | HTTP request | Description
------------- | ------------- | -------------
[**adminCategoryBannersControllerContent**](CategoryBannersApi.md#admincategorybannerscontrollercontent) | **GET** /api/v1/admin/categories/{id}/banners/{slot}/content |
[**adminCategoryBannersControllerList**](CategoryBannersApi.md#admincategorybannerscontrollerlist) | **GET** /api/v1/admin/categories/{id}/banners |
[**adminCategoryBannersControllerUpdate**](CategoryBannersApi.md#admincategorybannerscontrollerupdate) | **PUT** /api/v1/admin/categories/{id}/banners/{slot} |
[**adminCategoryBannersControllerUpload**](CategoryBannersApi.md#admincategorybannerscontrollerupload) | **POST** /api/v1/admin/categories/{id}/banners/{slot} |
[**vendorCategoryBannersControllerContent**](CategoryBannersApi.md#vendorcategorybannerscontrollercontent) | **GET** /api/v1/vendor/dashboard/banners/{slot}/content |
[**vendorCategoryBannersControllerList**](CategoryBannersApi.md#vendorcategorybannerscontrollerlist) | **GET** /api/v1/vendor/dashboard/banners |


# **adminCategoryBannersControllerContent**
> Uint8List adminCategoryBannersControllerContent(id, slot, revision)



### Example
```dart
import 'package:supplybiz_api_client/api.dart';

final api = SupplybizApiClient().getCategoryBannersApi();
final String id = id_example; // String |
final String slot = slot_example; // String |
final String revision = revision_example; // String |

try {
    final response = api.adminCategoryBannersControllerContent(id, slot, revision);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CategoryBannersApi->adminCategoryBannersControllerContent: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  |
 **slot** | **String**|  |
 **revision** | **String**|  | [optional]

### Return type

[**Uint8List**](Uint8List.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminCategoryBannersControllerList**
> CategoryBannerList adminCategoryBannersControllerList(id)



### Example
```dart
import 'package:supplybiz_api_client/api.dart';

final api = SupplybizApiClient().getCategoryBannersApi();
final String id = id_example; // String |

try {
    final response = api.adminCategoryBannersControllerList(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CategoryBannersApi->adminCategoryBannersControllerList: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  |

### Return type

[**CategoryBannerList**](CategoryBannerList.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminCategoryBannersControllerUpdate**
> CategoryBannerList adminCategoryBannersControllerUpdate(id, slot, idempotencyKey, xCSRFToken, bannerSettingsInput)



### Example
```dart
import 'package:supplybiz_api_client/api.dart';

final api = SupplybizApiClient().getCategoryBannersApi();
final String id = id_example; // String |
final String slot = slot_example; // String |
final String idempotencyKey = idempotencyKey_example; // String |
final String xCSRFToken = xCSRFToken_example; // String |
final BannerSettingsInput bannerSettingsInput = ; // BannerSettingsInput |

try {
    final response = api.adminCategoryBannersControllerUpdate(id, slot, idempotencyKey, xCSRFToken, bannerSettingsInput);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CategoryBannersApi->adminCategoryBannersControllerUpdate: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  |
 **slot** | **String**|  |
 **idempotencyKey** | **String**|  |
 **xCSRFToken** | **String**|  |
 **bannerSettingsInput** | [**BannerSettingsInput**](BannerSettingsInput.md)|  |

### Return type

[**CategoryBannerList**](CategoryBannerList.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **adminCategoryBannersControllerUpload**
> CategoryBannerList adminCategoryBannersControllerUpload(id, slot, altText, idempotencyKey, xCSRFToken, file, purpose)



### Example
```dart
import 'package:supplybiz_api_client/api.dart';

final api = SupplybizApiClient().getCategoryBannersApi();
final String id = id_example; // String |
final String slot = slot_example; // String |
final String altText = altText_example; // String |
final String idempotencyKey = idempotencyKey_example; // String |
final String xCSRFToken = xCSRFToken_example; // String |
final MultipartFile file = BINARY_DATA_HERE; // MultipartFile |
final String purpose = purpose_example; // String |

try {
    final response = api.adminCategoryBannersControllerUpload(id, slot, altText, idempotencyKey, xCSRFToken, file, purpose);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CategoryBannersApi->adminCategoryBannersControllerUpload: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  |
 **slot** | **String**|  |
 **altText** | **String**|  |
 **idempotencyKey** | **String**|  |
 **xCSRFToken** | **String**|  |
 **file** | **MultipartFile**|  |
 **purpose** | **String**|  |

### Return type

[**CategoryBannerList**](CategoryBannerList.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: multipart/form-data
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **vendorCategoryBannersControllerContent**
> Uint8List vendorCategoryBannersControllerContent(slot, revision)



### Example
```dart
import 'package:supplybiz_api_client/api.dart';

final api = SupplybizApiClient().getCategoryBannersApi();
final String slot = slot_example; // String |
final String revision = revision_example; // String |

try {
    final response = api.vendorCategoryBannersControllerContent(slot, revision);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CategoryBannersApi->vendorCategoryBannersControllerContent: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **slot** | **String**|  |
 **revision** | **String**|  | [optional]

### Return type

[**Uint8List**](Uint8List.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **vendorCategoryBannersControllerList**
> CategoryBannerList vendorCategoryBannersControllerList()



### Example
```dart
import 'package:supplybiz_api_client/api.dart';

final api = SupplybizApiClient().getCategoryBannersApi();

try {
    final response = api.vendorCategoryBannersControllerList();
    print(response);
} on DioException catch (e) {
    print('Exception when calling CategoryBannersApi->vendorCategoryBannersControllerList: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**CategoryBannerList**](CategoryBannerList.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

