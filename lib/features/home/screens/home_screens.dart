import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custome_drawer.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/title_row_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/banner/controllers/banner_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/banner/widgets/banners_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/catalog/widgets/home_search_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/controllers/category_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/widgets/category_list_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/widgets/featured_product_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/widgets/home_business_category_view.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/widgets/social_quick_links_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/notice/controllers/notice_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/notice/widgets/home_notice_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/controllers/product_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/enums/product_type.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/widgets/products_list_widget.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:provider/provider.dart';


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();

  static Future<void> loadData(bool reload) async {
    // await Provider.of<ShopController>(Get.context!, listen: false).getTopSellerList(reload, 1, type: "top");
    //
    // UserData? _userData = Provider.of<AuthController>(context, listen: false).userData;
    //
    // Provider.of<WalletController>(Get.context!, listen: false).getTransactionPointList(_userData?.id ?? 0);

    Provider.of<NoticeController>(Get.context!, listen: false).getNotices();

    Provider.of<BannerController>(Get.context!, listen: false).getBannerList(reload);

    Provider.of<ProductController>(Get.context!, listen: false).getFeaturedProductList('1', reload: reload);

    Provider.of<CategoryController>(Get.context!, listen: false).getCategoryList(reload);

    Provider.of<ProductController>(Get.context!, listen: false).getLatestProductList(1, reload: reload);


    // await Provider.of<CartController>(Get.context!, listen: false).getCartData(Get.context!);
    //
    // await Provider.of<ProductController>(Get.context!, listen: false).getHomeCategoryProductList(reload);


    // await Provider.of<ProductController>(Get.context!, listen: false).getLProductList('1', reload: reload);
    // await Provider.of<ProductController>(Get.context!, listen: false).getRecommendedProduct();
    // if(Provider.of<AuthController>(Get.context!, listen: false).isLoggedIn()){
    //   await  Provider.of<ProfileController>(Get.context!, listen: false).getUserInfo(Get.context!);
    // }

  }

}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();

  final GlobalKey _necessaryProductsKey = GlobalKey();
  final GlobalKey _adminProductsKey = GlobalKey();


  void scrollToNecessaryProducts() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final RenderBox? renderBox = _necessaryProductsKey.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null) {
        final offset = renderBox.localToGlobal(Offset.zero).dy + _scrollController.offset - 50;
        _scrollController.animateTo(
          offset - kToolbarHeight, // Adjust for app bar height
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void scrollToAdminProducts() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final RenderBox? renderBox = _adminProductsKey.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null) {
        final offset = renderBox.localToGlobal(Offset.zero).dy + _scrollController.offset - 50;
        _scrollController.animateTo(
          offset - kToolbarHeight, // Adjust for app bar height
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }



  void passData(int index, String title) {
    index = index;
    title = title;
  }

  bool singleVendor = false;
  @override
  void initState() {
    super.initState();
    // Defer data loading until after the first frame so controller
    // notifyListeners() calls don't fire while the widget tree is building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      HomePage.loadData(false);
    });
  }


  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: const CustomAppBar(title: 'Ttop', showAuthAction: true),
      drawer: CustomDrawer(),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await HomePage.loadData(true);
          },
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product search
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                    const HomeSearchBarWidget(),

                    // Admin notices (admin panel → Notice; only the ones turned on)
                    const HomeNoticeWidget(),

                    // 1. Hero Banner Slider
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                    const BannersWidget(),
                    const SizedBox(height: Dimensions.paddingSizeSmall),

                    // 2. TTOP Package Products
                    SizedBox(
                      key: _adminProductsKey,
                      child: const FeaturedProductWidget(),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeDefault),

                    // 3. Static 4-Item Social & App Quick-Links Row
                    const SocialQuickLinksWidget(),
                    const SizedBox(height: Dimensions.paddingSizeDefault),

                    // 4. Static 10-Item Business Category Grid (2x5)
                    CategoryGrid((int index) {
                      if (index == 1) {
                        scrollToAdminProducts();
                      } else if (index == 2) {
                        scrollToNecessaryProducts();
                      } else {
                        showCustomSnackBar('Coming Soon...', context, isError: false);
                      }
                    }),
                    const SizedBox(height: Dimensions.paddingSizeDefault),

                    // 5. Popular Categories (up to 30 circular items + View All)
                    const CategoryListWidget(isHomePage: true),
                    const SizedBox(height: Dimensions.paddingSizeDefault),

                    // 6. Vendor / Necessary Products
                    TitleRowWidget(title: getTranslated('your_nessery_products', context)),
                    Consumer<ProductController>(
                      builder: (ctx, prodProvider, child) {
                        return Container(
                          key: _necessaryProductsKey,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.onSecondaryContainer,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: Dimensions.paddingSizeSmall,
                                ),
                                child: ProductListWidget(
                                  isHomePage: false,
                                  productType: ProductType.newArrival,
                                  scrollController: _scrollController,
                                ),
                              ),
                              const SizedBox(height: Dimensions.homePagePadding),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SliverDelegate extends SliverPersistentHeaderDelegate {
  Widget child;
  double height;
  SliverDelegate({required this.child, this.height = 70});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  double get maxExtent => height;

  @override
  double get minExtent => height;

  @override
  bool shouldRebuild(SliverDelegate oldDelegate) {
    return oldDelegate.maxExtent != height || oldDelegate.minExtent != height || child != oldDelegate.child;
  }
}
