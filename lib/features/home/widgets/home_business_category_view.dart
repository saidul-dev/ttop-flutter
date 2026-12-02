import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/widgets/business_category_widget.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';

class _BusinessCategoryItem {
  final String name;
  final IconData icon;

  const _BusinessCategoryItem({
    required this.name,
    required this.icon,
  });
}

class CategoryGrid extends StatelessWidget {
  final Function(int) onCategoryTap;

  const CategoryGrid(this.onCategoryTap, {super.key});

  static const List<_BusinessCategoryItem> _categories = [
    _BusinessCategoryItem(name: 'অনলাইন শপ', icon: Icons.shopping_cart_outlined),
    _BusinessCategoryItem(name: 'টিটপ প্রোডাক্ট', icon: Icons.inventory_2_outlined),
    _BusinessCategoryItem(name: 'রিসেলিং প্রোডাক্ট', icon: Icons.autorenew_rounded),
    _BusinessCategoryItem(name: 'ভেন্ডর শীপ প্রোডাক্ট', icon: Icons.business_center_outlined),
    _BusinessCategoryItem(name: 'লোকেল দোকান', icon: Icons.storefront_outlined),
    _BusinessCategoryItem(name: 'ডিলার', icon: Icons.handshake_outlined),
    _BusinessCategoryItem(name: 'অ্যাজেন্ট ডিলার', icon: Icons.support_agent_rounded),
    _BusinessCategoryItem(name: 'ফাউন্ডার শেয়ার', icon: Icons.pie_chart_outline_rounded),
    _BusinessCategoryItem(name: 'টিটপ সুপার শপ', icon: Icons.local_mall_outlined),
    _BusinessCategoryItem(name: 'কুরিয়ার সার্ভিস', icon: Icons.local_shipping_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        crossAxisSpacing: 4.0,
        mainAxisSpacing: 6.0,
        childAspectRatio: 0.68,
      ),
      itemCount: _categories.length,
      itemBuilder: (context, index) {
        final item = _categories[index];
        return BusinessCategoryWidget(
          name: item.name,
          icon: item.icon,
          onTap: () => onCategoryTap(index),
        );
      },
    );
  }
}
