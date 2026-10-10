import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_cart/controllers/local_cart_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_cart/models/local_cart_item.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_image_widget.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:provider/provider.dart';

/// Placeholder checkout screen for the local (offline) cart flow.
///
/// Receives persisted local-cart data so the user can continue
/// the standard order placement flow.
class LocalCheckoutScreen extends StatelessWidget {
  const LocalCheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LocalCartController>(
      builder: (context, cart, _) {
        final items = cart.items;
        return Scaffold(
          appBar: const CustomAppBar(title: 'Checkout'),
          body: items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.shopping_cart_outlined,
                          size: 80,
                          color: Theme.of(context).hintColor.withOpacity(0.4)),
                      const SizedBox(height: 16),
                      Text('আপনার কার্ট খালি',
                          style: titilliumSemiBold.copyWith(
                              fontSize: Dimensions.fontSizeLarge,
                              color: Theme.of(context).hintColor)),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                  children: [
                    // ── Cart items list ──
                    ...items.map((item) => _CheckoutItemTile(item: item)),

                    const Divider(height: 32),

                    // ── Summary ──
                    _SummaryRow(
                      label: 'মোট আইটেম',
                      value: '${cart.totalQuantity}',
                    ),
                    const SizedBox(height: 8),
                    _SummaryRow(
                      label: 'মোট মূল্য',
                      value: '৳${cart.totalPrice.toStringAsFixed(2)}',
                      isBold: true,
                    ),

                    const SizedBox(height: 24),

                    // ── Place order button (placeholder) ──
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        onPressed: () {
                          // TODO: hook into your existing order placement flow.
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('অর্ডার প্লেসমেন্ট কমিং সুন…'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        child: Text('অর্ডার করুন',
                            style: titilliumSemiBold.copyWith(
                                fontSize: Dimensions.fontSizeLarge,
                                color: Colors.white)),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

// ────────────────────── Private Helpers ──────────────────────

class _CheckoutItemTile extends StatelessWidget {
  final LocalCartItem item;
  const _CheckoutItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CustomImageWidget(
              image: item.imageUrl,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textMedium.copyWith(
                        fontSize: Dimensions.fontSizeDefault)),
                const SizedBox(height: 4),
                Text(
                  '৳${item.unitPrice.toStringAsFixed(2)} × ${item.quantity}',
                  style: textRegular.copyWith(
                      color: Theme.of(context).hintColor,
                      fontSize: Dimensions.fontSizeSmall),
                ),
              ],
            ),
          ),
          Text(
            '৳${item.totalPrice.toStringAsFixed(2)}',
            style: robotoBold.copyWith(
                color: Theme.of(context).primaryColor,
                fontSize: Dimensions.fontSizeDefault),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = isBold
        ? robotoBold.copyWith(
            fontSize: Dimensions.fontSizeLarge,
            color: Theme.of(context).primaryColor)
        : textMedium.copyWith(fontSize: Dimensions.fontSizeDefault);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(label, style: style), Text(value, style: style)],
    );
  }
}
