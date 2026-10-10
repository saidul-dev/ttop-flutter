import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custome_drawer.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/domain/models/login_auth_data.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/screens/auth_screen_login.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/screens/checkout_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/controllers/product_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/controllers/seller_product_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/controllers/product_details_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/domain/models/item_place_order_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/bottom_cart_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/product_image_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/product_specification_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/product_title_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/promise_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/related_product_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/review_and_specification_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/shop_info_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/youtube_video_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/shimmers/product_details_shimmer.dart';
import 'package:flutter_sixvalley_ecommerce/features/shop/screens/shop_screen.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/title_row_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/shop/widgets/shop_product_view_list.dart';
import 'package:provider/provider.dart';

class ProductDetails extends StatefulWidget {
  final int? productId;
  final String? slug;
  final bool isFromWishList;
  const ProductDetails({super.key, required this.productId,  this.slug = '', this.isFromWishList = false});

  @override
  State<ProductDetails> createState() => _ProductDetailsState();
}

class _ProductDetailsState extends State<ProductDetails> {
  int _quantity = 1;

  double discountPriceWithQuantity = 0;
  double priceWithQuantity = 0;

  Size widgetSize = const Size(100, 400);

  _loadData( BuildContext context) async{
    Provider.of<ProductDetailsController>(context, listen: false).getProductDetails(context, widget.productId.toString());
  }

  @override
  void initState() {
    Provider.of<ProductDetailsController>(context, listen: false).selectReviewSection(false, isUpdate: false);

    _quantity = 1;
    _loadData(context);
    super.initState();
  }




  @override
  Widget build(BuildContext context) {
    ScrollController scrollController = ScrollController();
    return Scaffold(
      appBar: CustomAppBar(title: getTranslated('product_details', context)),
      drawer: CustomDrawer(),

      body: RefreshIndicator(onRefresh: () async => _loadData(context),
        child: Consumer<ProductDetailsController>(
          builder: (context, details, child) {

            if(details.productDetails != null) {
              bool _isLoggedIn = Provider.of<AuthController>(context, listen: false).isLoggedIn();
              UserData? _userData = Provider.of<AuthController>(context, listen: false).userData;
              bool isPaid = _isLoggedIn && _userData?.paymentStatus == 'paid';
              bool isPackage = details.productDetails!.productDetails?.packageId != null;

              if(isPackage) {
                discountPriceWithQuantity = 0;
                priceWithQuantity =  double.tryParse(details.productDetails!.productDetails!.regularPrice!)!;
              } else {
                discountPriceWithQuantity =  details.productDetails?.productDetails?.discountPrice != null && double.parse(details.productDetails?.productDetails?.discountPrice ?? '0') > 0 ?
                double.tryParse(isPaid ? details.productDetails!.productDetails!.discountPrice! : '0')! * _quantity! : 0;
                priceWithQuantity =  double.tryParse( isPaid ? details.productDetails!.productDetails!.regularPrice! :  details.productDetails!.productDetails!.maxRetailPrice!)! * _quantity!;
              }
            }



            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: !details.isDetails?
              Column(children: [

                ProductImageWidget(productModel: details.productDetails),


                ProductTitleWidget(productModel: details.productDetails, averageRatting:  "0", quantity: _quantity),

                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: Dimensions.paddingSizeSmall),
                  child: Row(
                    children: [
                      // Decrement Button
                      IconButton(
                        onPressed: () {
                          setState(() {
                            if (_quantity > 1) {
                              _quantity--;
                            }
                          });
                        },
                        icon: Icon(
                          Icons.remove,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),

                      // Quantity Display
                      Text(
                        '$_quantity',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      // Increment Button
                      IconButton(
                        onPressed: () {
                          print("===Package==>>${details.productDetails!.productDetails?.packageId}");
                          if(details.productDetails!.productDetails?.packageId != null) {
                            showCustomSnackBar('প্যাকেজের জন্য পরিমাণ প্রয়োজনীয় নয়।', context, isToaster: true);
                          } else {
                            setState(() {
                              _quantity++;
                            });
                          }
                        },
                        icon: Icon(
                          Icons.add,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),


                Container(
                  margin: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
                  child: ProductSpecificationWidget(
                    productSpecification: details.productDetails?.productDetails?.productDetails ?? '',
                  ),
                ),

                const SizedBox(height: Dimensions.paddingSizeDefault),




                // Column(children: [
                //
                //   ProductTitleWidget(productModel: details.productDetails,
                //       averageRatting: details.productDetailsModel?.averageReview?? "0"),
                //
                //
                //
                //   const ReviewAndSpecificationSectionWidget(),
                //
                //
                //   details.isReviewSelected?
                //   Column(children: [
                //
                //
                // _ProductDetailsProductListWidget(scrollController: scrollController),
                //
                //
                //   ]):
                //
                //   Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                //     (details.productDetailsModel?.details != null && details.productDetailsModel!.details!.isNotEmpty) ?
                //     Container(
                //       margin: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
                //       padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                //       child: ProductSpecificationWidget(
                //         productSpecification: details.productDetailsModel!.details ?? '',
                //       ),
                //     ) : const SizedBox(),
                //
                //     (details.productDetailsModel?.videoUrl != null && details.isValidYouTubeUrl(details.productDetailsModel!.videoUrl!))?
                //     YoutubeVideoWidget(url: details.productDetailsModel!.videoUrl):const SizedBox(),
                //
                //
                //     // (details.productDetailsModel != null ) ?
                //     // ShopInfoWidget(sellerId: details.productDetailsModel!.addedBy == 'seller'? details.productDetailsModel!.userId.toString() : "0") : const SizedBox.shrink(),
                //     // const SizedBox(height: Dimensions.paddingSizeLarge,),
                //
                //     Container(padding: const EdgeInsets.only(top: Dimensions.paddingSizeLarge, bottom: Dimensions.paddingSizeDefault),
                //         decoration: BoxDecoration(color: Theme.of(context).cardColor),
                //         child: const PromiseWidget()),
                //
                     _ProductDetailsProductListWidget(scrollController: scrollController),
                //
                //
                //
                //   ],),
                // ],),
              ],
              ):
              const ProductDetailsShimmer(),
            );
          },
        ),
      ),

      bottomNavigationBar: Consumer<ProductDetailsController>(
        builder: (context, details, child) {
          return !details.isDetails ? BottomBarButton(
            onPlaceOrder: () {
              bool isLoggedIn = Provider.of<AuthController>(context, listen: false).isLoggedIn();

              if(!isLoggedIn) {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const AuthScreen()));
              }else {
                Navigator.push(context, MaterialPageRoute(builder: (_) => CheckoutScreen(
                    itemPlaceOrderModel: ItemPlaceOrderModel(
                        price:  discountPriceWithQuantity > 0 ? discountPriceWithQuantity : priceWithQuantity,
                        quantity: _quantity,
                        itemId: widget.productId,
                        isPackage: details.productDetails!.productDetails?.package != null,
                    ),
                    fromProductDetails: true,
                    quantity: _quantity,
                    totalOrderAmount: 0, shippingFee: 0, discount: 0,
                    tax: 0, onlyDigital: false, hasPhysical: true)));
              }

            },
          ) : const SizedBox();
        }
      ),
    );
  }
}


class BottomBarButton extends StatelessWidget {
  final VoidCallback onPlaceOrder;

  const BottomBarButton({
    super.key,
    required this.onPlaceOrder,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final primaryColor = Theme.of(context).primaryColor;

    return Container(
      height: 62 + bottomInset,
      padding: EdgeInsets.only(
        left: Dimensions.paddingSizeDefault,
        right: Dimensions.paddingSizeDefault,
        top: 8,
        bottom: 8 + bottomInset,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPlaceOrder,
          borderRadius: BorderRadius.circular(14),
          child: Ink(
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.shopping_cart_checkout_rounded, color: Colors.white, size: 22),
                SizedBox(width: 8),
                Text(
                  "অর্ডার প্লেস করুন",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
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
class _ProductDetailsProductListWidget extends StatelessWidget {
  const _ProductDetailsProductListWidget({
    required this.scrollController,
  });

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductDetailsController>(
        builder: (context, productDetailsController, _) {
          return Column(children: [

            // Padding(padding: const EdgeInsets.symmetric(horizontal : Dimensions.paddingSizeSmall),
            //   child: ShopProductViewList(
            //     scrollController: scrollController, sellerId: productDetailsController.productDetailsModel!.userId!)),

            Consumer<ProductController>(
              builder: (context, productController,_) {
                return (productDetailsController.productDetails != null && productDetailsController.productDetails!.relatedProducts!.isNotEmpty)?Padding(padding: const EdgeInsets.symmetric(
                    vertical: Dimensions.paddingSizeExtraSmall),
                    child: TitleRowWidget(title: getTranslated('related_products', context), isDetailsPage: true)): const SizedBox();
              }
            ),

            const SizedBox(height: 5),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
              child: RelatedProductWidget(),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
          ]);
        }
    );
  }
}
