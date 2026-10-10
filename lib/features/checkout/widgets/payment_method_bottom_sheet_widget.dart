import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/controllers/checkout_controller.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_button_widget.dart';
import 'package:provider/provider.dart';

class PaymentMethodBottomSheetWidget extends StatefulWidget {
  final bool onlyDigital;
  const PaymentMethodBottomSheetWidget({super.key, required this.onlyDigital});

  @override
  PaymentMethodBottomSheetWidgetState createState() => PaymentMethodBottomSheetWidgetState();
}

class PaymentMethodBottomSheetWidgetState extends State<PaymentMethodBottomSheetWidget> {
  String? selectedPaymentMethod;

  @override
  void initState() {
    super.initState();
    CheckoutController checkoutController = Provider.of<CheckoutController>(context, listen: false);

    selectedPaymentMethod = checkoutController.codChecked ? 'Cash on Delivery' : checkoutController.walletChecked ? 'Digital Payment' : 'Cash on Delivery';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CheckoutController>(
      builder: (context, checkoutProvider, _) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.9,
            minHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          decoration: BoxDecoration(
            color: Theme.of(context).highlightColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: Dimensions.paddingSizeSmall),
                Padding(
                  padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
                  child: Center(
                    child: Container(
                      width: 35,
                      height: 4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(Dimensions.paddingSizeDefault),
                        color: Theme.of(context).hintColor.withOpacity(.5),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        getTranslated('choose_payment_method', context) ?? '',
                        style: titilliumSemiBold.copyWith(fontSize: Dimensions.fontSizeDefault),
                      ),
                    ],
                  ),
                ),

                // Payment Method List
                Column(
                  children: [
                    _buildPaymentOption(
                      context,
                      checkoutProvider,
                      title: 'ক্যাশ অন ডেলিভারি',
                      isActive: selectedPaymentMethod == 'Cash on Delivery',
                      onTap: () => _onPaymentMethodSelected('Cash on Delivery'),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                    _buildPaymentOption(
                      context,
                      checkoutProvider,
                      title: 'ডিজিটাল পেমেন্ট',
                      isActive: selectedPaymentMethod == 'Digital Payment',
                      onTap: () {
                        _onPaymentMethodSelected('Digital Payment');
                        // showCustomSnackBar('Coming Soon...', context, isError: false);
                      },
                    ),
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                    _buildPaymentOption(
                      context,
                      checkoutProvider,
                      title: 'অফলাইন পেমেন্ট',
                      isActive: selectedPaymentMethod == 'Offline Payment',
                      onTap: () {
                        showCustomSnackBar('Coming Soon...', context, isError: false);
                      },
                    ),


                    const SizedBox(height: 70),
                  ],
                ),

                const SizedBox(height: Dimensions.paddingSizeDefault),
                CustomButton(
                  buttonText: '${getTranslated('save', context)}',
                  onTap: () {
                    Provider.of<CheckoutController>(context, listen: false).setOfflineChecked(selectedPaymentMethod == 'Cash on Delivery' ? 'cod' : 'digital');
                    Navigator.of(context).pop();
                  } ,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPaymentOption(BuildContext context, CheckoutController checkoutProvider, {
    required String title,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSizeDefault,
          vertical: Dimensions.paddingSizeSmall,
        ),
        decoration: BoxDecoration(
          color: isActive ? Theme.of(context).primaryColor.withOpacity(0.15) : Theme.of(context).cardColor,
          border: Border.all(
            color: isActive ? Theme.of(context).primaryColor : Theme.of(context).hintColor.withOpacity(0.5),
          ),
          borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: titilliumSemiBold.copyWith(
                color: isActive ? Theme.of(context).primaryColor : Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            if (isActive)
              Icon(
                Icons.check_circle,
                color: Theme.of(context).primaryColor,
              ),
          ],
        ),
      ),
    );
  }

  void _onPaymentMethodSelected(String method) {
    setState(() {
      selectedPaymentMethod = method;
    });
  }
}


class FilterItemWidget extends StatelessWidget {
  final String? title;
  final int index;
  const FilterItemWidget({super.key, required this.title, required this.index});
  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
      child: Container(decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall)),
        child: Row(children: [
          // Padding(padding: const EdgeInsets.only(right: Dimensions.paddingSizeSmall),
          //   child: InkWell(onTap: ()=> Provider.of<SearchProductController>(context, listen: false).setFilterIndex(index),
          //       child: Icon(Provider.of<SearchProductController>(context).filterIndex == index?
          //       Icons.check_box_rounded: Icons.check_box_outline_blank_rounded,
          //           color: Provider.of<SearchProductController>(context).filterIndex == index?
          //           Theme.of(context).primaryColor: Theme.of(context).hintColor.withOpacity(.5))),
          // ),

          Expanded(child: Text(title??'', style: textRegular.copyWith())),
        ],),),
    );
  }
}

class CategoryFilterItem extends StatelessWidget {
  final String? title;
  final bool checked;
  final Function()? onTap;
  const CategoryFilterItem({super.key, required this.title, required this.checked, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
      child: Container(decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall)),
        child: Row(children: [
          Padding(padding: const EdgeInsets.only(right: Dimensions.paddingSizeSmall),
            child: InkWell(onTap: onTap,
                child: Icon(checked? Icons.check_box_rounded: Icons.check_box_outline_blank_rounded,
                    color: checked? Theme.of(context).primaryColor: Theme.of(context).hintColor.withOpacity(.5)))),
          Expanded(child: Text(title??'', style: textRegular.copyWith())),
        ],),),
    );
  }
}

