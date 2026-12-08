import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/di_container.dart';
import 'package:flutter_sixvalley_ecommerce/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/catalog/widgets/catalog_product_grid.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';

/// Product search (Bangla or English) by name, code, keywords or category. Searches as you type.
class ProductSearchScreen extends StatefulWidget {
  const ProductSearchScreen({super.key});

  @override
  State<ProductSearchScreen> createState() => _ProductSearchScreenState();
}

class _ProductSearchScreenState extends State<ProductSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => _search(value));
    setState(() {}); // show / hide the clear button
  }

  void _search(String value) {
    _debounce?.cancel();
    final query = value.trim();
    if (query != _query && mounted) setState(() => _query = query);
  }

  void _clear() {
    _controller.clear();
    _search('');
  }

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
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: Dimensions.paddingSizeDefault),
          child: TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: _onChanged,
            onSubmitted: _search,
            style: textRegular.copyWith(fontSize: Dimensions.fontSizeDefault),
            decoration: InputDecoration(
              hintText: 'প্রোডাক্ট খুঁজুন...',
              hintStyle: textRegular.copyWith(
                fontSize: Dimensions.fontSizeDefault,
                color: Theme.of(context).hintColor,
              ),
              prefixIcon: Icon(Icons.search_rounded, color: Theme.of(context).hintColor),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(icon: const Icon(Icons.close_rounded, size: 18), onPressed: _clear),
              isDense: true,
              filled: true,
              fillColor: Theme.of(context).primaryColor.withOpacity(0.05),
              contentPadding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: _query.isEmpty
            ? _buildHint(context)
            : CatalogProductGrid(
                key: ValueKey(_query),
                fetch: (page, sort) => sl<CatalogRepository>().searchProducts(_query, page: page, sort: sort),
                emptyText: '"$_query" এর জন্য কোনো প্রোডাক্ট পাওয়া যায়নি',
                headerBuilder: (context, firstPage) => firstPage.anyWord
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(
                          Dimensions.paddingSizeDefault,
                          Dimensions.paddingSizeSmall,
                          Dimensions.paddingSizeDefault,
                          0,
                        ),
                        child: Text(
                          'সব শব্দ মেলে এমন প্রোডাক্ট নেই, যেকোনো শব্দ মেলে এমন প্রোডাক্ট দেখানো হচ্ছে।',
                          style: textRegular.copyWith(
                            fontSize: Dimensions.fontSizeSmall,
                            color: Theme.of(context).hintColor,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
      ),
    );
  }

  Widget _buildHint(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeExtraLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.manage_search_rounded, size: 64, color: Theme.of(context).hintColor),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Text(
              'প্রোডাক্টের নাম, কোড বা ক্যাটাগরি লিখুন\n(বাংলা বা ইংরেজি)',
              textAlign: TextAlign.center,
              style: textRegular.copyWith(color: Theme.of(context).hintColor),
            ),
          ],
        ),
      ),
    );
  }
}
