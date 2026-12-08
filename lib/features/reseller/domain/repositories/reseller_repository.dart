import 'package:dio/dio.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/exception/api_error_handler.dart';
import 'package:flutter_sixvalley_ecommerce/features/reseller/domain/models/reseller_link_model.dart';

/// The result of a reseller API call: [data] on success, otherwise a message to show.
class ResellerResult<T> {
  final T? data;
  final String? error;
  const ResellerResult.ok(this.data) : error = null;
  const ResellerResult.failed(this.error) : data = null;
  bool get isOk => error == null;
}

/// Reseller links (logged-in users). Backend: Api\ResellerLinkController, the same rules as the
/// website's product page: a link's price is from the dealer price up to the MRP.
class ResellerRepository {
  static const String productLinksUri = '/api/reseller/products/';
  static const String linksUri = '/api/reseller/links';

  final DioClient dioClient;
  ResellerRepository({required this.dioClient});

  Future<ResellerResult<ResellerProductLinks>> getProductLinks(int productId) {
    return _call(() => dioClient.get('$productLinksUri$productId/links'),
        (data) => ResellerProductLinks.fromJson(data));
  }

  Future<ResellerResult<ResellerLink>> createLink(int productId, double price, String? label) {
    return _call(
      () => dioClient.post(linksUri, data: {
        'product_id': productId,
        'price': price,
        if (label != null && label.trim().isNotEmpty) 'label': label.trim(),
      }),
      (data) => ResellerLink.fromJson((data['link'] as Map).cast<String, dynamic>()),
    );
  }

  Future<ResellerResult<bool>> deleteLink(int linkId) {
    return _call(() => dioClient.delete('$linksUri/$linkId'), (_) => true);
  }

  Future<ResellerResult<T>> _call<T>(
    Future<Response> Function() request,
    T Function(Map<String, dynamic> data) parse,
  ) async {
    try {
      final response = await request();
      final body = response.data;
      final data = body is Map && body['data'] is Map ? (body['data'] as Map).cast<String, dynamic>() : <String, dynamic>{};
      return ResellerResult.ok(parse(data));
    } on DioException catch (e) {
      // The backend's message is already in Bangla (e.g. "দাম MRP ৳990-এর বেশি হতে পারবে না।").
      final body = e.response?.data;
      if (body is Map && body['message'] is String) return ResellerResult.failed(body['message'] as String);
      return ResellerResult.failed('${ApiErrorHandler.getMessage(e)}');
    } catch (e) {
      return ResellerResult.failed('কিছু একটা সমস্যা হয়েছে, আবার চেষ্টা করুন।');
    }
  }
}
