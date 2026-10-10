import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/domain/models/login_auth_data.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/data/model/admin_product_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_cart/widgets/cart_control_widget.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_image_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/screens/product_details_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/favourite_button_widget.dart';
import 'package:provider/provider.dart';

class ProductWidget extends StatelessWidget {
  final ProductData productModel;
  final int productNameLine;
  const ProductWidget({super.key, required this.productModel, this.productNameLine = 2});

  /// Resolves the effective unit price used for local cart entry.
  double _resolveUnitPrice(BuildContext context) {
    final bool isLoggedIn = Provider.of<AuthController>(context, listen: false).isLoggedIn();
    final UserData? userData = Provider.of<AuthController>(context, listen: false).userData;
    final bool isPaid = isLoggedIn && userData?.paymentStatus == 'paid';
    final bool isPackage = productModel.packageId != null;

    if (isPackage || (isLoggedIn && isPaid && !isPackage)) {
      final discount = double.tryParse(productModel.discountPrice ?? '0') ?? 0;
      if (discount > 0) return discount;
      return double.tryParse(productModel.regularPrice ?? '0') ?? 0;
    }
    return double.tryParse(productModel.maxRetailPrice ?? '0') ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    bool _isLoggedIn = Provider.of<AuthController>(context, listen: false).isLoggedIn();
    UserData? _userData = Provider.of<AuthController>(context, listen: false).userData;
    bool isPaid = _isLoggedIn && _userData?.paymentStatus == 'paid';

    bool isPackage = productModel.packageId != null;

    final double unitPrice = _resolveUnitPrice(context);

    return InkWell(onTap: () {

        Navigator.push(context, PageRouteBuilder(transitionDuration: const Duration(milliseconds: 1000),
            pageBuilder: (context, anim1, anim2) => ProductDetails(productId: productModel.id,)));
      },
      child: Container(
        margin: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Theme.of(context).cardColor,
          border: Border.all(
            color: Theme.of(context).dividerColor.withOpacity(0.1),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              spreadRadius: 0,
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

            // ── Product image with "+" overlay ──
            LayoutBuilder(builder: (context, boxConstraint) {
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(Dimensions.radiusDefault),
                      topRight: Radius.circular(Dimensions.radiusDefault),
                    ),
                    child: CustomImageWidget(
                      image: '${productModel.imageFullUrl}',
                      fit: BoxFit.contain,
                      height: boxConstraint.maxWidth * 0.95,
                      width: boxConstraint.maxWidth,
                    ),
                  ),

                  // Outlined (- qty +) button stacked at bottom-right overlaying above product name
                  Positioned(
                    bottom: -4,
                    right: 6,
                    child: CartAddButton(
                      productId: productModel.id!,
                      productName: productModel.name ?? '',
                      imageUrl: productModel.imageFullUrl ?? '',
                      unitPrice: unitPrice,
                    ),
                  ),
                ],
              );
            }),

            // Product Details
            Center(child: Column(crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center, children: [
                const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                Padding(padding: const EdgeInsets.symmetric(vertical: 5.0, horizontal: Dimensions.paddingSizeSmall),
                  child: Text(productModel.name ?? '', textAlign: TextAlign.center, style: textMedium.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  ), maxLines: productNameLine, overflow: TextOverflow.ellipsis)),




                if(isPackage)...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Row(
                      mainAxisAlignment: double.parse(productModel.discountPrice ?? '0') > 0 ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
                      children: [
                        productModel.discountPrice!= null && double.parse(productModel.discountPrice ?? '0') > 0 ?
                        Text(PriceConverter.convertPrice(context,  double.parse(productModel.regularPrice ?? '0')),
                            style: titleRegular.copyWith(color: Theme.of(context).hintColor,
                                decoration: TextDecoration.lineThrough, fontSize: Dimensions.fontSizeSmall)) : const SizedBox.shrink(),
                        const SizedBox(height: 2,),


                        productModel.discountPrice!= null && double.parse(productModel.discountPrice ?? '0') > 0 ?
                        Text(PriceConverter.convertPrice(context, double.tryParse(productModel.discountPrice!)),
                            style: robotoBold.copyWith(color: Theme.of(context).primaryColor)
                        ) : Text(PriceConverter.convertPrice(context, double.tryParse(productModel.regularPrice!)),
                            style: robotoBold.copyWith(color: Theme.of(context).primaryColor)),
                      ],
                    ),
                  )
                ],

                if(_isLoggedIn && isPaid && !isPackage)...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Row(
                      mainAxisAlignment: double.parse(productModel.discountPrice ?? '0') > 0 ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
                      children: [
                        productModel.discountPrice!= null && double.parse(productModel.discountPrice ?? '0') > 0 ?
                        Text(PriceConverter.convertPrice(context,  double.parse(productModel.regularPrice ?? '0')),
                            style: titleRegular.copyWith(color: Theme.of(context).hintColor,
                                decoration: TextDecoration.lineThrough, fontSize: Dimensions.fontSizeSmall)) : const SizedBox.shrink(),
                        const SizedBox(height: 2,),


                        productModel.discountPrice!= null && double.parse(productModel.discountPrice ?? '0') > 0 ?
                        Text(PriceConverter.convertPrice(context, double.tryParse(productModel.discountPrice!)),
                            style: robotoBold.copyWith(color: Theme.of(context).primaryColor)
                        ) : Text(PriceConverter.convertPrice(context, double.tryParse(productModel.regularPrice!)),
                            style: robotoBold.copyWith(color: Theme.of(context).primaryColor)),
                      ],
                    ),
                  )
                ],


                if(!isPaid && !isPackage)...[
                  Text(PriceConverter.convertPrice(context, double.tryParse(productModel.maxRetailPrice!)),
                    style: robotoBold.copyWith(color: Theme.of(context).primaryColor)
                  )
                ],




                // productModel.discountPrice!= null && double.parse(productModel.discountPrice ?? '0') > 0 ?
                // Text(PriceConverter.convertPrice(context,  double.parse(productModel.maxRetailPrice ?? '0')),
                //     style: titleRegular.copyWith(color: Theme.of(context).hintColor,
                //         decoration: TextDecoration.lineThrough, fontSize: Dimensions.fontSizeSmall)) : const SizedBox.shrink(),
                // const SizedBox(height: 2,),
                //
                //
                // productModel.discountPrice!= null && double.parse(productModel.discountPrice ?? '0') > 0 ?
                // Text(PriceConverter.convertPrice(context, double.tryParse(productModel.discountPrice!)),
                //     style: robotoBold.copyWith(color: Theme.of(context).primaryColor)
                // ) : Text(PriceConverter.convertPrice(context, double.tryParse(productModel.maxRetailPrice!)),
                //     style: robotoBold.copyWith(color: Theme.of(context).primaryColor)),

                const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                ],
              ),
            ),
          ]),

          // Off

          // productModel.discount! > 0 ?
          // Positioned(top: 10, left: 0, child: Container(
          //   transform: Matrix4.translationValues(-1, 0, 0),
          //     padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: 3),
          //     decoration: BoxDecoration(color: Theme.of(context).primaryColor,
          //       borderRadius: const BorderRadius.only(topRight: Radius.circular(Dimensions.paddingSizeExtraSmall),
          //           bottomRight: Radius.circular(Dimensions.paddingSizeExtraSmall)),),
          //
          //     child: Center(
          //       child: Directionality(textDirection: TextDirection.ltr,
          //         child: Text(PriceConverter.percentageCalculation(context, productModel.unitPrice,
          //               productModel.discount, productModel.discountType),
          //           style: textBold.copyWith(color: Colors.white,
          //               fontSize: Dimensions.fontSizeSmall), textAlign: TextAlign.center,),
          //       )))) : const SizedBox.shrink(),

          Positioned(
            top: 8,
            left: 8,
            child: FavouriteButtonWidget(
              backgroundColor: Theme.of(context).cardColor,
              productId: productModel.id,
              productModel: productModel,
              unitPrice: unitPrice,
            ),
          ),
        ]),
      ),
    );
  }
}
