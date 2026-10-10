import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custome_drawer.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/title_row_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/screens/auth_screen_login.dart';
import 'package:flutter_sixvalley_ecommerce/features/banner/controllers/banner_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/banner/widgets/banners_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/controllers/category_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/widgets/category_list_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/widgets/cunstomer_affiliate_bar.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/widgets/featured_product_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/widgets/home_business_category_view.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/controllers/product_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/enums/product_type.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/widgets/products_list_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/controllers/splash_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/domain/models/config_model.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:flutter_sixvalley_ecommerce/theme/controllers/theme_controller.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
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
    HomePage.loadData(false);

    if(Provider.of<AuthController>(context, listen: false).isLoggedIn()) {

    }
    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    final ConfigModel? configModel = Provider.of<SplashController>(context, listen: false).configModel;

    List<String?> types =[getTranslated('new_arrival', context),getTranslated('top_product', context),
      getTranslated('best_selling', context),  getTranslated('discounted_product', context)];

    return Scaffold(resizeToAvoidBottomInset: false,
      appBar: const CustomAppBar(title: 'asfsadf'),
      drawer: CustomDrawer(),
      body: SafeArea(child: RefreshIndicator(
        onRefresh: () async {
          await HomePage.loadData( true);
        },
        child: CustomScrollView(controller: _scrollController, slivers: [


          SliverToBoxAdapter(child:
            Consumer<SplashController>(
              builder: (context, announcement, _){
                return !Provider.of<AuthController>(context, listen: false).isLoggedIn() ? CunstomerAffiliateBar(
                  onAffiliateTap: () {
                    Navigator.pushAndRemoveUntil(Get.context!, MaterialPageRoute(builder: (_) => const AuthScreen()), (route) => false);
                  },
                  onCustomerTap: () {

                  },
                ) : const SizedBox();
              })
          ),



          SliverToBoxAdapter(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: Dimensions.paddingSizeDefault),
              const BannersWidget(),


              SizedBox(
                key: _adminProductsKey,
                child: const FeaturedProductWidget()),
              const SizedBox(height: Dimensions.paddingSizeDefault),


              CategoryGrid((int index) {
                if(index == 1) {
                  scrollToAdminProducts();
                } else if (index == 2) {
                  scrollToNecessaryProducts();
                } else {
                  showCustomSnackBar('Coming Soon...', context, isError: false);
                }
              }),
              const SizedBox(height: Dimensions.paddingSizeDefault),


              const CategoryListWidget(isHomePage: true),
              const SizedBox(height: Dimensions.paddingSizeDefault),



              TitleRowWidget(title: getTranslated('your_nessery_products', context)),

              Consumer<ProductController>(
                builder: (ctx,prodProvider,child) {
                  return Container(
                      key: _necessaryProductsKey,
                      decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.onSecondaryContainer),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        // Padding(padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeDefault, 0, Dimensions.paddingSizeSmall, 0),
                        //   child: Row(children: [
                        //     Expanded(child: Text(prodProvider.title == 'xyz' ? getTranslated('new_arrival',context)!:
                        //     prodProvider.title!, style: titleHeader)),
                        //     prodProvider.latestProductList != null ?
                        //     PopupMenuButton(
                        //       padding: const EdgeInsets.all(0),
                        //       itemBuilder: (context) {
                        //         return [
                        //
                        //           PopupMenuItem(
                        //             value: ProductType.newArrival,
                        //             child: Text(getTranslated('new_arrival',context)??'', style: textRegular.copyWith(
                        //               color: prodProvider.productType == ProductType.newArrival ? Theme.of(context).primaryColor :  Theme.of(context).textTheme.bodyLarge?.color,
                        //             )),
                        //           ),
                        //
                        //           PopupMenuItem(
                        //             value: ProductType.topProduct,
                        //             child: Text(getTranslated('top_product',context)??'', style: textRegular.copyWith(
                        //               color: prodProvider.productType == ProductType.topProduct ? Theme.of(context).primaryColor :  Theme.of(context).textTheme.bodyLarge?.color,
                        //             )),
                        //           ),
                        //
                        //           PopupMenuItem(
                        //             value: ProductType.bestSelling,
                        //             child: Text(getTranslated('best_selling',context)??'', style: textRegular.copyWith(
                        //               color: prodProvider.productType == ProductType.bestSelling ? Theme.of(context).primaryColor :  Theme.of(context).textTheme.bodyLarge?.color,
                        //             )),
                        //           ),
                        //
                        //           PopupMenuItem(
                        //             value: ProductType.discountedProduct,
                        //             child: Text(getTranslated('discounted_product',context)??'',  style: textRegular.copyWith(
                        //               color: prodProvider.productType == ProductType.discountedProduct ? Theme.of(context).primaryColor :  Theme.of(context).textTheme.bodyLarge?.color,
                        //             )),
                        //           ),
                        //         ];
                        //       },
                        //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall)),
                        //       child: Padding(padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeExtraSmall,
                        //           Dimensions.paddingSizeSmall,
                        //           Dimensions.paddingSizeExtraSmall,Dimensions.paddingSizeSmall ),
                        //           child: Image.asset(Images.dropdown, scale: 3)),
                        //       onSelected: (ProductType value) {
                        //         if(value == ProductType.newArrival){
                        //           Provider.of<ProductController>(context, listen: false).changeTypeOfProduct(value, types[0]);
                        //         }else if(value == ProductType.topProduct){
                        //           Provider.of<ProductController>(context, listen: false).changeTypeOfProduct(value, types[1]);
                        //         }else if(value == ProductType.bestSelling){
                        //           Provider.of<ProductController>(context, listen: false).changeTypeOfProduct(value, types[2]);
                        //         }else if(value == ProductType.discountedProduct){
                        //           Provider.of<ProductController>(context, listen: false).changeTypeOfProduct(value, types[3]);
                        //         }
                        //         Provider.of<ProductController>(context, listen: false).getLatestProductList(1, reload: true);
                        //       },
                        //     ) : const SizedBox()])),

                        Padding(padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                          child: ProductListWidget(
                            isHomePage: false,
                            productType: ProductType.newArrival,
                            scrollController: _scrollController
                          ),
                        ),

                        const SizedBox(height: Dimensions.homePagePadding)




                      ]
                    )
                  );
                }
              ),



            ],
            ),
          )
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
