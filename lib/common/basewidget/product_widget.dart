import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_image_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/domain/models/login_auth_data.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/data/model/admin_product_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_cart/widgets/cart_control_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/screens/product_details_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/favourite_button_widget.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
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

  Widget _buildPriceSection(
    BuildContext context, {
    required bool isPackage,
    required bool isLoggedIn,
    required bool isPaid,
  }) {
    if (isPackage || (isLoggedIn && isPaid && !isPackage)) {
      final double regular = double.tryParse(productModel.regularPrice ?? '0') ?? 0;
      final double discount = double.tryParse(productModel.discountPrice ?? '0') ?? 0;
      final bool hasDiscount = productModel.discountPrice != null && discount > 0;

      return Row(
        mainAxisAlignment: hasDiscount ? MainAxisAlignment.spaceBetween : MainAxisAlignment.center,
        children: [
          if (hasDiscount)
            Flexible(
              child: Text(
                PriceConverter.convertPrice(context, regular),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: titleRegular.copyWith(
                  color: Theme.of(context).hintColor,
                  decoration: TextDecoration.lineThrough,
                  fontSize: Dimensions.fontSizeSmall,
                ),
              ),
            ),
          if (hasDiscount) const SizedBox(width: 4),
          Flexible(
            child: Text(
              PriceConverter.convertPrice(context, hasDiscount ? discount : regular),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(
                color: Theme.of(context).primaryColor,
                fontSize: Dimensions.fontSizeDefault,
              ),
            ),
          ),
        ],
      );
    }

    final double mrp = double.tryParse(productModel.maxRetailPrice ?? '0') ?? 0;
    return Text(
      PriceConverter.convertPrice(context, mrp),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: robotoBold.copyWith(
        color: Theme.of(context).primaryColor,
        fontSize: Dimensions.fontSizeDefault,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isLoggedIn = Provider.of<AuthController>(context, listen: false).isLoggedIn();
    final UserData? userData = Provider.of<AuthController>(context, listen: false).userData;
    final bool isPaid = isLoggedIn && userData?.paymentStatus == 'paid';
    final bool isPackage = productModel.packageId != null;
    final double unitPrice = _resolveUnitPrice(context);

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

                // ── Compact Product Title & Role-Based Price ──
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
                      _buildPriceSection(
                        context,
                        isPackage: isPackage,
                        isLoggedIn: isLoggedIn,
                        isPaid: isPaid,
                      ),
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
