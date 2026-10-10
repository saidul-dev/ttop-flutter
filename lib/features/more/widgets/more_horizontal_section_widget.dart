// import 'package:flutter/material.dart';
// import 'package:flutter_sixvalley_ecommerce/features/more/widgets/square_item_widget.dart';
// import 'package:flutter_sixvalley_ecommerce/helper/responsive_helper.dart';
// import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
// import 'package:flutter_sixvalley_ecommerce/features/cart/controllers/cart_controller.dart';
// import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
// import 'package:flutter_sixvalley_ecommerce/features/profile/controllers/profile_contrroller.dart';
// import 'package:flutter_sixvalley_ecommerce/features/splash/controllers/splash_controller.dart';
// import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
// import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
// import 'package:flutter_sixvalley_ecommerce/features/cart/screens/cart_screen.dart';
// import 'package:flutter_sixvalley_ecommerce/features/banner/screens/offers_product_list_screen.dart';
// import 'package:provider/provider.dart';
//
// class MoreHorizontalSection extends StatelessWidget {
//   const MoreHorizontalSection({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     bool isGuestMode = !Provider.of<AuthController>(context, listen: false).isLoggedIn();
//     return Consumer<ProfileController>(
//       builder: (context, profileProvider,_) {
//         return SizedBox(height: ResponsiveHelper.isTab(context)? 135 :130,
//           child: Padding(padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
//             child: Center(child: ListView(scrollDirection:Axis.horizontal,
//                   shrinkWrap: true,
//                   physics: const BouncingScrollPhysics(), children: [
//                    // if(Provider.of<SplashController>(context, listen: false).configModel!.activeTheme != "theme_fashion")
//                     SquareButtonWidget(image: Images.offerIcon, title: getTranslated('offers', context),
//                       navigateTo: const OfferProductListScreen(),count: 0,hasCount: false,),
//
//
//                     SquareButtonWidget(image: Images.cartImage, title: getTranslated('cart', context),
//                       navigateTo: const CartScreen(),
//                       count: Provider.of<CartController>(context,listen: false).cartList.length, hasCount: true,),
//
//                   ]),
//             ),
//           ),
//         );
//       }
//     );
//   }
// }
