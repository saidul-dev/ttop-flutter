
import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_directionality_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/domain/models/login_auth_data.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/controllers/product_details_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/domain/models/product_details_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/domain/models/ttop_product_details_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/color_helper.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/helper/product_helper.dart';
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
    bool _isLoggedIn = Provider.of<AuthController>(context, listen: false).isLoggedIn();
    UserData? _userData = Provider.of<AuthController>(context, listen: false).userData;
    bool isPaid = _isLoggedIn && _userData?.paymentStatus == 'paid';
    bool isPackage = productModel?.productDetails?.packageId != null;

    double discountPriceWithQuantity =  productModel?.productDetails?.discountPrice != null && double.parse(productModel?.productDetails?.discountPrice ?? '0') > 0 ?
    double.tryParse(isPaid ? productModel!.productDetails!.discountPrice! : '0')! * quantity! : 0;
    double priceWithQuantity =  double.tryParse(
      isPaid ? productModel!.productDetails!.regularPrice! : productModel!.productDetails!.maxRetailPrice!
    )! * quantity!;

    return productModel != null? Container(
      padding: const EdgeInsets.symmetric(horizontal : Dimensions.homePagePadding),
      child: Consumer<ProductDetailsController>(
        builder: (context, details, child) {
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            Text(productModel!.productDetails?.name ?? '',
                style: titleRegular.copyWith(fontSize: Dimensions.fontSizeLarge), maxLines: 2),
            const SizedBox(height: Dimensions.paddingSizeDefault),



            (_isLoggedIn && isPaid && !isPackage) ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                productModel?.productDetails?.discountPrice!= null && double.parse(productModel!.productDetails!.discountPrice ?? '0') > 0 ?
                Row(children: [
                  Text(
                    'ডিসকাউন্ট মূল্য : ',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, // Bold text
                      color: Colors.black, // Text color
                    ),
                  ),

                  Text(PriceConverter.convertPrice(context,  double.parse(productModel!.productDetails!.discountPrice ?? '0') * quantity!),
                      style: titleRegular.copyWith(color: Theme.of(context).hintColor,
                          decoration: TextDecoration.lineThrough, fontSize: Dimensions.fontSizeLarge))
                ],) : const SizedBox.shrink(),
                const SizedBox(height: 8),

                Row(children: [
                  Text(
                    'রিসেলার মূল্য : ',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, // Bold text
                      color: Colors.black, // Text color
                    ),
                  ),

                  Text(PriceConverter.convertPrice(context, double.tryParse(productModel!.productDetails!.regularPrice!)! * quantity!),
                      style: robotoBold.copyWith(color: Theme.of(context).primaryColor, fontSize: Dimensions.fontSizeLarge)
                  ),
                ],),
                const SizedBox(height: 8),


                Row(children: [
                  Text(
                    'সর্বোচ্চ বিক্রয় মূল্য : ',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, // Bold text
                      color: Colors.black, // Text color
                    ),
                  ),

                  // productModel?.productDetails?.discountPrice != null && double.parse(productModel?.productDetails?.discountPrice ?? '0') > 0 ?
                  // Text(PriceConverter.convertPrice(context, double.tryParse(productModel!.productDetails!.discountPrice!)! * quantity!),
                  //     style: robotoBold.copyWith(color: Theme.of(context).primaryColor, fontSize: Dimensions.fontSizeLarge)
                  // ) :
                  Text(PriceConverter.convertPrice(context, double.tryParse(productModel!.productDetails!.maxRetailPrice!)! * quantity!),
                      style: robotoBold.copyWith(color: Theme.of(context).primaryColor, fontSize: Dimensions.fontSizeLarge)
                  ),
                ]),
              ],
            ) :
            Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Text(PriceConverter.convertPrice(context, double.tryParse(isPackage ? productModel!.productDetails!.regularPrice! : productModel!.productDetails!.maxRetailPrice!)! * quantity!),
                  style: robotoBold.copyWith(color: Theme.of(context).primaryColor)
              )

              // productModel?.productDetails?.discountPrice!= null && double.parse(productModel!.productDetails!.discountPrice ?? '0') > 0 ?
              // Text(PriceConverter.convertPrice(context,  double.parse(productModel!.productDetails!.maxRetailPrice ?? '0')),
              //     style: titleRegular.copyWith(color: Theme.of(context).hintColor,
              //         decoration: TextDecoration.lineThrough, fontSize: Dimensions.fontSizeLarge)) : const SizedBox.shrink(),
              // const SizedBox(width: 8),
              //
              // productModel?.productDetails?.discountPrice != null && double.parse(productModel?.productDetails?.discountPrice ?? '0') > 0 ?
              // Text(PriceConverter.convertPrice(context, double.tryParse(productModel!.productDetails!.discountPrice!)! * quantity!),
              //     style: robotoBold.copyWith(color: Theme.of(context).primaryColor, fontSize: Dimensions.fontSizeLarge)
              // ) : Text(PriceConverter.convertPrice(context, double.tryParse(productModel!.productDetails!.maxRetailPrice!)! * quantity!),
              //     style: robotoBold.copyWith(color: Theme.of(context).primaryColor, fontSize: Dimensions.fontSizeLarge)
              // ),
            ]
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
