import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_image_widget.dart';
import 'package:flutter_sixvalley_ecommerce/di_container.dart';
import 'package:flutter_sixvalley_ecommerce/features/catalog/domain/models/catalog_page_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/catalog/screens/product_search_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/catalog/widgets/catalog_product_grid.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';

/// A category's products (its sub-categories' included), with its sub-categories as chips on top.
class CategoryProductsScreen extends StatelessWidget {
  final int categoryId;
  final String categoryName;

  const CategoryProductsScreen({super.key, required this.categoryId, required this.categoryName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        elevation: 1,
        shadowColor: Theme.of(context).primaryColor.withOpacity(0.1),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: Text(
          categoryName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: robotoBold.copyWith(
            fontSize: Dimensions.fontSizeLarge,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'প্রোডাক্ট খুঁজুন',
            icon: Icon(Icons.search_rounded, color: Theme.of(context).primaryColor),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProductSearchScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: CatalogProductGrid(
          fetch: (page, sort) => sl<CatalogRepository>().getCategoryProducts(categoryId, page: page, sort: sort),
          emptyText: 'এই ক্যাটাগরিতে এখনো কোনো প্রোডাক্ট নেই',
          headerBuilder: (context, firstPage) => firstPage.children.isEmpty
              ? const SizedBox.shrink()
              : _SubCategoryChips(subCategories: firstPage.children),
        ),
      ),
    );
  }
}

class _SubCategoryChips extends StatelessWidget {
  final List<CatalogCategory> subCategories;
  const _SubCategoryChips({required this.subCategories});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(
          Dimensions.paddingSizeDefault,
          Dimensions.paddingSizeSmall,
          Dimensions.paddingSizeDefault,
          0,
        ),
        itemCount: subCategories.length,
        separatorBuilder: (_, __) => const SizedBox(width: Dimensions.paddingSizeSmall),
        itemBuilder: (context, index) {
          final sub = subCategories[index];
          return ActionChip(
            avatar: sub.image == null
                ? null
                : ClipOval(child: CustomImageWidget(image: sub.image!, width: 24, height: 24, fit: BoxFit.cover)),
            label: Text(sub.name, style: textMedium.copyWith(fontSize: Dimensions.fontSizeSmall)),
            backgroundColor: Theme.of(context).primaryColor.withOpacity(0.06),
            side: BorderSide(color: Theme.of(context).primaryColor.withOpacity(0.25)),
            shape: const StadiumBorder(),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CategoryProductsScreen(categoryId: sub.id, categoryName: sub.name),
              ),
            ),
          );
        },
      ),
    );
  }
}
