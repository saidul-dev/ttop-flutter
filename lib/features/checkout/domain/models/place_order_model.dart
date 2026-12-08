class PlaceOrderModel {
  String? address;
  String? phone;
  String? paymentMethod;
  List<int>? orderItemIds;
  List<int>? orderItemQuantities;
  double? deliveryCharge;
  String? deliveryArea; // inside_dhaka | outside_dhaka
  double? orderTotal;
  String? note;

  PlaceOrderModel({
    this.address,
    this.phone,
    this.paymentMethod,
    this.orderItemIds,
    this.orderItemQuantities,
    this.deliveryCharge,
    this.deliveryArea,
    this.orderTotal,
    this.note,
  });

  // Convert JSON to PlaceOrderModel
  PlaceOrderModel.fromJson(Map<String, dynamic> json) {
    address = json['address'];
    phone = json['phone'];
    paymentMethod = json['payment_method'];
    orderItemIds = List<int>.from(json['ordered_item_id'] ?? []);
    orderItemQuantities = List<int>.from(json['ordered_item_quantity'] ?? []);
    deliveryCharge = json['delivery_charge'];
    deliveryArea = json['delivery_area'];
    orderTotal = json['order_total'];
    note = json['note'];
  }

  // Convert PlaceOrderModel to JSON
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['address'] = address;
    data['phone'] = phone;
    data['payment_method'] = paymentMethod;
    data['ordered_item_id'] = orderItemIds;
    data['ordered_item_quantity'] = orderItemQuantities;
    data['delivery_charge'] = deliveryCharge;
    data['delivery_area'] = deliveryArea;
    data['order_total'] = orderTotal;
    data['note'] = note;
    return data;
  }
}
