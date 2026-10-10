import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_button_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_address/controllers/local_address_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_address/screens/add_address_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_address/screens/local_address_list_screen.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:provider/provider.dart';

class LocalAddressBottomSheetWidget extends StatelessWidget {
  final Function(String phone, String address) onSelect;

  const LocalAddressBottomSheetWidget({super.key, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeDefault,
        vertical: Dimensions.paddingSizeLarge,
      ),
      child: Consumer<LocalAddressController>(
        builder: (context, controller, child) {
          final addresses = controller.addresses;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).disabledColor.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Title Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'সংরক্ষিত ঠিকানা নির্বাচন করুন',
                    style: textBold.copyWith(
                      fontSize: Dimensions.fontSizeLarge,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LocalAddressListScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.settings, size: 18),
                    label: const Text('পরিচালনা'),
                  ),
                ],
              ),
              const Divider(height: 20),

              // Address List
              if (addresses.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
                  child: Center(
                    child: Text(
                      'কোনো সংরক্ষিত ঠিকানা পাওয়া যায়নি',
                      style: textRegular.copyWith(color: Theme.of(context).hintColor),
                    ),
                  ),
                )
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: addresses.length,
                    itemBuilder: (context, index) {
                      final item = addresses[index];
                      final isSelected = controller.selectedAddressId == item.id ||
                          (controller.selectedAddressId == null && index == 0);

                      return InkWell(
                        onTap: () {
                          controller.selectAddress(item);
                          onSelect(item.phone, item.address);
                          Navigator.pop(context);
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? Theme.of(context).primaryColor
                                  : Theme.of(context).dividerColor.withOpacity(0.2),
                              width: isSelected ? 2 : 1,
                            ),
                            color: isSelected
                                ? Theme.of(context).primaryColor.withOpacity(0.05)
                                : Theme.of(context).cardColor,
                          ),
                          child: Row(
                            children: [
                              Radio<String>(
                                value: item.id,
                                groupValue: controller.selectedAddress?.id,
                                activeColor: Theme.of(context).primaryColor,
                                onChanged: (val) {
                                  controller.selectAddress(item);
                                  onSelect(item.phone, item.address);
                                  Navigator.pop(context);
                                },
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          item.addressType ?? 'বাসা',
                                          style: textBold.copyWith(
                                            fontSize: Dimensions.fontSizeDefault,
                                            color: Theme.of(context).primaryColor,
                                          ),
                                        ),
                                        if (item.contactPersonName != null &&
                                            item.contactPersonName!.isNotEmpty) ...[
                                          const SizedBox(width: 8),
                                          Text(
                                            '(${item.contactPersonName})',
                                            style: textRegular.copyWith(
                                              fontSize: Dimensions.fontSizeSmall,
                                              color: Theme.of(context).hintColor,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'ফোন: ${item.phone}',
                                      style: textRegular.copyWith(
                                        fontSize: Dimensions.fontSizeSmall,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.address,
                                      style: textRegular.copyWith(
                                        fontSize: Dimensions.fontSizeSmall,
                                        color: Theme.of(context).hintColor,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

              const SizedBox(height: Dimensions.paddingSizeDefault),

              // Add New Address Button
              CustomButton(
                buttonText: '+ নতুন ঠিকানা যোগ করুন',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddAddressScreen(),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
