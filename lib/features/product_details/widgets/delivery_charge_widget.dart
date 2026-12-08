import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/controllers/checkout_controller.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:provider/provider.dart';

/// Checkout's delivery area: inside or outside Dhaka, each with its global charge.
class DeliveryChargeWidget extends StatelessWidget {
  const DeliveryChargeWidget({super.key});

  static const List<(int option, String name, double charge)> _areas = [
    (1, 'ঢাকার ভিতরে', CheckoutController.insideDhakaCharge),
    (2, 'ঢাকার বাইরে', CheckoutController.outsideDhakaCharge),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<CheckoutController>(
      builder: (context, checkout, _) {
        final int current = checkout.isOutsideDhaka ? 2 : 1;
        final Color primary = Theme.of(context).primaryColor;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Theme.of(context).dividerColor.withOpacity(0.12), width: 1),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2)),
            ],
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(Icons.local_shipping_outlined, size: 20, color: primary),
                const SizedBox(width: 8),
                Text(
                  'ডেলিভারি এলাকা',
                  style: textBold.copyWith(fontSize: 15, color: Theme.of(context).textTheme.bodyLarge?.color),
                ),
              ]),
              const SizedBox(height: 10),
              for (final area in _areas)
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  decoration: BoxDecoration(
                    color: current == area.$1 ? primary.withOpacity(0.06) : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: current == area.$1
                          ? primary.withOpacity(0.5)
                          : Theme.of(context).dividerColor.withOpacity(0.08),
                      width: current == area.$1 ? 1.2 : 0.8,
                    ),
                  ),
                  child: RadioListTile<int>(
                    value: area.$1,
                    groupValue: current,
                    activeColor: primary,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                    dense: true,
                    title: Text(
                      '${area.$2} (৳${area.$3.toStringAsFixed(0)})',
                      style: current == area.$1
                          ? textBold.copyWith(color: primary, fontSize: 14)
                          : titleRegular.copyWith(fontSize: 14),
                    ),
                    onChanged: (value) {
                      if (value != null) checkout.setSelectedDeliveryOption(value);
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
