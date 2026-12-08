class AdminProductModel {
  String? status;
  int? statusCode;
  int? numberOfEntry;
  int? totalSum;
  Data? data;

  AdminProductModel(
      {this.status,
        this.statusCode,
        this.numberOfEntry,
        this.totalSum,
        this.data});

  AdminProductModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statusCode = json['statusCode'];
    numberOfEntry = json['numberOfEntry'];
    totalSum = json['totalSum'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['status'] = status;
    data['statusCode'] = statusCode;
    data['numberOfEntry'] = numberOfEntry;
    data['totalSum'] = totalSum;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? currentPage;
  List<ProductData>? productData;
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
        this.productData,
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
      productData = <ProductData>[];
      json['data'].forEach((v) {
        productData!.add(ProductData.fromJson(v));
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
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['current_page'] = currentPage;
    if (productData != null) {
      data['data'] = productData!.map((v) => v.toJson()).toList();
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

class ProductData {
  int? id;
  String? name;
  int? productCategoryId;
  int? packageId;
  int? unitId;
  String? code;
  int? vendorId;
  int? businessCategoryId;
  String? regularPrice;
  String? discountPrice;
  String? maxRetailPrice;
  String? productDetails;
  String? image;
  String? deleveryTime;
  String? deliveryCharge;
  String? quantity;
  int? addedBy;
  String? createdAt;
  String? updatedAt;
  String? imageFullUrl;
  ProductCategory? productCategory;
  Unit? unit;
  Package? package;


  ProductData(
      {this.id,
        this.name,
        this.productCategoryId,
        this.unitId,
        this.code,
        this.vendorId,
        this.businessCategoryId,
        this.regularPrice,
        this.discountPrice,
        this.maxRetailPrice,
        this.productDetails,
        this.image,
        this.deleveryTime,
        this.deliveryCharge,
        this.quantity,
        this.addedBy,
        this.createdAt,
        this.updatedAt,
        this.imageFullUrl,
        this.productCategory,
        this.unit,
        this.package,
        this.packageId
      });

  ProductData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    productCategoryId =  int.tryParse(json['product_category_id'].toString());
    unitId = int.tryParse(json['unit_id'].toString());
    code = json['code'];
    vendorId = int.tryParse(json['vendor_id'].toString());
    businessCategoryId = int.tryParse(json['business_category_id'].toString());
    regularPrice = json['regular_price'];
    discountPrice = json['discount_price'];
    maxRetailPrice = json['max_retail_price'];
    productDetails = json['product_details'];
    image = json['image'];
    deleveryTime = json['delevery_time'];
    deliveryCharge = json['delivery_charge'];
    quantity = json['quantity'];
    addedBy = int.tryParse(json['added_by'].toString());
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    imageFullUrl = json['image_full_url'];
    productCategory = json['product_category'] != null
        ? ProductCategory.fromJson(json['product_category'])
        : null;
    unit = json['unit'] != null ? Unit.fromJson(json['unit']) : null;
    package = json['package'] != null ? new Package.fromJson(json['package']) : null;
    packageId = json['package_id'] != null ?  int.tryParse(json['package_id'].toString()) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = id;
    data['name'] = name;
    data['product_category_id'] = productCategoryId;
    data['unit_id'] = unitId;
    data['code'] = code;
    data['vendor_id'] = vendorId;
    data['business_category_id'] = businessCategoryId;
    data['regular_price'] = regularPrice;
    data['discount_price'] = discountPrice;
    data['max_retail_price'] = maxRetailPrice;
    data['product_details'] = productDetails;
    data['image'] = image;
    data['delevery_time'] = deleveryTime;
    data['delivery_charge'] = deliveryCharge;
    data['quantity'] = quantity;
    data['added_by'] = addedBy;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['image_full_url'] = imageFullUrl;
    if (productCategory != null) {
      data['product_category'] = productCategory!.toJson();
    }
    if (unit != null) {
      data['unit'] = unit!.toJson();
    }
    if (this.package != null) {
      data['package'] = this.package!.toJson();
    }
    return data;
  }
}

class ProductCategory {
  int? id;
  String? name;
  dynamic parentId;
  String? image;
  String? createdAt;
  String? updatedAt;
  String? imageFullUrl;

  ProductCategory(
      {this.id,
        this.name,
        this.parentId,
        this.image,
        this.createdAt,
        this.updatedAt,
        this.imageFullUrl});

  ProductCategory.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    // parentId = json['parent_id'];
    image = json['image'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    imageFullUrl = json['image_full_url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = id;
    data['name'] = name;
    data['parent_id'] = parentId;
    data['image'] = image;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['image_full_url'] = imageFullUrl;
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
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = id;
    data['name'] = name;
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
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['url'] = url;
    data['label'] = label;
    data['active'] = active;
    return data;
  }
}


class Package {
  int? id;
  String? title;
  int? price;
  int? maxEarnPerDay;
  dynamic createdAt;
  dynamic updatedAt;
  dynamic deletedAt;

  Package(
      {this.id,
        this.title,
        this.price,
        this.maxEarnPerDay,
        this.createdAt,
        this.updatedAt,
        this.deletedAt});

  Package.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    price = int.tryParse(json['price'].toString());
    maxEarnPerDay = int.tryParse(json['max_earn_per_day'].toString());
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['title'] = this.title;
    data['price'] = this.price;
    data['max_earn_per_day'] = this.maxEarnPerDay;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['deleted_at'] = this.deletedAt;
    return data;
  }
}