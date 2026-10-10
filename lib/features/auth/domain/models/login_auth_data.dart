class LoginAuthData {
  String? status;
  String? tokenType;
  String? token;
  int? expiresIn;
  UserData? userData;

  LoginAuthData(
      {this.status, this.tokenType, this.token, this.expiresIn, this.userData});

  LoginAuthData.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    tokenType = json['token_type'];
    token = json['token'];
    expiresIn = json['expires_in'];
    userData = json['userData'] != null
        ? UserData.fromJson(json['userData'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['status'] = status;
    data['token_type'] = tokenType;
    data['token'] = token;
    data['expires_in'] = expiresIn;
    if (userData != null) {
      data['userData'] = userData!.toJson();
    }
    return data;
  }
}

class UserData {
  int? id;
  String? avatar;
  String? name;
  String? phone;
  String? email;
  // Null? emailVerifiedAt;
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
  //Null? deletedAt;

  UserData(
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
      //  this.deletedAt
      });

  UserData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    avatar = json['avatar'];
    name = json['name'];
    phone = json['phone'];
    email = json['email'] ?? '';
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
    // deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = id;
    data['avatar'] = avatar;
    data['name'] = name;
    data['phone'] = phone;
    data['email'] = email;
    // data['email_verified_at'] = emailVerifiedAt;
    data['verified'] = verified;
    data['role'] = role;
    data['status'] = status;
    data['payment_status'] = paymentStatus;
    data['referral_code'] = referralCode;
    data['sponsor_id'] = sponsorId;
    // data['package_id'] = packageId;
    // data['bkash'] = bkash;
    // data['nagad'] = nagad;
    // data['bank_name'] = bankName;
    // data['branch_name'] = branchName;
    // data['account_holder_name'] = accountHolderName;
    // data['account_number'] = accountNumber;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    // data['deleted_at'] = deletedAt;
    return data;
  }
}
