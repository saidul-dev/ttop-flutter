/// Models for the partner panel (merchant dealer, dealer, shop), parsed from /api/dealer/... (DealerPanelController).

double _d(dynamic v) => v == null ? 0 : (v is num ? v.toDouble() : double.tryParse(v.toString()) ?? 0);
int _i(dynamic v) => v == null ? 0 : (v is num ? v.toInt() : int.tryParse(v.toString()) ?? 0);
DateTime? _date(dynamic v) => v == null ? null : DateTime.tryParse(v.toString())?.toLocal();

class DealerRoles {
  static const merchantDealer = 'merchant_dealer';
  static const dealer = 'dealer';
  static const shop = 'shop';
  static const all = [merchantDealer, dealer, shop];

  static bool isPartner(String? role) => all.contains(role);
}

class DealerSummary {
  final String role;
  final bool approved;
  final String? businessName;
  final String? buysFrom;
  final bool canSell;
  final bool canManageShops;
  final bool canSeeNetwork;
  final int openPurchases;
  final int openSales;
  final int stockProducts;
  final int stockUnits;

  DealerSummary.fromJson(Map<String, dynamic> j)
      : role = j['role'] ?? '',
        approved = j['approved'] == true,
        businessName = j['business_name'],
        buysFrom = j['buys_from'],
        canSell = j['can_sell'] == true,
        canManageShops = j['can_manage_shops'] == true,
        canSeeNetwork = j['can_see_network'] == true,
        openPurchases = _i(j['open_purchases']),
        openSales = _i(j['open_sales']),
        stockProducts = _i(j['stock_products']),
        stockUnits = _i(j['stock_units']);
}

class DealerPerson {
  final int id;
  final String name;
  final String? phone;
  final String? role;
  final String? status;
  final String? businessName;
  final String? businessAddress;
  final int ordersCount;

  DealerPerson.fromJson(Map<String, dynamic> j)
      : id = _i(j['id']),
        name = j['name'] ?? '',
        phone = j['phone'],
        role = j['role'],
        status = j['status'],
        businessName = j['business_name'],
        businessAddress = j['business_address'],
        ordersCount = _i(j['orders_count']);

  bool get isActive => status == 'active';
  String get displayName => (businessName != null && businessName!.isNotEmpty) ? businessName! : name;
}

class DealerOrder {
  final int id;
  final String status;
  final String statusLabel;
  final bool shortClosed;
  final bool isBuyer;
  final bool isSeller;
  final DealerPerson? buyer;
  final String sellerName;
  final double orderTotal;
  final double billedTotal;
  final double totalPoints;
  final double billedPoints;
  final int itemsCount;
  final String? note;
  final DateTime? createdAt;
  final DateTime? deliveredAt;

  // details only
  final List<DealerOrderItem> items;
  final List<DealerHandover> deliveries;
  final List<DealerHandover> returns;
  final bool canCancel;
  final bool canDeliver;
  final bool canTakeBack;
  final bool following;

  DealerOrder.fromJson(Map<String, dynamic> j)
      : id = _i(j['id']),
        status = j['status'] ?? '',
        statusLabel = j['status_label'] ?? '',
        shortClosed = j['short_closed'] == true,
        isBuyer = j['is_buyer'] == true,
        isSeller = j['is_seller'] == true,
        buyer = j['buyer'] is Map ? DealerPerson.fromJson(Map<String, dynamic>.from(j['buyer'])) : null,
        sellerName = j['seller_name'] ?? '',
        orderTotal = _d(j['order_total']),
        billedTotal = _d(j['billed_total']),
        totalPoints = _d(j['total_points']),
        billedPoints = _d(j['billed_points']),
        itemsCount = _i(j['items_count']),
        note = j['note'],
        createdAt = _date(j['created_at']),
        deliveredAt = _date(j['delivered_at']),
        items = ((j['items'] as List?) ?? []).map((e) => DealerOrderItem.fromJson(Map<String, dynamic>.from(e))).toList(),
        deliveries = ((j['deliveries'] as List?) ?? []).map((e) => DealerHandover.fromJson(Map<String, dynamic>.from(e))).toList(),
        returns = ((j['returns'] as List?) ?? []).map((e) => DealerHandover.fromJson(Map<String, dynamic>.from(e))).toList(),
        canCancel = j['can']?['cancel'] == true,
        canDeliver = j['can']?['deliver'] == true,
        canTakeBack = j['can']?['take_back'] == true,
        following = j['following'] == true;

  bool get isOpen => status == 'pending' || status == 'partial';
}

class DealerOrderItem {
  final int id;
  final int productId;
  final String name;
  final String? code;
  final String unit;
  final String? image;
  final int quantity;
  final int delivered;
  final int returned;
  final int remaining;
  final int returnable;
  final double unitPrice;
  final double totalPrice;
  final double points;
  final int? sellerStock;
  final int buyerHolds;

  DealerOrderItem.fromJson(Map<String, dynamic> j)
      : id = _i(j['id']),
        productId = _i(j['product_id']),
        name = j['name'] ?? '',
        code = j['code'],
        unit = j['unit'] ?? '',
        image = j['image'],
        quantity = _i(j['quantity']),
        delivered = _i(j['delivered']),
        returned = _i(j['returned']),
        remaining = _i(j['remaining']),
        returnable = _i(j['returnable']),
        unitPrice = _d(j['unit_price']),
        totalPrice = _d(j['total_price']),
        points = _d(j['points']),
        sellerStock = j['seller_stock'] == null ? null : _i(j['seller_stock']),
        buyerHolds = _i(j['buyer_holds']);
}

/// A delivery (challan) or a return on an order.
class DealerHandover {
  final int id;
  final double amount;
  final double points;
  final String? by;
  final String? note;
  final DateTime? createdAt;
  final List<DealerHandoverLine> items;

  DealerHandover.fromJson(Map<String, dynamic> j)
      : id = _i(j['id']),
        amount = _d(j['amount']),
        points = _d(j['points']),
        by = j['delivered_by'] ?? j['received_by'],
        note = j['note'],
        createdAt = _date(j['created_at']),
        items = ((j['items'] as List?) ?? []).map((e) => DealerHandoverLine.fromJson(Map<String, dynamic>.from(e))).toList();
}

class DealerHandoverLine {
  final String name;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  DealerHandoverLine.fromJson(Map<String, dynamic> j)
      : name = j['name'] ?? '',
        quantity = _i(j['quantity']),
        unitPrice = _d(j['unit_price']),
        totalPrice = _d(j['total_price']);
}

class DealerPriceTier {
  final int min;
  final int? max;
  final double price;

  DealerPriceTier.fromJson(Map<String, dynamic> j)
      : min = _i(j['min']),
        max = j['max'] == null ? null : _i(j['max']),
        price = _d(j['price']);
}

/// A product in the wholesale catalogue, with what the seller has in stock.
class DealerProduct {
  final int id;
  final String name;
  final String? code;
  final String unit;
  final String? image;
  final String category;
  final double dealerPrice;
  final double points;
  final int available;
  final List<DealerPriceTier> tiers;

  DealerProduct.fromJson(Map<String, dynamic> j)
      : id = _i(j['id']),
        name = j['name'] ?? '',
        code = j['code'],
        unit = j['unit'] ?? '',
        image = j['image'],
        category = j['category'] ?? '',
        dealerPrice = _d(j['dealer_price']),
        points = _d(j['points']),
        available = _i(j['available']),
        tiers = ((j['tiers'] as List?) ?? []).map((e) => DealerPriceTier.fromJson(Map<String, dynamic>.from(e))).toList();

  /// Unit price at this quantity: the dealer price, or a cheaper quantity rate that covers it (as Product::dealerPriceFor).
  double priceFor(int quantity) {
    double price = dealerPrice;
    for (final t in tiers) {
      if (quantity >= t.min && (t.max == null || quantity <= t.max!) && t.price < price) {
        price = t.price;
      }
    }
    return price;
  }
}

class DealerStockItem {
  final int productId;
  final String name;
  final String? code;
  final String unit;
  final String? image;
  final int quantity;
  final double dealerPrice;
  final double points;

  DealerStockItem.fromJson(Map<String, dynamic> j)
      : productId = _i(j['product_id']),
        name = j['name'] ?? '',
        code = j['code'],
        unit = j['unit'] ?? '',
        image = j['image'],
        quantity = _i(j['quantity']),
        dealerPrice = _d(j['dealer_price']),
        points = _d(j['points']);
}

class DealerStock {
  final List<DealerStockItem> items;
  final int products;
  final int units;
  final double value;
  final double points;

  DealerStock.fromJson(Map<String, dynamic> j)
      : items = ((j['items'] as List?) ?? []).map((e) => DealerStockItem.fromJson(Map<String, dynamic>.from(e))).toList(),
        products = _i(j['totals']?['products']),
        units = _i(j['totals']?['units']),
        value = _d(j['totals']?['value']),
        points = _d(j['totals']?['points']);
}

class DealerTeam {
  final DealerPerson? above;
  final String? aboveLabel;
  final List<DealerPerson> below;
  final String? belowLabel;

  DealerTeam.fromJson(Map<String, dynamic> j)
      : above = j['above'] is Map ? DealerPerson.fromJson(Map<String, dynamic>.from(j['above'])) : null,
        aboveLabel = j['above_label'],
        below = ((j['below'] as List?) ?? []).map((e) => DealerPerson.fromJson(Map<String, dynamic>.from(e))).toList(),
        belowLabel = j['below_label'];
}

class DealerOrderPage {
  final List<DealerOrder> orders;
  final int currentPage;
  final int lastPage;
  final Map<String, int> counts;
  final String? buysFrom;

  DealerOrderPage.fromJson(Map<String, dynamic> j)
      : orders = ((j['orders'] as List?) ?? []).map((e) => DealerOrder.fromJson(Map<String, dynamic>.from(e))).toList(),
        currentPage = _i(j['current_page']),
        lastPage = _i(j['last_page']),
        counts = ((j['counts'] as Map?) ?? {}).map((k, v) => MapEntry(k.toString(), _i(v))),
        buysFrom = j['buys_from'];
}

class DealershipApplication {
  final String status; // pending | approved | rejected
  final String? package;
  final double amount;
  final String? paymentMethod;
  final String? transactionId;
  final String? note;
  final DateTime? createdAt;

  DealershipApplication.fromJson(Map<String, dynamic> j)
      : status = j['status'] ?? 'pending',
        package = j['package'],
        amount = _d(j['amount']),
        paymentMethod = j['payment_method'],
        transactionId = j['transaction_id'],
        note = j['note'],
        createdAt = _date(j['created_at']);
}

class DealershipStatus {
  final bool approved;
  final String role;
  final String? businessName;
  final String? merchantDealer;
  final DealershipApplication? application;
  final String? paymentInfo;
  final List<String> paymentMethods;

  DealershipStatus.fromJson(Map<String, dynamic> j)
      : approved = j['approved'] == true,
        role = j['role'] ?? '',
        businessName = j['business_name'],
        merchantDealer = j['merchant_dealer'],
        application = j['application'] is Map ? DealershipApplication.fromJson(Map<String, dynamic>.from(j['application'])) : null,
        paymentInfo = j['payment_info'],
        paymentMethods = ((j['payment_methods'] as List?) ?? []).map((e) => e.toString()).toList();
}
