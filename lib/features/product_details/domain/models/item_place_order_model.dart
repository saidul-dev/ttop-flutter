class ItemPlaceOrderModel {
  double? price;
  int? quantity;
  int? itemId;
  bool? isPackage;

  ItemPlaceOrderModel({this.price, this.quantity, this.itemId, this.isPackage});

  ItemPlaceOrderModel.fromJson(Map<String, dynamic> json) {
    price = json['price'];
    quantity = json['quantity'];
    itemId = json['itemId'];
    isPackage = json['is_package'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['price'] = price;
    data['quantity'] = quantity;
    data['itemId'] = itemId;
    data['is_package'] = isPackage;
    return data;
  }
}
