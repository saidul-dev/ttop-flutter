import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/exception/api_error_handler.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/api_response.dart';

/// Public product catalogue: a category's products and product search (Bangla or English).
/// Backend: Api\CatalogController. The response's `data` parses with [CatalogPage.fromJson].
class CatalogRepository {
  static const String categoryUri = '/api/catalog/categories/';
  static const String productsUri = '/api/catalog/products';

  /// Sort keys the backend accepts (ProductSearch::SORTS), with their labels.
  static const Map<String, String> sorts = {
    'relevance': 'সবচেয়ে মিল',
    'newest': 'নতুন আগে',
    'price_asc': 'দাম: কম থেকে বেশি',
    'price_desc': 'দাম: বেশি থেকে কম',
    'discount': 'বেশি ছাড়',
  };

  final DioClient dioClient;
  CatalogRepository({required this.dioClient});

  /// The category's products, its sub-categories' included, and its sub-categories.
  Future<ApiResponse> getCategoryProducts(int categoryId, {int page = 1, String? sort}) {
    return _get('$categoryUri$categoryId', {'page': page, if (sort != null) 'sort': sort});
  }

  /// Products matching [query] by name, code, keywords or category.
  Future<ApiResponse> searchProducts(String query, {int page = 1, String? sort}) {
    return _get(productsUri, {'q': query, 'page': page, if (sort != null) 'sort': sort});
  }

  Future<ApiResponse> _get(String uri, Map<String, dynamic> queryParameters) async {
    try {
      final response = await dioClient.get(uri, queryParameters: queryParameters);
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }
}
