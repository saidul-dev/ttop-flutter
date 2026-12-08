import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/product_widget.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/api_response.dart';
import 'package:flutter_sixvalley_ecommerce/features/catalog/domain/models/catalog_page_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/data/model/admin_product_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/responsive_helper.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

typedef CatalogFetch = Future<ApiResponse> Function(int page, String? sort);

/// Product grid for a catalogue query: loads page by page as you scroll, with pull-to-refresh,
/// a product count, a sort menu, and loading / empty / error states.
/// Give it a new key to start over (e.g. when the search text changes).
class CatalogProductGrid extends StatefulWidget {
  final CatalogFetch fetch;
  final String emptyText;

  /// Shown above the grid once the first page has loaded (e.g. sub-categories).
  final Widget Function(BuildContext context, CatalogPage firstPage)? headerBuilder;

  const CatalogProductGrid({
    super.key,
    required this.fetch,
    required this.emptyText,
    this.headerBuilder,
  });

  @override
  State<CatalogProductGrid> createState() => _CatalogProductGridState();
}

class _CatalogProductGridState extends State<CatalogProductGrid> {
  final ScrollController _scrollController = ScrollController();
  final List<ProductData> _products = [];
  CatalogPage? _firstPage;
  int _page = 0;
  int _lastPage = 1;
  int _total = 0;
  bool _loading = false;
  bool _failed = false;
  String? _sort;

  /// Bumped on every reset, so a slow response for an old query or sort is dropped.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _load(reset: true);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      _load();
    }
  }

  Future<void> _load({bool reset = false}) async {
    if (reset) {
      _generation++;
    } else if (_loading || _failed || _page >= _lastPage) {
      return;
    }
    final int generation = _generation;
    final int nextPage = reset ? 1 : _page + 1;

    setState(() {
      _loading = true;
      _failed = false;
    });

    final ApiResponse response = await widget.fetch(nextPage, _sort);
    if (!mounted || generation != _generation) return;

    final data = response.response?.statusCode == 200 ? response.response?.data : null;
    if (data is Map && data['data'] is Map) {
      final page = CatalogPage.fromJson((data['data'] as Map).cast<String, dynamic>());
      if (nextPage == 1) {
        // A fresh result starts at the top, with the count and sort row in view (the list could
        // otherwise keep an offset, e.g. while the keyboard resized the screen).
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _scrollController.hasClients) _scrollController.jumpTo(0);
        });
      }
      setState(() {
        if (nextPage == 1) {
          _products.clear();
          _firstPage = page;
        }
        _products.addAll(page.products);
        _page = page.currentPage;
        _lastPage = page.lastPage;
        _total = page.total;
        _loading = false;
      });
    } else {
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _changeSort(String sort) {
    if (sort == _sort) return;
    setState(() => _sort = sort);
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    _load(reset: true);
  }

  @override
  Widget build(BuildContext context) {
    final bool firstLoad = _products.isEmpty;

    return RefreshIndicator(
      onRefresh: () => _load(reset: true),
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (_firstPage != null && widget.headerBuilder != null)
            SliverToBoxAdapter(child: widget.headerBuilder!(context, _firstPage!)),
          SliverToBoxAdapter(child: _buildToolbar(context)),
          if (firstLoad && _loading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (firstLoad && _failed)
            SliverFillRemaining(hasScrollBody: false, child: _buildError(context))
          else if (firstLoad)
            SliverFillRemaining(hasScrollBody: false, child: _buildEmpty(context))
          else ...[
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
              sliver: SliverMasonryGrid.count(
                crossAxisCount: ResponsiveHelper.isTab(context) ? 3 : 2,
                mainAxisSpacing: Dimensions.paddingSizeSmall,
                crossAxisSpacing: Dimensions.paddingSizeSmall,
                childCount: _products.length,
                itemBuilder: (context, index) => ProductWidget(productModel: _products[index]),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeLarge),
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _failed
                        ? Center(
                            child: TextButton(
                              onPressed: () {
                                _failed = false;
                                _load();
                              },
                              child: const Text('আবার চেষ্টা করুন'),
                            ),
                          )
                        : const SizedBox.shrink(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildToolbar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Dimensions.paddingSizeDefault,
        Dimensions.paddingSizeSmall,
        Dimensions.paddingSizeExtraSmall,
        Dimensions.paddingSizeExtraSmall,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _firstPage == null ? '' : 'মোট $_total টি প্রোডাক্ট',
              style: textMedium.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                color: Theme.of(context).hintColor,
              ),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'সাজান',
            onSelected: _changeSort,
            itemBuilder: (context) => CatalogRepository.sorts.entries
                .map((e) => CheckedPopupMenuItem<String>(
                      value: e.key,
                      checked: e.key == _sort,
                      child: Text(e.value),
                    ))
                .toList(),
            child: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.sort_rounded, size: 18, color: Theme.of(context).primaryColor),
                  const SizedBox(width: 4),
                  Text(
                    CatalogRepository.sorts[_sort] ?? 'সাজান',
                    style: textMedium.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(Dimensions.paddingSizeExtraLarge),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 56, color: Theme.of(context).hintColor),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          Text(
            widget.emptyText,
            textAlign: TextAlign.center,
            style: textRegular.copyWith(color: Theme.of(context).hintColor),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.wifi_off_rounded, size: 56, color: Theme.of(context).hintColor),
        const SizedBox(height: Dimensions.paddingSizeSmall),
        Text(
          'প্রোডাক্ট লোড করা যায়নি',
          style: textRegular.copyWith(color: Theme.of(context).hintColor),
        ),
        TextButton(
          onPressed: () => _load(reset: true),
          child: const Text('আবার চেষ্টা করুন'),
        ),
      ],
    );
  }
}
