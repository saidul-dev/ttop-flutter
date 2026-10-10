import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_image_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_cart/widgets/cart_control_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_wishlist/controllers/local_wishlist_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_wishlist/models/local_wishlist_item.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/screens/product_details_screen.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:provider/provider.dart';

class LocalWishlistScreen extends StatelessWidget {
  const LocalWishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'My Wishlist',
          style: titilliumBold.copyWith(
            fontSize: Dimensions.fontSizeLarge,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        centerTitle: true,
        backgroundColor: Theme.of(context).cardColor,
        elevation: 0.5,
        automaticallyImplyLeading: false,
        actions: [
          Consumer<LocalWishlistController>(
            builder: (context, wishlistController, _) {
              if (wishlistController.isEmpty) return const SizedBox.shrink();
              return TextButton(
                onPressed: () {
                  wishlistController.clearWishlist();
                  showCustomSnackBar('Wishlist cleared', context, isError: true);
                },
                child: Text(
                  'Clear All',
                  style: textRegular.copyWith(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: Dimensions.fontSizeSmall,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<LocalWishlistController>(
        builder: (context, wishlistController, _) {
          final items = wishlistController.items;

          if (items.isEmpty) {
            return const _EmptyWishlistView();
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeSmall,
              vertical: Dimensions.paddingSizeSmall,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return _WishlistHorizontalCard(
                key: ValueKey<int>(item.productId),
                item: item,
                onRemove: () {
                  wishlistController.removeWishlist(item.productId);
                  showCustomSnackBar('Removed from wishlist', context, isError: true);
                },
              );
            },
          );
        },
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Empty state view when wishlist is empty
// ────────────────────────────────────────────────────────────────────────────

class _EmptyWishlistView extends StatelessWidget {
  const _EmptyWishlistView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                Images.noWishlist,
                width: 100,
                height: 100,
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),
            Text(
              'আপনার উইশলিস্ট খালি',
              style: titilliumBold.copyWith(
                fontSize: Dimensions.fontSizeLarge,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Text(
              'পণ্য ব্রাউজ করুন এবং আপনার পছন্দের পণ্যগুলো পরে পাওয়ার জন্য হার্ট আইকনে ট্যাপ করে সেভ করে রাখুন!',
              textAlign: TextAlign.center,
              style: textRegular.copyWith(
                fontSize: Dimensions.fontSizeDefault,
                color: Theme.of(context).hintColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Horizontal product card (A product in a row)
// ────────────────────────────────────────────────────────────────────────────

class _WishlistHorizontalCard extends StatelessWidget {
  final LocalWishlistItem item;
  final VoidCallback onRemove;

  const _WishlistHorizontalCard({
    super.key,
    required this.item,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;

    return Container(
      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall),
        border: Border.all(
          color: Theme.of(context).dividerColor.withOpacity(0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall),
        onTap: () {
          Navigator.push(
            context,
            PageRouteBuilder(
              transitionDuration: const Duration(milliseconds: 300),
              pageBuilder: (context, anim1, anim2) =>
                  ProductDetails(productId: item.productId),
              transitionsBuilder: (context, anim, secondaryAnim, child) {
                return FadeTransition(opacity: anim, child: child);
              },
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          child: Row(
            children: [
              // ── Left: Thumbnail ──
              Stack(
                children: [
                  ClipRRect(
                    borderRadius:
                        BorderRadius.circular(Dimensions.paddingSizeExtraSmall),
                    child: CustomImageWidget(
                      image: item.imageUrl,
                      height: 80,
                      width: 80,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ),

              const SizedBox(width: Dimensions.paddingSizeSmall),

              // ── Middle: Info (Name & Price) ──
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.name,
                      style: titilliumSemiBold.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (item.regularPrice != null &&
                            double.tryParse(item.regularPrice!) != null &&
                            (item.discountPrice != null &&
                                (double.tryParse(item.discountPrice!) ?? 0) >
                                    0)) ...[
                          Text(
                            PriceConverter.convertPrice(
                                context, double.tryParse(item.regularPrice!)),
                            style: titleRegular.copyWith(
                              color: Theme.of(context).hintColor,
                              decoration: TextDecoration.lineThrough,
                              fontSize: Dimensions.fontSizeSmall,
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          PriceConverter.convertPrice(context, item.unitPrice),
                          style: robotoBold.copyWith(
                            color: primaryColor,
                            fontSize: Dimensions.fontSizeLarge,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: Dimensions.paddingSizeSmall),

              // ── Right: Action buttons (Cart Add + Heart Remove) ──
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Animated remove heart button
                  InkWell(
                    onTap: onRemove,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF5050).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        CupertinoIcons.heart_fill,
                        color: Color(0xFFFF5050),
                        size: 18,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Outlined Cart Add Button (- qty +)
                  CartAddButton(
                    productId: item.productId,
                    productName: item.name,
                    imageUrl: item.imageUrl,
                    unitPrice: item.unitPrice,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
