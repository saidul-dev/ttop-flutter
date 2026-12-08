import 'package:flutter_sixvalley_ecommerce/features/home/data/model/admin_product_model.dart';

/// A product's price, by the website's rule (Product::selling_price on the backend): everyone, guest or
/// member, pays the MRP less the discount when there is one. The API sends regular_price = MRP and
/// discount_price = the price after the discount (0 when there is none).
class ProductPrice {
  /// Maximum retail price (সর্বোচ্চ খুচরা মূল্য).
  final double mrp;

  /// What the customer pays for one piece.
  final double selling;

  const ProductPrice({required this.mrp, required this.selling});

  factory ProductPrice.of(ProductData? product) {
    final double mrp = _parse(product?.maxRetailPrice) > 0
        ? _parse(product?.maxRetailPrice)
        : _parse(product?.regularPrice);
    final double discounted = _parse(product?.discountPrice);
    final double selling = discounted > 0 && (mrp <= 0 || discounted < mrp) ? discounted : mrp;
    return ProductPrice(mrp: mrp, selling: selling);
  }

  bool get hasDiscount => mrp > 0 && selling < mrp;

  /// Whole percent off the MRP, for "-10%" / "10% ছাড়"; null without a discount.
  int? get discountPercent => hasDiscount ? ((mrp - selling) / mrp * 100).round() : null;

  static double _parse(String? value) => double.tryParse(value ?? '') ?? 0;
}
