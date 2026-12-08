
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_directionality_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/controllers/product_details_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/domain/models/product_details_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/domain/models/ttop_product_details_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/color_helper.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/helper/product_helper.dart';
import 'package:flutter_sixvalley_ecommerce/helper/product_price.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/theme/controllers/theme_controller.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/rating_bar_widget.dart';
import 'package:provider/provider.dart';


class ProductTitleWidget extends StatelessWidget {
  final ProductDetails? productModel;
  final String? averageRatting;
  final int? quantity;

  const ProductTitleWidget({super.key, required this.productModel, this.averageRatting, this.quantity});

  @override
  Widget build(BuildContext context) {
    final int qty = quantity ?? 1;
    final ProductPrice price = ProductPrice.of(productModel?.productDetails);

    return productModel != null? Container(
      padding: const EdgeInsets.symmetric(horizontal : Dimensions.homePagePadding),
      child: Consumer<ProductDetailsController>(
        builder: (context, details, child) {
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            Text(productModel!.productDetails?.name ?? '',
                style: titleRegular.copyWith(fontSize: Dimensions.fontSizeLarge), maxLines: 2),
            const SizedBox(height: Dimensions.paddingSizeDefault),



            // Price plate, as on the website: the price to pay (selling price x quantity), the "% ছাড়"
            // label and, when discounted, the MRP struck through under it.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.06),
                borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  Text(PriceConverter.convertPrice(context, price.selling * qty),
                      style: robotoBold.copyWith(color: Theme.of(context).primaryColor, fontSize: Dimensions.fontSizeExtraLarge)),
                  if (price.hasDiscount) ...[
                    const SizedBox(width: Dimensions.paddingSizeSmall),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.error,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('${price.discountPercent}% ছাড়',
                          style: textMedium.copyWith(color: Colors.white, fontSize: Dimensions.fontSizeSmall)),
                    ),
                  ],
                ]),
                if (price.hasDiscount) ...[
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  Row(children: [
                    Text('সর্বোচ্চ খুচরা মূল্য ',
                        style: textRegular.copyWith(color: Theme.of(context).hintColor, fontSize: Dimensions.fontSizeSmall)),
                    Text(PriceConverter.convertPrice(context, price.mrp * qty),
                        style: textRegular.copyWith(color: Theme.of(context).hintColor,
                            decoration: TextDecoration.lineThrough, fontSize: Dimensions.fontSizeSmall)),
                  ]),
                ],
              ]),
            ),



            const SizedBox(height: Dimensions.paddingSizeSmall),


            // Row(children: [
            //    RatingBar(rating: productModel!.reviews != null ? productModel!.reviews!.isNotEmpty ?
            //    double.parse(averageRatting!) : 0.0 : 0.0),
            //   Text('(${productModel?.reviewsCount})')]),
            // const SizedBox(height: Dimensions.paddingSizeSmall),



            // Consumer<ReviewController>(
            //   builder: (context, reviewController, _) {
            //     return Row(children: [
            //       Text.rich(TextSpan(children: [
            //         TextSpan(text: '${reviewController.reviewList != null ? reviewController.reviewList!.length : 0} ',
            //             style: textMedium.copyWith(
            //             color: Provider.of<ThemeController>(context, listen: false).darkTheme?
            //             Theme.of(context).hintColor : Theme.of(context).primaryColor,
            //       fontSize: Dimensions.fontSizeDefault)),
            //     TextSpan(text: '${getTranslated('reviews', context)} | ',
            //         style: textRegular.copyWith(fontSize: Dimensions.fontSizeDefault,))])),
            //
            //
            //       Text.rich(TextSpan(children: [
            //         TextSpan(text: '${details.orderCount} ', style: textMedium.copyWith(
            //             color: Provider.of<ThemeController>(context, listen: false).darkTheme?
            //             Theme.of(context).hintColor : Theme.of(context).primaryColor,
            //             fontSize: Dimensions.fontSizeDefault)),
            //         TextSpan(text: '${getTranslated('orders', context)} | ',
            //             style: textRegular.copyWith(fontSize: Dimensions.fontSizeDefault,))])),
            //
            //       Text.rich(TextSpan(children: [
            //         TextSpan(text: '${details.wishCount} ', style: textMedium.copyWith(
            //             color: Provider.of<ThemeController>(context, listen: false).darkTheme?
            //             Theme.of(context).hintColor : Theme.of(context).primaryColor,
            //             fontSize: Dimensions.fontSizeDefault)),
            //         TextSpan(text: '${getTranslated('wish_listed', context)}',
            //             style: textRegular.copyWith(fontSize: Dimensions.fontSizeDefault,))])),
            //     ]);}),
            const SizedBox(height: Dimensions.paddingSizeSmall),



          //   productModel!.colors != null && productModel!.colors!.isNotEmpty ?
          //   Row( children: [
          //     Text('${getTranslated('select_variant', context)} : ',
          //         style: titilliumRegular.copyWith(fontSize: Dimensions.fontSizeLarge)),
          //     Expanded(child: SizedBox(height: 40,
          //         child: ListView.builder(
          //           itemCount: productModel!.colors!.length,
          //           shrinkWrap: true,
          //           scrollDirection: Axis.horizontal,
          //
          //           itemBuilder: (context, index) {
          //             return Center(child: Container(
          //                 decoration: BoxDecoration(borderRadius: BorderRadius.circular(Dimensions.paddingSizeExtraSmall)),
          //                 child: Padding(padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
          //                   child: Container(
          //                     height: 20, width: 20,
          //                     padding: const EdgeInsets.all( Dimensions.paddingSizeExtraSmall),
          //                     alignment: Alignment.center,
          //                     decoration: BoxDecoration(
          //                       color: ColorHelper.hexCodeToColor(productModel?.colors?[index].code),
          //                       borderRadius: BorderRadius.circular(30),
          //                     ),
          //                   ))));
          //             },
          //         ))),
          //   ]) : const SizedBox(),
          // productModel!.colors != null &&  productModel!.colors!.isNotEmpty ?
          // const SizedBox(height: Dimensions.paddingSizeSmall) : const SizedBox(),
          //
          //
          //
          //
          //   productModel!.choiceOptions!=null && productModel!.choiceOptions!.isNotEmpty?
          //   ListView.builder(
          //     shrinkWrap: true,
          //     itemCount: productModel!.choiceOptions!.length,
          //     physics: const NeverScrollableScrollPhysics(),
          //     itemBuilder: (context, index) {
          //       return Row(crossAxisAlignment: CrossAxisAlignment.center,
          //           mainAxisAlignment: MainAxisAlignment.center, children: [
          //         Text('${getTranslated('available', context)} ${productModel!.choiceOptions![index].title} :',
          //             style: titilliumRegular.copyWith(fontSize: Dimensions.fontSizeLarge)),
          //         const SizedBox(width: Dimensions.paddingSizeExtraSmall),
          //         Expanded(child: Padding(padding: const EdgeInsets.all(2.0),
          //             child: SizedBox(height: 40,
          //               child: ListView.builder(
          //                scrollDirection: Axis.horizontal,
          //                 shrinkWrap: true,
          //                 itemCount: productModel!.choiceOptions![index].options!.length,
          //                 itemBuilder: (context, i) {
          //                   return Center(child: Padding(padding: const EdgeInsets.only(right: Dimensions.paddingSizeDefault),
          //                       child: Text(productModel!.choiceOptions![index].options![i].trim(), maxLines: 1,
          //                           overflow: TextOverflow.ellipsis, style: textRegular.copyWith(
          //                             fontSize: Dimensions.fontSizeLarge,
          //                               color: Provider.of<ThemeController>(context, listen: false).darkTheme?
          //                               const Color(0xFFFFFFFF) : Theme.of(context).primaryColor))));
          //                 })))),
          //       ]);
          //     },
          //   ):const SizedBox(),
          ]);
        },
      ),
    ):const SizedBox();
  }
}
