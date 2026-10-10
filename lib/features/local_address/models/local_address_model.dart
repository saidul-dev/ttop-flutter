import 'dart:convert';

class LocalAddressModel {
  final String id;
  final String? contactPersonName;
  final String phone;
  final String address;
  final String? addressType; // e.g., 'Home', 'Office', 'Other' / 'বাসা', 'অফিস', 'অন্যান্য'
  final bool isDefault;

  LocalAddressModel({
    required this.id,
    this.contactPersonName,
    required this.phone,
    required this.address,
    this.addressType = 'বাসা',
    this.isDefault = false,
  });

  LocalAddressModel copyWith({
    String? id,
    String? contactPersonName,
    String? phone,
    String? address,
    String? addressType,
    bool? isDefault,
  }) {
    return LocalAddressModel(
      id: id ?? this.id,
      contactPersonName: contactPersonName ?? this.contactPersonName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      addressType: addressType ?? this.addressType,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'contactPersonName': contactPersonName,
        'phone': phone,
        'address': address,
        'addressType': addressType,
        'isDefault': isDefault,
      };

  factory LocalAddressModel.fromJson(Map<String, dynamic> json) => LocalAddressModel(
        id: json['id'] ?? '',
        contactPersonName: json['contactPersonName'],
        phone: json['phone'] ?? '',
        address: json['address'] ?? '',
        addressType: json['addressType'] ?? 'বাসা',
        isDefault: json['isDefault'] ?? false,
      );

  static String encodeList(List<LocalAddressModel> items) =>
      jsonEncode(items.map((e) => e.toJson()).toList());

  static List<LocalAddressModel> decodeList(String source) =>
      (jsonDecode(source) as List)
          .map((e) => LocalAddressModel.fromJson(e))
          .toList();
}
