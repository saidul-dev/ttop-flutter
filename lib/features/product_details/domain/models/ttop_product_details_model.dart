import 'package:flutter_sixvalley_ecommerce/features/home/data/model/admin_product_model.dart';

class ProductDetails {
  String? status;
  int? statusCode;
  ProductData? productDetails;
  List<ProductData>? relatedProducts;

  ProductDetails(
    {this.status,
      this.statusCode,
      this.productDetails,
      this.relatedProducts
    }
  );

  ProductDetails.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statusCode = json['statusCode'];
    productDetails = json['productDetails'] != null
      ? ProductData.fromJson(json['productDetails']) : null;
    if (json['relatedProducts'] != null) {
      relatedProducts = <ProductData>[];
      json['relatedProducts'].forEach((v) {
        relatedProducts!.add(ProductData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['status'] = status;
    data['statusCode'] = statusCode;
    if (productDetails != null) {
      data['productDetails'] = productDetails!.toJson();
    }
    if (relatedProducts != null) {
      data['relatedProducts'] =
          relatedProducts!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

