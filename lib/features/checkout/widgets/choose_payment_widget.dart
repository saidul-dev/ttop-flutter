import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/controllers/checkout_controller.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/controllers/splash_controller.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_image_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/widgets/payment_method_bottom_sheet_widget.dart';
import 'package:provider/provider.dart';

class ChoosePaymentWidget extends StatelessWidget {
  final bool onlyDigital;
  const ChoosePaymentWidget({super.key, required this.onlyDigital});

  @override
  Widget build(BuildContext context) {
    return Consumer<CheckoutController>(
      builder: (context, orderProvider,_) {
        return Consumer<SplashController>(
          builder: (context, configProvider, _) {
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
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.payment_outlined,
                            size: 20,
                            color: Theme.of(context).primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            getTranslated('payment_method', context) ?? 'পেমেন্ট পদ্ধতি',
                            style: textBold.copyWith(
                              fontSize: 15,
                              color: Theme.of(context).textTheme.bodyLarge?.color,
                            ),
                          ),
                        ],
                      ),
                      InkWell(
                        onTap: () => showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (c) => PaymentMethodBottomSheetWidget(onlyDigital: onlyDigital),
                        ),
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Row(
                            children: [
                              Image.asset(
                                Images.edit,
                                width: 16,
                                height: 16,
                                color: Theme.of(context).primaryColor,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'পরিবর্তন',
                                style: textRegular.copyWith(
                                  fontSize: 13,
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 18, thickness: 0.8),
                  orderProvider.codChecked
                      ? Row(
                          children: [
                            const Icon(Icons.check_circle_rounded, color: Colors.green, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              getTranslated('cash_on_delivery', context) ?? 'ক্যাশ অন ডেলিভারি',
                              style: textMedium.copyWith(fontSize: 14),
                            ),
                          ],
                        )
                      : orderProvider.walletChecked
                          ? Row(
                              children: [
                                const Icon(Icons.check_circle_rounded, color: Colors.green, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  getTranslated('digital_payment', context) ?? 'ডিজিটাল পেমেন্ট',
                                  style: textMedium.copyWith(fontSize: 14),
                                ),
                              ],
                            )
                          : InkWell(
                              onTap: () => showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (c) => PaymentMethodBottomSheetWidget(onlyDigital: onlyDigital),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.add_circle_outline_outlined, size: 20, color: Theme.of(context).primaryColor),
                                  const SizedBox(width: 8),
                                  Text(
                                    getTranslated('add_payment_method', context) ?? 'পেমেন্ট পদ্ধতি নির্বাচন করুন',
                                    style: titleRegular.copyWith(fontSize: 14, color: Theme.of(context).primaryColor),
                                  ),
                                ],
                              ),
                            ),
                ],
              ),
            );
          }
        );
      }
    );
  }
}
