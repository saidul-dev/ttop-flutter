import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_image_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/screens/checkout_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_cart/controllers/local_cart_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_cart/models/local_cart_item.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/domain/models/item_place_order_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/screens/product_details_screen.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:provider/provider.dart';

class LocalCartScreen extends StatelessWidget {
  const LocalCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Consumer<LocalCartController>(
          builder: (context, cart, _) {
            return Text(
              'My Cart${cart.isEmpty ? '' : ' (${cart.totalQuantity})'}',
              style: titilliumBold.copyWith(
                fontSize: Dimensions.fontSizeLarge,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            );
          },
        ),
        centerTitle: true,
        backgroundColor: Theme.of(context).cardColor,
        elevation: 0.5,
        automaticallyImplyLeading: false,
        actions: [
          Consumer<LocalCartController>(
            builder: (context, cart, _) {
              if (cart.isEmpty) return const SizedBox.shrink();
              return TextButton(
                onPressed: () => _showClearCartDialog(context, cart),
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
      body: Consumer<LocalCartController>(
        builder: (context, cart, _) {
          if (cart.isEmpty) {
            return const _EmptyCartView();
          }

          return Column(
            children: [
              // ── Cart items list ──
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeSmall,
                    vertical: Dimensions.paddingSizeSmall,
                  ),
                  itemCount: cart.items.length,
                  itemBuilder: (context, index) {
                    final item = cart.items[index];
                    return _CartItemCard(
                      key: ValueKey<int>(item.productId),
                      item: item,
                      cart: cart,
                    );
                  },
                ),
              ),

              // ── Bottom summary + checkout ──
              _CartSummaryBar(cart: cart),
            ],
          );
        },
      ),
    );
  }

  void _showClearCartDialog(BuildContext context, LocalCartController cart) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Clear Cart?',
          style: titilliumBold.copyWith(fontSize: Dimensions.fontSizeLarge),
        ),
        content: Text(
          'This will remove all items from your cart.',
          style: textRegular.copyWith(
            fontSize: Dimensions.fontSizeDefault,
            color: Theme.of(context).hintColor,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: textMedium.copyWith(
                color: Theme.of(context).hintColor,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              cart.clearCart();
              Navigator.pop(ctx);
            },
            child: Text(
              'Clear',
              style: textMedium.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Empty cart view
// ────────────────────────────────────────────────────────────────────────────

class _EmptyCartView extends StatelessWidget {
  const _EmptyCartView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                Images.emptyCart,
                width: 90,
                height: 90,
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),
            Text(
              'আপনার কার্ট খালি',
              style: titilliumBold.copyWith(
                fontSize: Dimensions.fontSizeLarge,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Text(
              'আপনার কার্টে এখনো কোনো পণ্য যোগ করা হয়নি। পছন্দের পণ্য খুঁজে নিয়ে কার্টে যোগ করুন!',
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
// Single cart item card with quantity controls and swipe-to-delete
// ────────────────────────────────────────────────────────────────────────────

class _CartItemCard extends StatelessWidget {
  final LocalCartItem item;
  final LocalCartController cart;

  const _CartItemCard({
    super.key,
    required this.item,
    required this.cart,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;

    return Dismissible(
      key: ValueKey<int>(item.productId),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => cart.removeItem(item.productId),
      background: Container(
        margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.error,
          borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(CupertinoIcons.delete, color: Colors.white, size: 24),
      ),
      child: Container(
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
                // ── Thumbnail ──
                ClipRRect(
                  borderRadius: BorderRadius.circular(
                      Dimensions.paddingSizeExtraSmall),
                  child: CustomImageWidget(
                    image: item.imageUrl,
                    height: 80,
                    width: 80,
                    fit: BoxFit.cover,
                  ),
                ),

                const SizedBox(width: Dimensions.paddingSizeSmall),

                // ── Name + Price ──
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: titilliumSemiBold.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
                          color:
                              Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        PriceConverter.convertPrice(
                            context, item.unitPrice),
                        style: robotoBold.copyWith(
                          color: primaryColor,
                          fontSize: Dimensions.fontSizeDefault,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Subtotal: ${PriceConverter.convertPrice(context, item.totalPrice)}',
                        style: textRegular.copyWith(
                          color: Theme.of(context).hintColor,
                          fontSize: Dimensions.fontSizeSmall,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                // ── Quantity controls ──
                Column(
                  children: [
                    // Remove button
                    _QuantityButton(
                      icon: item.quantity > 1
                          ? CupertinoIcons.minus
                          : CupertinoIcons.delete,
                      color: item.quantity > 1
                          ? primaryColor
                          : Theme.of(context).colorScheme.error,
                      onTap: () => cart.decreaseItem(item.productId),
                    ),

                    // Quantity display
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        transitionBuilder: (child, anim) =>
                            ScaleTransition(scale: anim, child: child),
                        child: Text(
                          '${item.quantity}',
                          key: ValueKey<int>(item.quantity),
                          style: robotoBold.copyWith(
                            color: primaryColor,
                            fontSize: Dimensions.fontSizeLarge,
                          ),
                        ),
                      ),
                    ),

                    // Add button
                    _QuantityButton(
                      icon: CupertinoIcons.plus,
                      color: primaryColor,
                      onTap: () => cart.addItem(
                        productId: item.productId,
                        name: item.name,
                        imageUrl: item.imageUrl,
                        unitPrice: item.unitPrice,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Quantity +/- button
// ────────────────────────────────────────────────────────────────────────────

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuantityButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Icon(icon, color: color, size: 16),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Bottom summary bar with checkout button
// ────────────────────────────────────────────────────────────────────────────

class _CartSummaryBar extends StatelessWidget {
  final LocalCartController cart;

  const _CartSummaryBar({required this.cart});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Price breakdown ──
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${cart.totalQuantity} item${cart.totalQuantity > 1 ? 's' : ''}',
                  style: textMedium.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: Theme.of(context).hintColor,
                  ),
                ),
                Text(
                  PriceConverter.convertPrice(context, cart.totalPrice),
                  style: robotoBold.copyWith(
                    fontSize: Dimensions.fontSizeExtraLarge,
                    color: primaryColor,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ── Checkout button ──
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  shadowColor: primaryColor.withOpacity(0.3),
                ),
                onPressed: () {
                  final cartItems = cart.items
                      .map((item) => ItemPlaceOrderModel(
                            itemId: item.productId,
                            price: item.unitPrice * item.quantity,
                            quantity: item.quantity,
                            isPackage: false,
                          ))
                      .toList();

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CheckoutScreen(
                        itemPlaceOrderModel: cartItems.first,
                        cartItems: cartItems,
                        quantity: cart.totalQuantity,
                        totalOrderAmount: cart.totalPrice,
                        shippingFee: 0,
                        discount: 0,
                        tax: 0,
                        hasPhysical: true,
                      ),
                    ),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.shopping_bag_outlined, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Proceed to Checkout',
                      style: titilliumSemiBold.copyWith(
                        fontSize: Dimensions.fontSizeLarge,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
