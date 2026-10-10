import 'dart:convert';
import 'package:flutter_sixvalley_ecommerce/features/home/data/model/admin_product_model.dart';

class LocalWishlistItem {
  final int productId;
  final String name;
  final String imageUrl;
  final double unitPrice;
  final String? regularPrice;
  final String? maxRetailPrice;
  final String? discountPrice;
  final int? packageId;
  final ProductData? productData;

  LocalWishlistItem({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.unitPrice,
    this.regularPrice,
    this.maxRetailPrice,
    this.discountPrice,
    this.packageId,
    this.productData,
  });

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'name': name,
        'imageUrl': imageUrl,
        'unitPrice': unitPrice,
        'regularPrice': regularPrice,
        'maxRetailPrice': maxRetailPrice,
        'discountPrice': discountPrice,
        'packageId': packageId,
        if (productData != null) 'productData': productData!.toJson(),
      };

  factory LocalWishlistItem.fromJson(Map<String, dynamic> json) => LocalWishlistItem(
        productId: json['productId'],
        name: json['name'] ?? '',
        imageUrl: json['imageUrl'] ?? '',
        unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
        regularPrice: json['regularPrice'],
        maxRetailPrice: json['maxRetailPrice'],
        discountPrice: json['discountPrice'],
        packageId: json['packageId'],
        productData: json['productData'] != null
            ? ProductData.fromJson(json['productData'])
            : null,
      );

  static String encodeList(List<LocalWishlistItem> items) =>
      jsonEncode(items.map((e) => e.toJson()).toList());

  static List<LocalWishlistItem> decodeList(String source) =>
      (jsonDecode(source) as List)
          .map((e) => LocalWishlistItem.fromJson(e))
          .toList();
}
