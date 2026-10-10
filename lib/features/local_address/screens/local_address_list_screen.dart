import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_address/controllers/local_address_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_address/models/local_address_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_address/screens/add_address_screen.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:provider/provider.dart';

class LocalAddressListScreen extends StatelessWidget {
  final bool isSelectable;

  const LocalAddressListScreen({super.key, this.isSelectable = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'সংরক্ষিত ঠিকানা',
      ),
      body: Consumer<LocalAddressController>(
        builder: (context, controller, child) {
          if (controller.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeExtraLarge),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.location_off_outlined,
                      size: 80,
                      color: Theme.of(context).disabledColor,
                    ),
                    const SizedBox(height: Dimensions.paddingSizeLarge),
                    Text(
                      'কোন ঠিকানা সংরক্ষিত নেই',
                      style: textBold.copyWith(
                        fontSize: Dimensions.fontSizeLarge,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                    Text(
                      'আপনার কোনো স্থায়ী ঠিকানা যোগ করা নেই। নিচের + বাটনে চাপ দিয়ে নতুন ঠিকানা যোগ করুন।',
                      textAlign: TextAlign.center,
                      style: textRegular.copyWith(
                        color: Theme.of(context).hintColor,
                        fontSize: Dimensions.fontSizeDefault,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final selectedId = controller.selectedAddressId;

          return ListView.builder(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            itemCount: controller.addresses.length,
            itemBuilder: (context, index) {
              final item = controller.addresses[index];
              final isSelected = selectedId == item.id;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isSelected
                        ? Theme.of(context).primaryColor
                        : Theme.of(context).dividerColor.withOpacity(0.2),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    controller.selectAddress(item);
                    if (isSelectable) {
                      Navigator.pop(context, item);
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                item.addressType ?? 'বাসা',
                                style: textBold.copyWith(
                                  color: Theme.of(context).primaryColor,
                                  fontSize: Dimensions.fontSizeSmall,
                                ),
                              ),
                            ),
                            if (item.isDefault) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'ডিফল্ট',
                                  style: textMedium.copyWith(
                                    color: Colors.green[800],
                                    fontSize: Dimensions.fontSizeExtraSmall,
                                  ),
                                ),
                              ),
                            ],
                            const Spacer(),
                            // Edit button
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              color: Theme.of(context).primaryColor,
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AddAddressScreen(addressToEdit: item),
                                  ),
                                );
                              },
                            ),
                            // Delete button
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 20),
                              color: Theme.of(context).colorScheme.error,
                              onPressed: () {
                                _confirmDelete(context, controller, item);
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (item.contactPersonName != null && item.contactPersonName!.isNotEmpty) ...[
                          Row(
                            children: [
                              Icon(Icons.person, size: 16, color: Theme.of(context).hintColor),
                              const SizedBox(width: 6),
                              Text(
                                item.contactPersonName!,
                                style: textMedium.copyWith(
                                  fontSize: Dimensions.fontSizeDefault,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                        ],
                        Row(
                          children: [
                            Icon(Icons.phone, size: 16, color: Theme.of(context).hintColor),
                            const SizedBox(width: 6),
                            Text(
                              item.phone,
                              style: textRegular.copyWith(
                                fontSize: Dimensions.fontSizeDefault,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.location_on, size: 16, color: Theme.of(context).hintColor),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                item.address,
                                style: textRegular.copyWith(
                                  fontSize: Dimensions.fontSizeDefault,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).primaryColor,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddAddressScreen(),
            ),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _confirmDelete(BuildContext context, LocalAddressController controller, LocalAddressModel item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ঠিকানা মুছে ফেলুন'),
        content: const Text('আপনি কি নিশ্চিত যে এই ঠিকানাটি মুছে ফেলতে চান?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('বাতিল'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              controller.removeAddress(item.id);
              Navigator.pop(ctx);
              showCustomSnackBar('ঠিকানা সফলভাবে মুছে ফেলা হয়েছে', context, isError: false);
            },
            child: const Text('মুছে ফেলুন', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
