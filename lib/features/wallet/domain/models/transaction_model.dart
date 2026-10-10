class TransactionPointsModel {
  String? status;
  int? statusCode;
  double? totalPoints;
  List<PointTransactions>? pointTransactions;

  TransactionPointsModel(
      {this.status, this.statusCode, this.pointTransactions, this.totalPoints});

  TransactionPointsModel.fromJson(Map<String, dynamic> json) {
    totalPoints = 0;
    status = json['status'];
    statusCode = json['statusCode'];
    if (json['pointTransactions'] != null) {
      pointTransactions = <PointTransactions>[];
      json['pointTransactions'].forEach((v) {
        PointTransactions pTrnasc = PointTransactions.fromJson(v);
        pointTransactions!.add(pTrnasc);
        totalPoints = totalPoints! + (double.tryParse(pTrnasc.points.toString()) ?? 0);
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['statusCode'] = this.statusCode;
    if (this.pointTransactions != null) {
      data['pointTransactions'] =
          this.pointTransactions!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class PointTransactions {
  int? id;
  int? pointTypeId;
  int? userId;
  String? points;
  String? redeemPoints;
  String? referenceType;
  String? referenceId;
  String? pointDescription;
  Null? redeemDescription;
  String? createdAt;
  String? updatedAt;

  PointTransactions(
      {this.id,
        this.pointTypeId,
        this.userId,
        this.points,
        this.redeemPoints,
        this.referenceType,
        this.referenceId,
        this.pointDescription,
        this.redeemDescription,
        this.createdAt,
        this.updatedAt});

  PointTransactions.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    pointTypeId = json['point_type_id'];
    userId = json['user_id'];
    points = json['points'];
    redeemPoints = json['redeem_points'];
    referenceType = json['reference_type'];
    referenceId = json['reference_id'];
    pointDescription = json['point_description'];
    redeemDescription = json['redeem_description'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['point_type_id'] = this.pointTypeId;
    data['user_id'] = this.userId;
    data['points'] = this.points;
    data['redeem_points'] = this.redeemPoints;
    data['reference_type'] = this.referenceType;
    data['reference_id'] = this.referenceId;
    data['point_description'] = this.pointDescription;
    data['redeem_description'] = this.redeemDescription;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}
