import 'dart:async';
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

class FeaturedProductWidget extends StatefulWidget {
  const FeaturedProductWidget({super.key});

  @override
  State<FeaturedProductWidget> createState() => _FeaturedProductWidgetState();
}

class _FeaturedProductWidgetState extends State<FeaturedProductWidget> {
  static const Duration _autoSlideInterval = Duration(seconds: 3);

  Timer? _autoSlideTimer;
  int _currentIndex = 0;
  Offset _enterBeginOffset = const Offset(0, 1);

  @override
  void initState() {
    super.initState();
    _startAutoSlideTimer();
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    super.dispose();
  }

  void _startAutoSlideTimer() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = Timer.periodic(_autoSlideInterval, (_) {
      if (!mounted) return;
      final products = Provider.of<ProductController>(context, listen: false).featuredProductList;
      if (products == null || products.length <= 1) return;

      setState(() {
        _enterBeginOffset = const Offset(0, 1);
        _currentIndex = (_currentIndex + 1) % products.length;
      });
    });
  }

  void _stepHorizontal(int delta, int total) {
    if (total <= 1) return;
    setState(() {
      _enterBeginOffset = delta > 0 ? const Offset(1, 0) : const Offset(-1, 0);
      _currentIndex = (_currentIndex + delta + total) % total;
    });
    _startAutoSlideTimer();
  }

  void _handleHorizontalDragEnd(DragEndDetails details, int total) {
    final double velocity = details.primaryVelocity ?? 0;
    if (velocity.abs() < 120) return;
    if (velocity < 0) {
      _stepHorizontal(1, total);
    } else {
      _stepHorizontal(-1, total);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductController>(
      builder: (context, productController, _) {
        final List<ProductData>? products = productController.featuredProductList;
        if (products == null) {
          return const SliderProductShimmerWidget();
        }
        if (products.isEmpty) {
          return const SizedBox.shrink();
        }

        final int safeIndex = _currentIndex % products.length;
        final double cardWidth = (MediaQuery.of(context).size.width * 0.64).clamp(210.0, 290.0);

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
                        // NOTE: Section title string can be updated anytime without affecting API bindings.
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
                          getTranslated('your_trusted_reseller_shop', context) ?? '',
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

            const SizedBox(height: Dimensions.paddingSizeExtraSmall),

            // Horizontal-only GestureDetector ensures HomePage vertical ScrollView is never hijacked.
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragEnd: (details) => _handleHorizontalDragEnd(details, products.length),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ClipRect(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 420),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (Widget child, Animation<double> animation) {
                        final bool isIncoming = (child.key as ValueKey<int>?)?.value == safeIndex;
                        final Offset beginOffset = isIncoming
                            ? _enterBeginOffset
                            : Offset(-_enterBeginOffset.dx, -_enterBeginOffset.dy);
                        final Animation<Offset> slideAnimation = Tween<Offset>(
                          begin: beginOffset,
                          end: Offset.zero,
                        ).animate(animation);

                        return SlideTransition(
                          position: slideAnimation,
                          child: FadeTransition(
                            opacity: animation,
                            child: child,
                          ),
                        );
                      },
                      child: SizedBox(
                        key: ValueKey<int>(safeIndex),
                        width: cardWidth,
                        child: ProductWidget(
                          productModel: products[safeIndex],
                          productNameLine: 1,
                        ),
                      ),
                    ),
                  ),

                  if (products.length > 1)
                    Positioned(
                      left: 6,
                      child: _CarouselNavButton(
                        icon: Icons.chevron_left_rounded,
                        onTap: () => _stepHorizontal(-1, products.length),
                      ),
                    ),

                  if (products.length > 1)
                    Positioned(
                      right: 6,
                      child: _CarouselNavButton(
                        icon: Icons.chevron_right_rounded,
                        onTap: () => _stepHorizontal(1, products.length),
                      ),
                    ),
                ],
              ),
            ),

            if (products.length > 1) ...[
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(products.length, (idx) {
                  final bool isSelected = idx == safeIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    height: 6,
                    width: isSelected ? 16 : 6,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Theme.of(context).primaryColor
                          : Theme.of(context).primaryColor.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _CarouselNavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CarouselNavButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).cardColor.withOpacity(0.9),
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            icon,
            size: 20,
            color: Theme.of(context).primaryColor,
          ),
        ),
      ),
    );
  }
}
