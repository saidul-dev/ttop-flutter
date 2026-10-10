import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/data/model/admin_product_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_wishlist/controllers/local_wishlist_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_wishlist/models/local_wishlist_item.dart';
import 'package:provider/provider.dart';

class FavouriteButtonWidget extends StatefulWidget {
  final Color backgroundColor;
  final int? productId;
  final ProductData? productModel;
  final double? unitPrice;

  const FavouriteButtonWidget({
    super.key,
    this.backgroundColor = Colors.white,
    this.productId,
    this.productModel,
    this.unitPrice,
  });

  @override
  State<FavouriteButtonWidget> createState() => _FavouriteButtonWidgetState();
}

class _FavouriteButtonWidgetState extends State<FavouriteButtonWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 1.35), weight: 50),
      TweenSequenceItem(tween: Tween<double>(begin: 1.35, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutBack));
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  int? get _effectiveProductId =>
      widget.productId ?? widget.productModel?.id;

  double _resolveUnitPrice(BuildContext context) {
    if (widget.unitPrice != null) return widget.unitPrice!;
    final p = widget.productModel;
    if (p == null) return 0.0;
    final discount = double.tryParse(p.discountPrice ?? '0') ?? 0;
    if (discount > 0) return discount;
    final reg = double.tryParse(p.regularPrice ?? '0') ?? 0;
    if (reg > 0) return reg;
    return double.tryParse(p.maxRetailPrice ?? '0') ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final int? pid = _effectiveProductId;
    if (pid == null) return const SizedBox.shrink();

    final wishController = context.watch<LocalWishlistController>();
    final bool isSaved = wishController.isWishlisted(pid);

    return GestureDetector(
      onTap: () {
        _animController.forward(from: 0.0);

        final p = widget.productModel;
        final item = LocalWishlistItem(
          productId: pid,
          name: p?.name ?? 'Product #$pid',
          imageUrl: p?.imageFullUrl ?? '',
          unitPrice: _resolveUnitPrice(context),
          regularPrice: p?.regularPrice,
          maxRetailPrice: p?.maxRetailPrice,
          discountPrice: p?.discountPrice,
          packageId: p?.packageId,
          productData: p,
        );

        final bool added = wishController.toggleWishlist(item);

        showCustomSnackBar(
          added ? 'Added to wishlist' : 'Removed from wishlist',
          context,
          isError: !added,
        );
      },
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: widget.backgroundColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: isSaved
                    ? const Color(0xFFFF5050).withOpacity(0.3)
                    : Colors.black.withOpacity(0.1),
                blurRadius: 8,
                spreadRadius: 1,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, anim) => ScaleTransition(
              scale: anim,
              child: child,
            ),
            child: Icon(
              isSaved
                  ? CupertinoIcons.heart_fill
                  : CupertinoIcons.heart,
              key: ValueKey<bool>(isSaved),
              color: isSaved
                  ? const Color(0xFFFF5050)
                  : Theme.of(context).primaryColor,
              size: 18,
            ),
          ),
        ),
      ),
    );
  }
}
