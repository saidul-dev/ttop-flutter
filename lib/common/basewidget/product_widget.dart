import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_image_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/data/model/admin_product_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_cart/widgets/cart_control_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/screens/product_details_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/favourite_button_widget.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/helper/product_price.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';

class ProductWidget extends StatelessWidget {
  final ProductData productModel;
  final int productNameLine;
  const ProductWidget({super.key, required this.productModel, this.productNameLine = 2});

  /// The price the customer pays and its MRP, by the website's rule (see [ProductPrice]).
  ProductPrice get _price => ProductPrice.of(productModel);

  /// The selling price in bold and, when discounted, the MRP struck through under it (as on the website's product card).
  Widget _buildPriceSection(BuildContext context) {
    final ProductPrice price = _price;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          PriceConverter.convertPrice(context, price.selling),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: robotoBold.copyWith(
            color: Theme.of(context).primaryColor,
            fontSize: Dimensions.fontSizeDefault,
          ),
        ),
        if (price.hasDiscount)
          Text(
            PriceConverter.convertPrice(context, price.mrp),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: titleRegular.copyWith(
              color: Theme.of(context).hintColor,
              decoration: TextDecoration.lineThrough,
              fontSize: Dimensions.fontSizeSmall,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ProductPrice price = _price;
    final double unitPrice = price.selling;

    return Container(
      margin: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).cardColor,
        border: Border.all(
          color: Theme.of(context).dividerColor.withOpacity(0.12),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                PageRouteBuilder(
                  transitionDuration: const Duration(milliseconds: 1000),
                  pageBuilder: (context, anim1, anim2) => ProductDetails(productId: productModel.id),
                ),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Edge-to-edge 1:1 product image with Wishlist & CartAddButton overlays ──
                AspectRatio(
                  aspectRatio: 1,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CustomImageWidget(
                        image: '${productModel.imageFullUrl}',
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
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
                      if (price.hasDiscount)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.error,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '-${price.discountPercent}%',
                              style: robotoBold.copyWith(color: Colors.white, fontSize: Dimensions.fontSizeExtraSmall),
                            ),
                          ),
                        ),
                      Positioned(
                        bottom: 8,
                        right: 8,
                        child: CartAddButton(
                          productId: productModel.id ?? 0,
                          productName: productModel.name ?? '',
                          imageUrl: productModel.imageFullUrl ?? '',
                          unitPrice: unitPrice,
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Compact Product Title & Price ──
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        productModel.name ?? '',
                        textAlign: TextAlign.center,
                        style: textMedium.copyWith(
                          fontSize: Dimensions.fontSizeSmall,
                          height: 1.2,
                        ),
                        maxLines: productNameLine,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      _buildPriceSection(context),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
