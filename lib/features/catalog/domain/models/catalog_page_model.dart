import 'package:flutter_sixvalley_ecommerce/features/home/data/model/admin_product_model.dart';

/// A category as the catalogue API (`/api/catalog/...`) returns it.
class CatalogCategory {
  final int id;
  final String name;
  final String? image;

  CatalogCategory({required this.id, required this.name, this.image});

  factory CatalogCategory.fromJson(Map<String, dynamic> json) {
    return CatalogCategory(
      id: json['id'] as int,
      name: (json['name'] ?? '').toString(),
      image: json['image'] as String?,
    );
  }
}

/// One page of `/api/catalog/categories/{id}` or `/api/catalog/products`.
class CatalogPage {
  final List<ProductData> products;
  final int currentPage;
  final int lastPage;
  final int total;

  /// Sub-categories (category screen only).
  final List<CatalogCategory> children;

  /// True when no product matched every search word, so products matching any word were returned.
  final bool anyWord;

  CatalogPage({
    required this.products,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    this.children = const [],
    this.anyWord = false,
  });

  bool get hasMore => currentPage < lastPage;

  factory CatalogPage.fromJson(Map<String, dynamic> data) {
    final pagination = (data['pagination'] as Map?)?.cast<String, dynamic>() ?? const {};
    return CatalogPage(
      products: ((data['products'] as List?) ?? const [])
          .map((p) => catalogProductToProductData((p as Map).cast<String, dynamic>()))
          .toList(),
      currentPage: (pagination['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (pagination['last_page'] as num?)?.toInt() ?? 1,
      total: (pagination['total'] as num?)?.toInt() ?? 0,
      children: ((data['children'] as List?) ?? const [])
          .map((c) => CatalogCategory.fromJson((c as Map).cast<String, dynamic>()))
          .toList(),
      anyWord: data['any_word'] == true,
    );
  }
}

/// Maps a catalogue product onto [ProductData], so the shared [ProductWidget] card (prices, cart,
/// wishlist, details) works unchanged. Prices follow the products table: regular price = MRP,
/// discount price = the customer price after discount, or 0 without a discount.
ProductData catalogProductToProductData(Map<String, dynamic> json) {
  final double mrp = (json['mrp'] as num?)?.toDouble() ?? 0;
  final double price = (json['price'] as num?)?.toDouble() ?? mrp;
  final category = (json['category'] as Map?)?.cast<String, dynamic>();

  return ProductData(
    id: json['id'] as int?,
    name: json['name'] as String?,
    code: json['code'] as String?,
    packageId: int.tryParse('${json['package_id']}'),
    regularPrice: mrp.toString(),
    maxRetailPrice: mrp.toString(),
    discountPrice: price < mrp ? price.toString() : '0',
    imageFullUrl: json['image'] as String?,
    deliveryCharge: '${json['delivery_charge'] ?? 0}',
    productCategoryId: category?['id'] as int?,
    productCategory: category == null
        ? null
        : ProductCategory(id: category['id'] as int?, name: category['name'] as String?),
    unit: json['unit'] == null ? null : Unit(name: json['unit'].toString()),
  );
}
