import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/widgets/business_category_widget.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';

class CategoryGrid extends StatelessWidget {

  final Function(int) onCategoryTap;

  CategoryGrid(this.onCategoryTap);

  final List<Map<String, dynamic>> categories = [
    {'name': 'অনলাইন শপ', 'icon': Icons.shopping_cart_outlined},
    {'name': 'টিটিপ প্রডাক্ট', 'icon': Icons.device_hub},
    {'name': 'রিসেলিং প্রডাক্ট', 'icon': Icons.refresh},
    {'name': 'ক্রাউড বিজনেস', 'icon': Icons.people},
    {'name': 'বাসা ভাড়া, রেন্ট এ কার', 'icon': Icons.directions_car},
    {'name': 'ইনকাম রিভিউ', 'icon': Icons.attach_money},
    {'name': 'টি টপ ভাইরাল ভিডিও শপ', 'icon': Icons.videocam},
    {'name': 'ফুড এবং গ্রোসারি', 'icon': Icons.shopping_basket},
    {'name': 'হোটেল অ্যান্ড রিসোর্ট বুকিং', 'icon': Icons.hotel},
    {'name': 'কুরিয়ার সার্ভিস', 'icon': Icons.local_shipping},

    // {'name': 'এগ্রো সিড এবং ইনডোর প্ল্যান্ট প্রোগ্রাম', 'icon': Icons.grass},
    // {'name': 'ফুড সাপ্লিমেন্ট এন্ড অর্গানিক ফুড', 'icon': Icons.fastfood},
    // {'name': 'লোকাল আউটলেট ডিলার', 'icon': Icons.storefront},
    // {'name': 'ই-বুক এবং ই-প্রোডাক্ট', 'icon': Icons.book},
    // {'name': 'পুরাতন মালামাল বিক্রি', 'icon': Icons.restore_from_trash},
    // {'name': 'বিজ্ঞাপন বিজ্ঞপ্তি', 'icon': Icons.notifications},
    // {'name': 'ই-কমার্স ভেন্ডরশিপ', 'icon': Icons.business_center},
  ];

  @override
  Widget build(BuildContext context) {
    return  ConstrainedBox(
      constraints: const BoxConstraints(
        maxHeight: 230, minHeight: 200,
      ),
      child: Column(
        children: [
          GridView.builder(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              crossAxisSpacing: 1.0,
              mainAxisSpacing: 1.0,
              childAspectRatio: 0.70,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              return BusinessCategoryWidget(
                name: categories[index]['name']!,
                icon: categories[index]['icon'],
                onTap: () {
                  onCategoryTap(index);
                  // Handle category tap here
                  print('Tapped on ${categories[index]['name']}');
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
