import 'package:dio/dio.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/models/dealer_models.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_constants.dart';

/// A failed partner-panel call, with the server's message ready to show.
class DealerApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? code; // e.g. 'dealership_pending'

  DealerApiException(this.message, {this.statusCode, this.code});

  bool get isPending => code == 'dealership_pending';

  @override
  String toString() => message;
}

/// A successful call: its data and the server's message (e.g. "Order #12 placed.").
class DealerResult<T> {
  final T data;
  final String? message;

  DealerResult(this.data, this.message);
}

/// The app's partner panel: /api/dealer/... (see DealerPanelController in ttop-laravel).
class DealerRepository {
  final DioClient dioClient;

  DealerRepository({required this.dioClient});

  Future<DealerSummary> summary() async =>
      DealerSummary.fromJson(await _get(AppConstants.dealerSummaryUri));

  Future<DealershipStatus> dealershipStatus() async =>
      DealershipStatus.fromJson(await _get(AppConstants.dealershipStatusUri));

  Future<String?> resubmitDealership(String paymentMethod, String transactionId) async =>
      (await _send(() => dioClient.post(AppConstants.dealershipResubmitUri,
          data: {'payment_method': paymentMethod, 'transaction_id': transactionId}))).message;

  /// [kind]: orders (my purchases), sales (from the ones below me) or network (further down, read-only).
  Future<DealerOrderPage> orders(String kind, {String status = 'open', int page = 1}) async {
    final uri = switch (kind) {
      'sales' => AppConstants.dealerSalesUri,
      'network' => AppConstants.dealerNetworkUri,
      _ => AppConstants.dealerOrdersUri,
    };
    return DealerOrderPage.fromJson(await _get(uri, query: {'status': status, 'page': page}));
  }

  Future<DealerOrder> order(int id) async =>
      DealerOrder.fromJson(Map<String, dynamic>.from((await _get('${AppConstants.dealerOrdersUri}/$id'))['order']));

  /// Products I can order from the one above me, with their stock: (seller name, products).
  Future<(String, List<DealerProduct>)> catalog() async {
    final data = await _get(AppConstants.dealerCatalogUri);
    return (data['seller_name']?.toString() ?? '', _products(data['products']));
  }

  /// My active buyers (dealers or shops) and my catalogue with my own stock.
  Future<(String, List<DealerPerson>, List<DealerProduct>)> buyers() async {
    final data = await _get(AppConstants.dealerBuyersUri);
    final buyers = ((data['buyers'] as List?) ?? []).map((e) => DealerPerson.fromJson(Map<String, dynamic>.from(e))).toList();
    return (data['buyer_label']?.toString() ?? '', buyers, _products(data['products']));
  }

  Future<DealerResult<DealerOrder>> placeOrder(Map<int, int> items, String? note) => _orderCall(() => dioClient.post(
      AppConstants.dealerOrdersUri,
      data: {'items': _ids(items), 'note': _blankToNull(note)}));

  Future<DealerResult<DealerOrder>> placeSale(int buyerId, Map<int, int> items, String? note, bool deliverNow) => _orderCall(() => dioClient.post(
      AppConstants.dealerSalesUri,
      data: {'buyer_id': buyerId, 'items': _ids(items), 'note': _blankToNull(note), 'deliver_now': deliverNow}));

  Future<DealerResult<DealerOrder>> cancel(int id) =>
      _orderCall(() => dioClient.post('${AppConstants.dealerOrdersUri}/$id/cancel'));

  /// The delivery form: the order, my stock per product on it, and in-stock products I could add.
  Future<(DealerOrder, Map<int, int>, List<DealerProduct>)> deliverForm(int id) async {
    final data = await _get('${AppConstants.dealerSalesUri}/$id/deliver');
    final stock = ((data['stock'] as Map?) ?? {}).map((k, v) => MapEntry(int.parse(k.toString()), (v as num).toInt()));
    return (DealerOrder.fromJson(Map<String, dynamic>.from(data['order'])), stock, _products(data['addable']));
  }

  /// With no plan, hands over everything in stock. qty: order_item_id → units; add: product_id → units; remove: order_item_ids.
  Future<DealerResult<DealerOrder>> deliver(int id, {Map<int, int>? qty, Map<int, int>? add, List<int>? remove}) {
    final plan = <String, dynamic>{};
    if (qty != null) plan['qty'] = _ids(qty);
    if (add != null && add.isNotEmpty) plan['add'] = _ids(add);
    if (remove != null && remove.isNotEmpty) plan['remove'] = remove;
    return _orderCall(() => dioClient.post('${AppConstants.dealerSalesUri}/$id/deliver', data: plan));
  }

  /// Lines that can come back, with what the buyer still holds (DealerOrderItem.buyerHolds).
  Future<(DealerOrder, List<DealerOrderItem>)> returnForm(int id) async {
    final data = await _get('${AppConstants.dealerSalesUri}/$id/return');
    final lines = ((data['lines'] as List?) ?? []).map((e) => DealerOrderItem.fromJson(Map<String, dynamic>.from(e))).toList();
    return (DealerOrder.fromJson(Map<String, dynamic>.from(data['order'])), lines);
  }

  Future<DealerResult<DealerOrder>> takeBack(int id, Map<int, int> qty, String? note) => _orderCall(() => dioClient.post(
      '${AppConstants.dealerSalesUri}/$id/return',
      data: {'qty': _ids(qty), 'note': _blankToNull(note)}));

  Future<DealerStock> stock() async => DealerStock.fromJson(await _get(AppConstants.dealerStockUri));

  Future<DealerTeam> team() async => DealerTeam.fromJson(await _get(AppConstants.dealerTeamUri));

  Future<List<DealerPerson>> shops() async {
    final data = await _get(AppConstants.dealerShopsUri);
    return ((data['shops'] as List?) ?? []).map((e) => DealerPerson.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  /// Adds a shop, or with [id] edits one (password optional then).
  Future<String?> saveShop({int? id, required String name, required String phone, String? password,
      required String shopName, required String shopAddress, required bool active}) async {
    final body = {
      'name': name,
      'phone': phone,
      if (password != null && password.isNotEmpty) 'password': password,
      'shop_name': shopName,
      'shop_address': shopAddress,
      'active': active,
    };
    final result = await _send(() => id == null
        ? dioClient.post(AppConstants.dealerShopsUri, data: body)
        : dioClient.put('${AppConstants.dealerShopsUri}/$id', data: body));
    return result.message;
  }

  // ------------------------------------------------------------------ helpers

  Future<Map<String, dynamic>> _get(String uri, {Map<String, dynamic>? query}) async =>
      (await _send(() => dioClient.get(uri, queryParameters: query))).data;

  Future<DealerResult<DealerOrder>> _orderCall(Future<Response> Function() call) async {
    final result = await _send(call);
    return DealerResult(DealerOrder.fromJson(Map<String, dynamic>.from(result.data['order'])), result.message);
  }

  Future<DealerResult<Map<String, dynamic>>> _send(Future<Response> Function() call) async {
    try {
      final response = await call();
      final body = response.data is Map ? Map<String, dynamic>.from(response.data) : <String, dynamic>{};
      final data = body['data'] is Map ? Map<String, dynamic>.from(body['data']) : <String, dynamic>{};
      return DealerResult(data, body['message']?.toString());
    } on DioException catch (e) {
      throw _error(e);
    } on DealerApiException {
      rethrow;
    } catch (e) {
      throw DealerApiException('কিছু একটা সমস্যা হয়েছে। আবার চেষ্টা করুন।');
    }
  }

  DealerApiException _error(DioException e) {
    final status = e.response?.statusCode;
    final body = e.response?.data;
    if (status == null) {
      return DealerApiException('ইন্টারনেট সংযোগ পাওয়া যাচ্ছে না। আবার চেষ্টা করুন।');
    }
    if (status == 401) {
      return DealerApiException('সেশন শেষ হয়ে গেছে। আবার লগইন করুন।', statusCode: 401);
    }
    String? message;
    String? code;
    if (body is Map) {
      code = body['code']?.toString();
      // Laravel validation: the first message of the first invalid field
      final errors = body['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        message = first is List && first.isNotEmpty ? first.first.toString() : first.toString();
      }
      message ??= body['message']?.toString();
    }
    if (status >= 500) {
      message = 'সার্ভারে সমস্যা হয়েছে। কিছুক্ষণ পর আবার চেষ্টা করুন।';
    }
    return DealerApiException(message ?? 'কিছু একটা সমস্যা হয়েছে (কোড $status)।', statusCode: status, code: code);
  }

  static List<DealerProduct> _products(dynamic list) =>
      ((list as List?) ?? []).map((e) => DealerProduct.fromJson(Map<String, dynamic>.from(e))).toList();

  /// JSON object keys must be strings.
  static Map<String, int> _ids(Map<int, int> map) => map.map((k, v) => MapEntry(k.toString(), v));

  static String? _blankToNull(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();
}
