class OrderResponseModel {
  String? status;
  int? statusCode;
  OrderData? data;

  OrderResponseModel({this.status, this.statusCode, this.data});

  OrderResponseModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statusCode = json['statusCode'];
    data = json['data'] != null ? OrderData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['statusCode'] = statusCode;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class OrderData {
  int? userId;
  String? phone;
  String? address;
  String? note;
  double? deliveryCharge;
  String? paymentMethod;
  String? discountCode;
  double? discount;
  double? orderTotal;
  String? updatedAt;
  String? createdAt;
  int? id;
  List<OrderedItem>? orderedItem;

  OrderData({
    this.userId,
    this.phone,
    this.address,
    this.note,
    this.deliveryCharge,
    this.paymentMethod,
    this.discountCode,
    this.discount,
    this.orderTotal,
    this.updatedAt,
    this.createdAt,
    this.id,
    this.orderedItem,
  });

  OrderData.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'];
    phone = json['phone'];
    address = json['address'];
    note = json['note'];
    deliveryCharge = json['delivery_charge'];
    paymentMethod = json['payment_method'];
    discountCode = json['discount_code'];
    discount = json['discount'];
    orderTotal = json['order_total'];
    updatedAt = json['updated_at'];
    createdAt = json['created_at'];
    id = json['id'];
    if (json['ordered_item'] != null) {
      orderedItem = (json['ordered_item'] as List)
          .map((item) => OrderedItem.fromJson(item))
          .toList();
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['user_id'] = userId;
    data['phone'] = phone;
    data['address'] = address;
    data['note'] = note;
    data['delivery_charge'] = deliveryCharge;
    data['payment_method'] = paymentMethod;
    data['discount_code'] = discountCode;
    data['discount'] = discount;
    data['order_total'] = orderTotal;
    data['updated_at'] = updatedAt;
    data['created_at'] = createdAt;
    data['id'] = id;
    if (orderedItem != null) {
      data['ordered_item'] = orderedItem!.map((item) => item.toJson()).toList();
    }
    return data;
  }
}

class OrderedItem {
  int? id;
  int? orderId;
  int? productId;
  int? quantity;
  double? unitPrice;
  double? unitDiscount;
  double? totalPrice;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;

  OrderedItem({
    this.id,
    this.orderId,
    this.productId,
    this.quantity,
    this.unitPrice,
    this.unitDiscount,
    this.totalPrice,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  OrderedItem.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    orderId = json['order_id'];
    productId = json['product_id'];
    quantity = json['quantity'];
    unitPrice = json['unit_price'];
    unitDiscount = json['unit_discount'];
    totalPrice = json['total_price'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['order_id'] = orderId;
    data['product_id'] = productId;
    data['quantity'] = quantity;
    data['unit_price'] = unitPrice;
    data['unit_discount'] = unitDiscount;
    data['total_price'] = totalPrice;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    return data;
  }
}
