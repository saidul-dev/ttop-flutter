class RegisterModel {
  String? fName;
  String? phone;
  String? password;
  String? confirmPassword;
  String? referalCode;

  RegisterModel({this.fName, this.phone, this.password,  this.confirmPassword, this.referalCode});

  RegisterModel.fromJson(Map<String, dynamic> json) {
    fName = json['name'];
    phone = json['phone'];
    password = json['password'];
    confirmPassword = json['password_confirmation'];
    referalCode = json['referral_code'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = fName;
    data['phone'] = phone;
    data['password'] = password;
    data['password_confirmation'] = confirmPassword;
    data['referral_code'] = referalCode;
    return data;
  }
}
