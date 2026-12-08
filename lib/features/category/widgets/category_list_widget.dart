import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/title_row_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/catalog/screens/category_products_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/controllers/category_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/screens/all_categories_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/widgets/category_shimmer_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/widgets/category_widget.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:provider/provider.dart';

class CategoryListWidget extends StatelessWidget {
  final bool isHomePage;
  const CategoryListWidget({super.key, required this.isHomePage});

  @override
  Widget build(BuildContext context) {
    return Consumer<CategoryController>(
      builder: (context, categoryProvider, child) {
        final categories = categoryProvider.categoryList;
        final int displayCount = categories.length > 30 ? 30 : categories.length;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeExtraExtraSmall,
              ),
              child: TitleRowWidget(
                title: 'জনপ্রিয় ক্যাটাগরি',
                onTap: () {
                  if (categories.isNotEmpty) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AllCategoriesScreen()),
                    );
                  }
                },
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),

            categories.isNotEmpty
                ? GridView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: Dimensions.paddingSizeDefault,
                    ),
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 5,
                      crossAxisSpacing: 6.0,
                      mainAxisSpacing: 8.0,
                      childAspectRatio: 0.65,
                    ),
                    itemCount: displayCount,
                    itemBuilder: (BuildContext context, int index) {
                      final category = categories[index];
                      return InkWell(
                        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        onTap: category.id == null
                            ? null
                            : () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CategoryProductsScreen(
                                      categoryId: category.id!,
                                      categoryName: category.name ?? '',
                                    ),
                                  ),
                                ),
                        child: CategoryWidget(
                          category: category,
                          index: index,
                          length: displayCount,
                        ),
                      );
                    },
                  )
                : const CategoryShimmerWidget(),
          ],
        );
      },
    );
  }
}



