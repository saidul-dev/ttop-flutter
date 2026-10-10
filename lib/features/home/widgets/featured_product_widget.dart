import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/product_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/slider_product_shimmer_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/title_row_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/controllers/product_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/enums/product_type.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/screens/view_all_product_screen.dart';
import 'package:flutter_sixvalley_ecommerce/helper/responsive_helper.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:provider/provider.dart';

class FeaturedProductWidget extends StatelessWidget {
  const FeaturedProductWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductController>(builder: (context, productController,_) {
      return (productController.featuredProductList?.isNotEmpty ?? false)  ? Column(children: [

        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeDefault,
            vertical: Dimensions.paddingSizeExtraSmall,
          ),

          child: Row(
            children: [
              Image.asset(Images.icon, height: 40, width: 40),
              const SizedBox(width: Dimensions.paddingSizeSmall),

              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(getTranslated('ttop_cmpany_name',context)??'', style: robotoBold.copyWith(
                    color: Theme.of(context).primaryColor, fontSize: 15
                  )),

                  Text(getTranslated('your_trusted_reseller_shop',context)??'', style: textRegular.copyWith(
                    fontSize: Dimensions.fontSizeDefault
                  )),
                ],
              )
            ],
          ),
        ),


        // InkWell(
        //   onTap: () {
        //     print(productController.featuredProductList?.length);
        //   },
        // ),

        ConstrainedBox(
          constraints: const BoxConstraints(
            maxHeight: 600, // Explicitly constrain height
            minHeight: 312, // Minimum height to prevent layout issues
          ),
          child: CarouselSlider.builder(
            options: CarouselOptions(
              viewportFraction: .65,
              autoPlay: true,
              pauseAutoPlayOnTouch: true,
              pauseAutoPlayOnManualNavigate: true,
              enlargeFactor: 0.2,
              enlargeCenterPage: true,
              pauseAutoPlayInFiniteScroll: true,
              disableCenter: true,
            ),
            itemCount: productController.featuredProductList?.length,
            itemBuilder: (context, index, next) {
              //  return Text('asfdasdfsadfsd');
              return ProductWidget(productModel: productController.featuredProductList![index], productNameLine: 1);
            },
          ),
        ),

      ]) : productController.featuredProductList == null ? const SliderProductShimmerWidget() : const SizedBox();
    });
  }
}
