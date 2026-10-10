class ReferalChainModel {
  String? status;
  int? statusCode;
  Self? self;
  Self? parent;
  List<Self>? childs;

  ReferalChainModel(
      {this.status, this.statusCode, this.self, this.parent, this.childs});

  ReferalChainModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statusCode = json['statusCode'];
    self = json['self'] != null ? new Self.fromJson(json['self']) : null;
    parent = json['parent'] != null ? new Self.fromJson(json['parent']) : null;
    if (json['childs'] != null) {
      childs = <Self>[];
      json['childs'].forEach((v) {
        childs!.add(new Self.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['statusCode'] = this.statusCode;
    if (this.self != null) {
      data['self'] = this.self!.toJson();
    }
    if (this.parent != null) {
      data['parent'] = this.parent!.toJson();
    }
    if (this.childs != null) {
      data['childs'] = this.childs!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Self {
  int? id;
  String? avatar;
  String? name;
  String? phone;
  String? email;
  //Null? emailVerifiedAt;
  String? verified;
  String? role;
  String? status;
  String? paymentStatus;
  String? referralCode;
  int? sponsorId;
  // Null? packageId;
  // Null? bkash;
  // Null? nagad;
  // Null? bankName;
  // Null? branchName;
  // Null? accountHolderName;
  // Null? accountNumber;
  String? createdAt;
  String? updatedAt;
  // Null? deletedAt;

  Self(
      {this.id,
        this.avatar,
        this.name,
        this.phone,
        this.email,
        // this.emailVerifiedAt,
        this.verified,
        this.role,
        this.status,
        this.paymentStatus,
        this.referralCode,
        this.sponsorId,
        // this.packageId,
        // this.bkash,
        // this.nagad,
        // this.bankName,
        // this.branchName,
        // this.accountHolderName,
        // this.accountNumber,
        this.createdAt,
        this.updatedAt,
        // this.deletedAt
      });


  Self.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    avatar = json['avatar'];
    name = json['name'];
    phone = json['phone'];
    email = json['email'];
    // emailVerifiedAt = json['email_verified_at'];
    verified = json['verified'];
    role = json['role'];
    status = json['status'];
    paymentStatus = json['payment_status'];
    referralCode = json['referral_code'];
    sponsorId = json['sponsor_id'] != null ? json['sponsor_id'] : null;
    // packageId = json['package_id'];
    // bkash = json['bkash'];
    // nagad = json['nagad'];
    // bankName = json['bank_name'];
    // branchName = json['branch_name'];
    // accountHolderName = json['account_holder_name'];
    // accountNumber = json['account_number'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    //deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['avatar'] = this.avatar;
    data['name'] = this.name;
    data['phone'] = this.phone;
    data['email'] = this.email;
    // data['email_verified_at'] = this.emailVerifiedAt;
    data['verified'] = this.verified;
    data['role'] = this.role;
    data['status'] = this.status;
    data['payment_status'] = this.paymentStatus;
    data['referral_code'] = this.referralCode;
    data['sponsor_id'] = this.sponsorId;
    // data['package_id'] = this.packageId;
    // data['bkash'] = this.bkash;
    // data['nagad'] = this.nagad;
    // data['bank_name'] = this.bankName;
    // data['branch_name'] = this.branchName;
    // data['account_holder_name'] = this.accountHolderName;
    // data['account_number'] = this.accountNumber;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    //data['deleted_at'] = this.deletedAt;
    return data;
  }
}

class Childs {
  int? id;
  String? avatar;
  String? name;
  String? phone;
  Null? email;
  Null? emailVerifiedAt;
  String? verified;
  String? role;
  String? status;
  String? paymentStatus;
  String? referralCode;
  int? sponsorId;
  Null? packageId;
  Null? bkash;
  Null? nagad;
  Null? bankName;
  Null? branchName;
  Null? accountHolderName;
  Null? accountNumber;
  String? createdAt;
  String? updatedAt;
  Null? deletedAt;

  Childs(
      {this.id,
        this.avatar,
        this.name,
        this.phone,
        this.email,
        this.emailVerifiedAt,
        this.verified,
        this.role,
        this.status,
        this.paymentStatus,
        this.referralCode,
        this.sponsorId,
        this.packageId,
        this.bkash,
        this.nagad,
        this.bankName,
        this.branchName,
        this.accountHolderName,
        this.accountNumber,
        this.createdAt,
        this.updatedAt,
        this.deletedAt});

  Childs.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    avatar = json['avatar'];
    name = json['name'];
    phone = json['phone'];
    email = json['email'];
    emailVerifiedAt = json['email_verified_at'];
    verified = json['verified'];
    role = json['role'];
    status = json['status'];
    paymentStatus = json['payment_status'];
    referralCode = json['referral_code'];
    sponsorId = json['sponsor_id'];
    packageId = json['package_id'];
    bkash = json['bkash'];
    nagad = json['nagad'];
    bankName = json['bank_name'];
    branchName = json['branch_name'];
    accountHolderName = json['account_holder_name'];
    accountNumber = json['account_number'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['avatar'] = this.avatar;
    data['name'] = this.name;
    data['phone'] = this.phone;
    data['email'] = this.email;
    data['email_verified_at'] = this.emailVerifiedAt;
    data['verified'] = this.verified;
    data['role'] = this.role;
    data['status'] = this.status;
    data['payment_status'] = this.paymentStatus;
    data['referral_code'] = this.referralCode;
    data['sponsor_id'] = this.sponsorId;
    data['package_id'] = this.packageId;
    data['bkash'] = this.bkash;
    data['nagad'] = this.nagad;
    data['bank_name'] = this.bankName;
    data['branch_name'] = this.branchName;
    data['account_holder_name'] = this.accountHolderName;
    data['account_number'] = this.accountNumber;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['deleted_at'] = this.deletedAt;
    return data;
  }
}
