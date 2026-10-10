import 'package:flutter/material.dart';

import 'package:flutter_sixvalley_ecommerce/features/product_details/controllers/product_details_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/domain/models/product_details_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/domain/models/ttop_product_details_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/screens/product_image_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/controllers/splash_controller.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/localization/controllers/localization_controller.dart';
import 'package:flutter_sixvalley_ecommerce/theme/controllers/theme_controller.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_image_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/not_logged_in_bottom_sheet_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/favourite_button_widget.dart';
import 'package:provider/provider.dart';



class ProductImageWidget extends StatelessWidget {
  final ProductDetails? productModel;
  ProductImageWidget({super.key, required this.productModel});

  final PageController _controller = PageController();
  @override
  Widget build(BuildContext context) {
    var splashController = Provider.of<SplashController>(context,listen: false);
    return productModel != null?
    Consumer<ProductDetailsController>(
      builder: (context, productController,_) {
        return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [

            (productModel != null && productModel!.productDetails?.imageFullUrl !=null) ?


            Padding(padding: const EdgeInsets.all(Dimensions.homePagePadding),
              child: ClipRRect(borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall),
                child: Container(decoration:  BoxDecoration(
                  color: Theme.of(context).cardColor,
                  border: Border.all(color: Provider.of<ThemeController>(context, listen: false).darkTheme?
                  Theme.of(context).hintColor.withOpacity(.25) : Theme.of(context).primaryColor.withOpacity(.25)),
                    borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall)),
                  child: Stack(children: [
                    SizedBox(
                        height: MediaQuery.of(context).size.width * 0.8,
                      child: productModel!.productDetails?.imageFullUrl != null?

                      PageView.builder(
                        controller: _controller,
                        itemCount: 1,
                        itemBuilder: (context, index) {
                          return ClipRRect(
                            borderRadius:BorderRadius.circular(Dimensions.paddingSizeSmall),
                            child: CustomImageWidget(
                              fit: BoxFit.fill,
                                height: 100,
                                width: MediaQuery.of(context).size.width,
                                image: '${productModel!.productDetails?.imageFullUrl}'),
                          );
                        },
                        onPageChanged: (index) => productController.setImageSliderSelectedIndex(index),
                      ):const SizedBox()),
                  ])))):
            const SizedBox(),


          Padding(padding: EdgeInsets.only(left: Provider.of<LocalizationController>(context, listen: false).isLtr?
          Dimensions.homePagePadding:0,
              right: Provider.of<LocalizationController>(context, listen: false).isLtr?
                0:Dimensions.homePagePadding, bottom: Dimensions.paddingSizeLarge),
            child: SizedBox(height: 60,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                shrinkWrap: true,
                addAutomaticKeepAlives: false,
                addRepaintBoundaries: false,
                itemCount: 1,
                itemBuilder: (context, index) {
                  return InkWell(onTap: (){
                    productController.setImageSliderSelectedIndex(index);
                    _controller.animateToPage(index, duration: const Duration(microseconds: 50), curve:Curves.ease);
                  },
                    child: Padding(padding: const EdgeInsets.only(right: Dimensions.paddingSizeSmall),
                      child: Center(child: Container(
                          decoration: BoxDecoration(border: Border.all(width: index == productController.imageSliderIndex? 2:0,
                            color: (index == productController.imageSliderIndex &&
                                Provider.of<ThemeController>(context, listen: false).darkTheme)? Theme.of(context).primaryColor:
                            (index == productController.imageSliderIndex &&
                                !Provider.of<ThemeController>(context, listen: false).darkTheme)?
                            Theme.of(context).primaryColor: const Color(0x00FFFFFF)),
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(Dimensions.paddingSizeExtraSmall)),
                          child: ClipRRect(borderRadius: BorderRadius.circular(Dimensions.paddingSizeExtraSmall),
                            child: CustomImageWidget(height: 50, width: 50,
                                image: '${productModel!.productDetails?.imageFullUrl ?? ''}'),
                          )))));
                },),
            ),
          )
          ],
        );
      }
    ): const SizedBox();
  }

}
