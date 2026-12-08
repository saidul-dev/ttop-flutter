import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/product_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/slider_product_shimmer_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/data/model/admin_product_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/controllers/product_controller.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:provider/provider.dart';

/// The home page's package products: a carousel that slides sideways on its own, with the next and
/// previous cards peeking at the sides.
class FeaturedProductWidget extends StatelessWidget {
  const FeaturedProductWidget({super.key});

  static const double _viewportFraction = .65;

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductController>(
      builder: (context, productController, _) {
        final List<ProductData>? products =
            productController.featuredProductList;
        if (products == null) {
          return const SliderProductShimmerWidget();
        }
        if (products.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeDefault,
                vertical: Dimensions.paddingSizeExtraSmall,
              ),
              child: Row(
                children: [
                  Image.asset(Images.icon, height: 40, width: 40),
                  const SizedBox(width: Dimensions.paddingSizeSmall),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TTOP নিজস্ব অ্যাক্টিভ প্যাকেজ প্রোডাক্ট',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: robotoBold.copyWith(
                            color: Theme.of(context).primaryColor,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          getTranslated(
                                  'your_trusted_reseller_shop', context) ??
                              '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textRegular.copyWith(
                            fontSize: Dimensions.fontSizeDefault,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            CarouselSlider.builder(
              options: CarouselOptions(
                // A card is a square image over its name and price (and the struck MRP when discounted).
                height:
                    MediaQuery.of(context).size.width * _viewportFraction + 96,
                viewportFraction: _viewportFraction,
                autoPlay: products.length > 1,
                pauseAutoPlayOnTouch: true,
                pauseAutoPlayOnManualNavigate: true,
                enlargeFactor: 0.2,
                enlargeCenterPage: true,
                pauseAutoPlayInFiniteScroll: true,
                disableCenter: true,
              ),
              itemCount: products.length,
              itemBuilder: (context, index, _) {
                return Align(
                  alignment: Alignment.topCenter,
                  child: ProductWidget(
                      productModel: products[index], productNameLine: 1),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
