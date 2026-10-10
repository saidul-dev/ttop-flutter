import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/controllers/checkout_controller.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:provider/provider.dart';

class DeliveryChargeWidget extends StatefulWidget {
  final Function(String? selectedOption, int? charge) onSelectionChanged;

  const DeliveryChargeWidget({super.key, required this.onSelectionChanged});

  @override
  State<DeliveryChargeWidget> createState() => _DeliveryChargeWidgetState();
}

class _DeliveryChargeWidgetState extends State<DeliveryChargeWidget> {
  String? _selectedDeliveryOption;
  final Map<String, int> _deliveryCharges = {
    'ঢাকার ভিতরে': 70,
    'ঢাকার বাইরে': 150,
    'হ্যান্ড টু হ্যান্ড ডেলিভারি': 0,
  };

  @override
  Widget build(BuildContext context) {
    return Consumer<CheckoutController>(
      builder: (context, shippingProvider, _) {
        final currentSelection = shippingProvider.selectedDeliveryOption == 1
            ? 'ঢাকার ভিতরে'
            : shippingProvider.selectedDeliveryOption == 3
                ? 'হ্যান্ড টু হ্যান্ড ডেলিভারি'
                : 'ঢাকার বাইরে';

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).dividerColor.withOpacity(0.12),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.local_shipping_outlined,
                      size: 20,
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'ডেলিভারি চার্জ নির্বাচন করুন',
                      style: textBold.copyWith(
                        fontSize: 15,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ..._deliveryCharges.entries.map((entry) {
                  final isSelected = currentSelection == entry.key;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Theme.of(context).primaryColor.withOpacity(0.06)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? Theme.of(context).primaryColor.withOpacity(0.5)
                            : Theme.of(context).dividerColor.withOpacity(0.08),
                        width: isSelected ? 1.2 : 0.8,
                      ),
                    ),
                    child: RadioListTile<String>(
                      value: entry.key,
                      groupValue: currentSelection,
                      activeColor: Theme.of(context).primaryColor,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                      dense: true,
                      title: Text(
                        '${entry.key} (${entry.value} টাকা)',
                        style: isSelected
                            ? textBold.copyWith(
                                color: Theme.of(context).primaryColor,
                                fontSize: 14,
                              )
                            : titleRegular.copyWith(fontSize: 14),
                      ),
                      onChanged: (value) {
                        if (value == 'ঢাকার ভিতরে') {
                          setState(() {
                            _selectedDeliveryOption = value;
                            widget.onSelectionChanged(value, _deliveryCharges[value]);
                          });
                          shippingProvider.setSelectedDeliveryOption(1);
                        } else if (value == 'হ্যান্ড টু হ্যান্ড ডেলিভারি') {
                          setState(() {
                            _selectedDeliveryOption = value;
                            widget.onSelectionChanged(value, _deliveryCharges[value]);
                          });
                          shippingProvider.setSelectedDeliveryOption(3);
                        } else {
                          showCustomSnackBar('Coming Soon...', context, isError: false);
                        }
                      },
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        );
      },
    );
  }
}
