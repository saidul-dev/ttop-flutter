class LoginModel {
  String? email;
  String? password;
  String? guestId;

  LoginModel({this.email, this.password, this.guestId});

  LoginModel.fromJson(Map<String, dynamic> json) {
    email = json['phone'];
    password = json['password'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['phone'] = email;
    data['password'] = password;
    return data;
  }
}
