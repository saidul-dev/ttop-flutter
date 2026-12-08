class TtopOrderDetailsModel {
  String? status;
  int? statusCode;
  Data? data;

  TtopOrderDetailsModel({this.status, this.statusCode, this.data});

  TtopOrderDetailsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statusCode = json['statusCode'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['statusCode'] = this.statusCode;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? id;
  int? userId;
  String? phone;
  String? address;
  String? note;
  String? paymentMethod;
  dynamic discountCode;
  double? discount;
  double? orderTotal;
  String? status;
  String? paymentStatus;
  int? deliveryCharge;
  dynamic deliveryTime;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;
  List<OrderedItem>? orderedItem;
  List<Null>? orderPayment;

  Data(
      {this.id,
        this.userId,
        this.phone,
        this.address,
        this.note,
        this.paymentMethod,
        this.discountCode,
        this.discount,
        this.orderTotal,
        this.status,
        this.paymentStatus,
        this.deliveryCharge,
        this.deliveryTime,
        this.createdAt,
        this.updatedAt,
        this.deletedAt,
        this.orderedItem,
        this.orderPayment});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = int.tryParse(json['user_id'].toString());
    phone = json['phone'];
    address = json['address'];
    note = json['note'];
    paymentMethod = json['payment_method'];
    discountCode = json['discount_code'];
    discount = double.tryParse(json['discount'].toString()); // sent as "0.00"
    orderTotal = double.tryParse(json['order_total'].toString());
    status = json['status'];
    paymentStatus = json['payment_status'];
    deliveryCharge = double.tryParse(json['delivery_charge'].toString())?.round(); // sent as "70.00"
    deliveryTime = json['delivery_time'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    if (json['ordered_item'] != null) {
      orderedItem = <OrderedItem>[];
      json['ordered_item'].forEach((v) {
        orderedItem!.add(new OrderedItem.fromJson(v));
      });
    }
    if (json['order_payment'] != null) {
      orderPayment = <Null>[];
      json['order_payment'].forEach((v) {
       // orderPayment!.add(new Null.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['user_id'] = this.userId;
    data['phone'] = this.phone;
    data['address'] = this.address;
    data['note'] = this.note;
    data['payment_method'] = this.paymentMethod;
    data['discount_code'] = this.discountCode;
    data['discount'] = this.discount;
    data['order_total'] = this.orderTotal;
    data['status'] = this.status;
    data['payment_status'] = this.paymentStatus;
    data['delivery_charge'] = this.deliveryCharge;
    data['delivery_time'] = this.deliveryTime;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['deleted_at'] = this.deletedAt;
    if (this.orderedItem != null) {
      data['ordered_item'] = this.orderedItem!.map((v) => v.toJson()).toList();
    }
    if (this.orderPayment != null) {
      // data['order_payment'] =
         // this.orderPayment!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class OrderedItem {
  int? id;
  int? orderId;
  int? productId;
  int? quantity;
  String? unitPrice;
  String? unitDiscount;
  String? totalPrice;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;
  Product? product;

  OrderedItem(
      {this.id,
        this.orderId,
        this.productId,
        this.quantity,
        this.unitPrice,
        this.unitDiscount,
        this.totalPrice,
        this.createdAt,
        this.updatedAt,
        this.deletedAt,
        this.product});

  OrderedItem.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    orderId = int.tryParse(json['order_id'].toString());
    productId = int.tryParse(json['product_id'].toString());
    quantity = int.tryParse(json['quantity'].toString());
    unitPrice = json['unit_price'];
    unitDiscount = json['unit_discount'];
    totalPrice = json['total_price'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    product =
    json['product'] != null ? new Product.fromJson(json['product']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['order_id'] = this.orderId;
    data['product_id'] = this.productId;
    data['quantity'] = this.quantity;
    data['unit_price'] = this.unitPrice;
    data['unit_discount'] = this.unitDiscount;
    data['total_price'] = this.totalPrice;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['deleted_at'] = this.deletedAt;
    if (this.product != null) {
      data['product'] = this.product!.toJson();
    }
    return data;
  }
}

class Product {
  int? id;
  String? name;
  int? productCategoryId;
  int? unitId;
  String? code;
  int? vendorId;
  dynamic businessCategoryId;
  dynamic packageId;
  String? regularPrice;
  String? discountPrice;
  String? maxRetailPrice;
  String? points;
  String? productDetails;
  String? image;
  dynamic deleveryTime;
  String? deliveryCharge;
  String? quantity;
  int? addedBy;
  String? createdAt;
  String? updatedAt;
  String? imageFullUrl;
  Unit? unit;

  Product(
      {this.id,
        this.name,
        this.productCategoryId,
        this.unitId,
        this.code,
        this.vendorId,
        this.businessCategoryId,
        this.packageId,
        this.regularPrice,
        this.discountPrice,
        this.maxRetailPrice,
        this.points,
        this.productDetails,
        this.image,
        this.deleveryTime,
        this.deliveryCharge,
        this.quantity,
        this.addedBy,
        this.createdAt,
        this.updatedAt,
        this.imageFullUrl,
        this.unit});

  Product.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    productCategoryId = int.tryParse(json['product_category_id'].toString());
    unitId = int.tryParse(json['unit_id'].toString());
    code = json['code'];
    vendorId = int.tryParse(json['vendor_id'].toString());
    businessCategoryId = json['business_category_id'];
    packageId = json['package_id'];
    regularPrice = json['regular_price'];
    discountPrice = json['discount_price'];
    maxRetailPrice = json['max_retail_price'];
    points = json['points'];
    productDetails = json['product_details'];
    image = json['image'];
    deleveryTime = json['delevery_time'];
    deliveryCharge = json['delivery_charge'];
    quantity = json['quantity'];
    addedBy = int.tryParse(json['added_by'].toString());
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    imageFullUrl = json['image_full_url'];
    unit = json['unit'] != null ? new Unit.fromJson(json['unit']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['product_category_id'] = this.productCategoryId;
    data['unit_id'] = this.unitId;
    data['code'] = this.code;
    data['vendor_id'] = this.vendorId;
    data['business_category_id'] = this.businessCategoryId;
    data['package_id'] = this.packageId;
    data['regular_price'] = this.regularPrice;
    data['discount_price'] = this.discountPrice;
    data['max_retail_price'] = this.maxRetailPrice;
    data['points'] = this.points;
    data['product_details'] = this.productDetails;
    data['image'] = this.image;
    data['delevery_time'] = this.deleveryTime;
    data['delivery_charge'] = this.deliveryCharge;
    data['quantity'] = this.quantity;
    data['added_by'] = this.addedBy;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['image_full_url'] = this.imageFullUrl;
    if (this.unit != null) {
      data['unit'] = this.unit!.toJson();
    }
    return data;
  }
}

class Unit {
  int? id;
  String? name;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;

  Unit({this.id, this.name, this.createdAt, this.updatedAt, this.deletedAt});

  Unit.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['deleted_at'] = this.deletedAt;
    return data;
  }
}
