import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/catalog/screens/product_search_screen.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';

/// Search box on the home page; opens [ProductSearchScreen].
class HomeSearchBarWidget extends StatelessWidget {
  const HomeSearchBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
      child: Material(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProductSearchScreen()),
          ),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.25)),
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded, color: Theme.of(context).hintColor),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Text(
                  'প্রোডাক্ট খুঁজুন...',
                  style: textRegular.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: Theme.of(context).hintColor,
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
