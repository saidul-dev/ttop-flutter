class OrderListModel {
  String? status;
  int? statusCode;
  int? numberOfEntry;
  Data? data;

  OrderListModel(
    {this.status,
      this.statusCode,
      this.numberOfEntry,
      this.data});

  OrderListModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statusCode = json['statusCode'];
    numberOfEntry = json['numberOfEntry'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['statusCode'] = statusCode;
    data['numberOfEntry'] = numberOfEntry;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? currentPage;
  List<OrderData>? orderData;
  String? firstPageUrl;
  int? from;
  int? lastPage;
  String? lastPageUrl;
  List<Links>? links;
  String? path;
  int? perPage;
  int? to;
  int? total;

  Data(
      {this.currentPage,
        this.orderData,
        this.firstPageUrl,
        this.from,
        this.lastPage,
        this.lastPageUrl,
        this.links,
        this.path,
        this.perPage,
        this.to,
        this.total});

  Data.fromJson(Map<String, dynamic> json) {
    currentPage = json['current_page'];
    if (json['data'] != null) {
      orderData = <OrderData>[];
      json['data'].forEach((v) {
        orderData!.add(OrderData.fromJson(v));
      });
    }
    firstPageUrl = json['first_page_url'];
    from = json['from'];
    lastPage = json['last_page'];
    lastPageUrl = json['last_page_url'];
    if (json['links'] != null) {
      links = <Links>[];
      json['links'].forEach((v) {
        links!.add(Links.fromJson(v));
      });
    }
    path = json['path'];
    perPage = json['per_page'];
    to = json['to'];
    total = json['total'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['current_page'] = currentPage;
    if (orderData != null) {
      data['data'] = orderData!.map((v) => v.toJson()).toList();
    }
    data['first_page_url'] = firstPageUrl;
    data['from'] = from;
    data['last_page'] = lastPage;
    data['last_page_url'] = lastPageUrl;
    if (links != null) {
      data['links'] = links!.map((v) => v.toJson()).toList();
    }
    data['path'] = path;
    data['per_page'] = perPage;
    data['to'] = to;
    data['total'] = total;
    return data;
  }
}

class OrderData {
  int? id;
  int? userId;
  String? phone;
  String? address;
  String? note;
  String? paymentMethod;
  String? discountCode;
  double? discount;
  double? orderTotal;
  String? status;
  String? paymentStatus;
  int? deliveryCharge;
  dynamic deliveryTime;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;

  OrderData(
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
        this.deletedAt});

  OrderData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = int.tryParse(json['user_id'].toString());
    phone = json['phone'];
    address = json['address'];
    note = json['note'];
    paymentMethod = json['payment_method'];
    discountCode = json['discount_code']?.toString();
    discount = double.tryParse(json['discount'].toString()); // sent as "0.00"
    orderTotal =  double.tryParse(json['order_total'].toString());
    status = json['status'];
    paymentStatus = json['payment_status'];
    deliveryCharge = double.tryParse(json['delivery_charge'].toString())?.round(); // sent as "70.00"
    deliveryTime = json['delivery_time'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['user_id'] = userId;
    data['phone'] = phone;
    data['address'] = address;
    data['note'] = note;
    data['payment_method'] = paymentMethod;
    data['discount_code'] = discountCode;
    data['discount'] = discount;
    data['order_total'] = orderTotal;
    data['status'] = status;
    data['payment_status'] = paymentStatus;
    data['delivery_charge'] = deliveryCharge;
    data['delivery_time'] = deliveryTime;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    return data;
  }
}

class Links {
  String? url;
  String? label;
  bool? active;

  Links({this.url, this.label, this.active});

  Links.fromJson(Map<String, dynamic> json) {
    url = json['url'];
    label = json['label'];
    active = json['active'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['url'] = url;
    data['label'] = label;
    data['active'] = active;
    return data;
  }
}
