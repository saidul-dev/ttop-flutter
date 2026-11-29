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

  static const List<BoxShadow> _buttonShadow = [
    BoxShadow(
      color: Color(0x24000000),
      blurRadius: 6,
      spreadRadius: 0.5,
      offset: Offset(0, 2),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color brandRed = isDark
        ? const Color(0xFFEC1C24)
        : Theme.of(context).primaryColor;

    return Consumer<LocalCartController>(
      builder: (context, cart, _) {
        final qty = cart.getQuantity(productId);

        if (qty > 0) {
          // ── Expanded outlined controller expanding to the left ──
          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: brandRed,
                width: 1.5,
              ),
              boxShadow: _buttonShadow,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Minus button
                _OutlinedPillButton(
                  icon: Icons.remove_rounded,
                  color: brandRed,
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
                        color: brandRed,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),

                // Plus button
                _OutlinedPillButton(
                  icon: Icons.add_rounded,
                  color: brandRed,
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
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: brandRed,
                  width: 1.5,
                ),
                boxShadow: _buttonShadow,
              ),
              child: Icon(Icons.add_rounded, color: brandRed, size: 21),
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
