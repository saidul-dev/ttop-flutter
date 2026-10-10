import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_button_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_address/controllers/local_address_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_address/models/local_address_model.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:provider/provider.dart';

class AddAddressScreen extends StatefulWidget {
  final LocalAddressModel? addressToEdit;

  const AddAddressScreen({super.key, this.addressToEdit});

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;

  String _selectedType = 'বাসা';
  bool _isDefault = false;

  final List<String> _addressTypes = ['বাসা', 'অফিস', 'অন্যান্য'];

  @override
  void initState() {
    super.initState();
    final edit = widget.addressToEdit;
    final authUserPhone = Provider.of<AuthController>(context, listen: false).userData?.phone ?? '';

    _nameController = TextEditingController(text: edit?.contactPersonName ?? '');
    _phoneController = TextEditingController(text: edit?.phone ?? authUserPhone);
    _addressController = TextEditingController(text: edit?.address ?? '');
    if (edit != null) {
      _selectedType = edit.addressType ?? 'বাসা';
      _isDefault = edit.isDefault;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _saveAddress() {
    if (_formKey.currentState?.validate() ?? false) {
      final name = _nameController.text.trim();
      final phone = _phoneController.text.trim();
      final address = _addressController.text.trim();

      final controller = Provider.of<LocalAddressController>(context, listen: false);

      if (widget.addressToEdit != null) {
        final updated = widget.addressToEdit!.copyWith(
          contactPersonName: name.isNotEmpty ? name : null,
          phone: phone,
          address: address,
          addressType: _selectedType,
          isDefault: _isDefault,
        );
        controller.updateAddress(updated);
        showCustomSnackBar('ঠিকানা আপডেট করা হয়েছে', context, isError: false);
        Navigator.pop(context, updated);
      } else {
        final newAddress = LocalAddressModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          contactPersonName: name.isNotEmpty ? name : null,
          phone: phone,
          address: address,
          addressType: _selectedType,
          isDefault: _isDefault,
        );
        controller.addAddress(newAddress);
        showCustomSnackBar('নতুন ঠিকানা যুক্ত করা হয়েছে', context, isError: false);
        Navigator.pop(context, newAddress);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditMode = widget.addressToEdit != null;

    return Scaffold(
      appBar: CustomAppBar(
        title: isEditMode ? 'ঠিকানা এডিট করুন' : 'নতুন ঠিকানা যোগ করুন',
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Address Type Header
                      Text(
                        'ঠিকানার ধরণ',
                        style: textMedium.copyWith(
                          fontSize: Dimensions.fontSizeLarge,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: _addressTypes.map((type) {
                          final isSelected = _selectedType == type;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(
                                type,
                                style: textRegular.copyWith(
                                  color: isSelected
                                      ? Colors.white
                                      : Theme.of(context).textTheme.bodyLarge?.color,
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: Theme.of(context).primaryColor,
                              backgroundColor: Theme.of(context).cardColor,
                              onSelected: (selected) {
                                if (selected) {
                                  setState(() => _selectedType = type);
                                }
                              },
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeLarge),

                      // Name Field (Optional)
                      Text(
                        'নাম (ঐচ্ছিক)',
                        style: textMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          hintText: 'আপনার নাম লিখুন',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),

                      // Phone Field (Required)
                      Text(
                        'ফোন নম্বর *',
                        style: textMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          hintText: '১১ সংখ্যার ফোন নম্বর দিন',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          prefixIcon: const Icon(Icons.phone_android_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'ফোন নম্বর দেওয়া আবশ্যক';
                          } else if (value.trim().length != 11 || !RegExp(r'^[0-9]+$').hasMatch(value.trim())) {
                            return 'ফোন নম্বর অবশ্যই ১১ সংখ্যার হতে হবে';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),

                      // Address Field (Required)
                      Text(
                        'সম্পূর্ণ ঠিকানা *',
                        style: textMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _addressController,
                        maxLines: 3,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          hintText: 'বাসা/রোড/এলাকা বিবরণ দিন',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          prefixIcon: const Icon(Icons.location_on_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'ঠিকানা দেওয়া আবশ্যক';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),

                      // Default Checkbox
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'ডিফল্ট ঠিকানা হিসেবে সংরক্ষণ করুন',
                          style: textRegular.copyWith(fontSize: Dimensions.fontSizeDefault),
                        ),
                        value: _isDefault,
                        activeColor: Theme.of(context).primaryColor,
                        onChanged: (val) {
                          setState(() => _isDefault = val ?? false);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              child: CustomButton(
                onTap: _saveAddress,
                buttonText: isEditMode ? 'আপডেট করুন' : 'সংরক্ষণ করুন',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
