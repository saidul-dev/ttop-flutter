class HomePageData {
  String? status;
  int? statusCode;
  List<Data>? data;

  HomePageData({this.status, this.statusCode, this.data});

  HomePageData.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statusCode = json['statusCode'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(new Data.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['statusCode'] = statusCode;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Data {
  String? title;
  String? categoryCode;
  String? viewType;
  List<Contents>? contents;

  Data({this.title, this.categoryCode, this.viewType, this.contents});

  Data.fromJson(Map<String, dynamic> json) {
    title = json['title'];
    categoryCode = json['categoryCode'];
    viewType = json['viewType'];
    if (json['contents'] != null) {
      contents = <Contents>[];
      json['contents'].forEach((v) {
        contents!.add(Contents.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['title'] = title;
    data['categoryCode'] = categoryCode;
    data['viewType'] = viewType;
    if (contents != null) {
      data['contents'] = contents!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Contents {
  int? id;
  String? name;
  String? position;
  String? image;
  int? order;
  String? createdAt;
  String? updatedAt;
  Null? deletedAt;
  String? title;
  String? url;
  String? icon;
  String? description;

  Contents(
      {this.id,
        this.name,
        this.position,
        this.image,
        this.order,
        this.createdAt,
        this.updatedAt,
        this.deletedAt,
        this.title,
        this.url,
        this.icon,
        this.description});

  Contents.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    position = json['position'];
    image = json['image'];
    order = int.tryParse(json['order'].toString()) ;
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    title = json['title'];
    url = json['url'];
    icon = json['icon'];
    description = json['description'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['position'] = position;
    data['image'] = image;
    data['order'] = order;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    data['title'] = title;
    data['url'] = url;
    data['icon'] = icon;
    data['description'] = description;
    return data;
  }
}