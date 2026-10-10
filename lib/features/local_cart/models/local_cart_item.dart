import 'dart:convert';

class LocalCartItem {
  final int productId;
  final String name;
  final String imageUrl;
  final double unitPrice;
  int quantity;

  LocalCartItem({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.unitPrice,
    this.quantity = 1,
  });

  double get totalPrice => unitPrice * quantity;

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'name': name,
        'imageUrl': imageUrl,
        'unitPrice': unitPrice,
        'quantity': quantity,
      };

  factory LocalCartItem.fromJson(Map<String, dynamic> json) => LocalCartItem(
        productId: json['productId'],
        name: json['name'] ?? '',
        imageUrl: json['imageUrl'] ?? '',
        unitPrice: (json['unitPrice'] as num).toDouble(),
        quantity: json['quantity'] ?? 1,
      );

  static String encodeList(List<LocalCartItem> items) =>
      jsonEncode(items.map((e) => e.toJson()).toList());

  static List<LocalCartItem> decodeList(String source) =>
      (jsonDecode(source) as List)
          .map((e) => LocalCartItem.fromJson(e))
          .toList();
}
