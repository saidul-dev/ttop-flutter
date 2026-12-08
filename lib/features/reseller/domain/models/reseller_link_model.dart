/// One of the reseller's links for a product: a customer opening [url] buys at [price].
class ResellerLink {
  final int id;
  final String code;
  final String url;
  final double price;
  final String? label;
  final int visits;
  final int ordersCount;

  /// What the reseller earns per piece: price - dealer price.
  final double profit;

  const ResellerLink({
    required this.id,
    required this.code,
    required this.url,
    required this.price,
    this.label,
    required this.visits,
    required this.ordersCount,
    required this.profit,
  });

  factory ResellerLink.fromJson(Map<String, dynamic> json) => ResellerLink(
        id: _int(json['id']),
        code: '${json['code'] ?? ''}',
        url: '${json['url'] ?? ''}',
        price: _double(json['price']),
        label: (json['label'] as String?)?.trim().isEmpty ?? true ? null : json['label'] as String,
        visits: _int(json['visits']),
        ordersCount: _int(json['orders_count']),
        profit: _double(json['profit']),
      );
}

/// Whether the user may sell a product as a reseller and, when they may, its price range and their links.
/// Backend: GET /api/reseller/products/{id}/links (Api\ResellerLinkController).
class ResellerProductLinks {
  final bool canSell;

  /// The lowest price a link may have (পাইকারি দাম).
  final double dealerPrice;

  /// The highest price a link may have.
  final double mrp;

  /// The product's own price (MRP less the discount); the price field starts at it.
  final double sellingPrice;
  final List<ResellerLink> links;

  const ResellerProductLinks({
    required this.canSell,
    this.dealerPrice = 0,
    this.mrp = 0,
    this.sellingPrice = 0,
    this.links = const [],
  });

  factory ResellerProductLinks.fromJson(Map<String, dynamic> json) => ResellerProductLinks(
        canSell: json['can_sell'] == true,
        dealerPrice: _double(json['dealer_price']),
        mrp: _double(json['mrp']),
        sellingPrice: _double(json['selling_price']),
        links: (json['links'] as List? ?? [])
            .whereType<Map>()
            .map((e) => ResellerLink.fromJson(e.cast<String, dynamic>()))
            .toList(),
      );
}

double _double(dynamic v) => v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _int(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
