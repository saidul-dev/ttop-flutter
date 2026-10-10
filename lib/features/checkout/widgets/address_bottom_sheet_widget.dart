import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:provider/provider.dart';

class AddressDialogWidget extends StatefulWidget {
  final Function(String phone, String address) onSubmit;

  const AddressDialogWidget({super.key, required this.onSubmit});

  @override
  AddressDialogWidgetState createState() => AddressDialogWidgetState();
}

class AddressDialogWidgetState extends State<AddressDialogWidget> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    if(Provider.of<AuthController>(context, listen: false).userData != null) {
      _phoneController.text = Provider.of<AuthController>(context, listen: false).userData?.phone ?? '';
    }
    super.initState();
  }




  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'ঠিকানা যোগ করুন',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Phone field
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'ফোন',
                  hintText: 'আপনার ফোন নম্বর লিখুন',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'ফোন নম্বর দেওয়া আবশ্যক';
                  } else if (value.length != 11 || !RegExp(r'^[0-9]+$').hasMatch(value)) {
                    return 'ফোন নম্বর অবশ্যই ১১ সংখ্যার হতে হবে';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Address field
              TextFormField(
                controller: _addressController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'ঠিকানা',
                  hintText: 'আপনার ঠিকানা লিখুন',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'ঠিকানা দেওয়া আবশ্যক';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        // Cancel button
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('বাতিল'),
        ),
        // Submit button
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              final String phone = _phoneController.text.trim();
              final String address = _addressController.text.trim();
              widget.onSubmit(phone, address);
              Navigator.of(context).pop();
            }
          },
          child: const Text('জমা দিন'),
        ),
      ],
    );
  }
}
