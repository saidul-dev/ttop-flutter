import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_cart/controllers/local_cart_controller.dart';
import 'package:provider/provider.dart';

/// Animated cart control stacked at the bottom-right of the product image.
///
/// Starts as a small circular "+" button. Once tapped, it expands to the LEFT
/// into an outlined pill-shaped [ - | count | + ] controller overlaying top of product name.
/// When the count reaches zero, it collapses back to the circular "+" icon.
class CartAddButton extends StatelessWidget {
  final int productId;
  final String productName;
  final String imageUrl;
  final double unitPrice;

  const CartAddButton({
    super.key,
    required this.productId,
    required this.productName,
    required this.imageUrl,
    required this.unitPrice,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<LocalCartController>(
      builder: (context, cart, _) {
        final qty = cart.getQuantity(productId);
        final primaryColor = Theme.of(context).primaryColor;

        if (qty > 0) {
          // ── Expanded outlined controller expanding to the left ──
          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: primaryColor,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Minus button
                _OutlinedPillButton(
                  icon: Icons.remove_rounded,
                  color: primaryColor,
                  onTap: () => cart.decreaseItem(productId),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    transitionBuilder: (child, anim) =>
                        ScaleTransition(scale: anim, child: child),
                    child: Text(
                      '$qty',
                      key: ValueKey<int>(qty),
                      style: TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),

                // Plus button
                _OutlinedPillButton(
                  icon: Icons.add_rounded,
                  color: primaryColor,
                  onTap: () => cart.addItem(
                    productId: productId,
                    name: productName,
                    imageUrl: imageUrl,
                    unitPrice: unitPrice,
                  ),
                ),
              ],
            ),
          );
        }

        // ── Single circular + button ──
        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => cart.addItem(
              productId: productId,
              name: productName,
              imageUrl: imageUrl,
              unitPrice: unitPrice,
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: primaryColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
            ),
          ),
        );
      },
    );
  }
}

/// Legacy controller wrapper maintained for backwards compatibility.
class CartControlWidget extends StatelessWidget {
  final int productId;
  final String productName;
  final String imageUrl;
  final double unitPrice;

  const CartControlWidget({
    super.key,
    required this.productId,
    required this.productName,
    required this.imageUrl,
    required this.unitPrice,
  });

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

// ────────────────────── Private helpers ──────────────────────

class _OutlinedPillButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _OutlinedPillButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Icon(icon, color: color, size: 18),
        ),
      ),
    );
  }
}
