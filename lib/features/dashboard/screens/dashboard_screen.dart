import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/dashboard/models/navigation_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/dashboard/widgets/dashboard_menu_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_cart/controllers/local_cart_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_cart/screens/local_cart_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/screens/checkout_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/domain/models/item_place_order_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/order/screens/order_screen.dart';
import 'package:flutter_sixvalley_ecommerce/helper/app_update_helper.dart';
import 'package:flutter_sixvalley_ecommerce/helper/network_info.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/controllers/splash_controller.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/features/dashboard/widgets/app_exit_card_widget.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/screens/home_screens.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_wishlist/screens/local_wishlist_screen.dart';
import 'package:provider/provider.dart';

class DashBoardScreen extends StatefulWidget {
  const DashBoardScreen({super.key});
  @override
  DashBoardScreenState createState() => DashBoardScreenState();
}

class DashBoardScreenState extends State<DashBoardScreen>
    with TickerProviderStateMixin {
  int _pageIndex = 0;
  late List<NavigationModel> _screens;
  final GlobalKey<ScaffoldMessengerState> _scaffoldKey = GlobalKey();
  final PageStorageBucket bucket = PageStorageBucket();

  bool singleVendor = false;

  // Animation controller for the cart bar slide-up
  late AnimationController _cartBarAnimController;
  late Animation<Offset> _cartBarSlideAnimation;
  late Animation<double> _cartBarFadeAnimation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppUpdateHelper.checkForUpdate(context);
    });
    if (Provider.of<AuthController>(context, listen: false).isLoggedIn()) {
      Provider.of<AuthController>(context, listen: false).getUserData();
      Provider.of<AuthController>(context, listen: false).getUserInfo();
    }

    final SplashController splashController =
        Provider.of<SplashController>(context, listen: false);
    singleVendor = splashController.configModel?.businessMode == "single";

    _screens = [
      NavigationModel(
        name: 'home',
        icon: Images.homeImage,
        screen: const HomePage(),
      ),
      NavigationModel(
        name: 'cart',
        icon: Images.cartArrowDownImage,
        screen: const LocalCartScreen(),
        showCartIcon: true,
      ),
      NavigationModel(
        name: 'orders',
        icon: Images.shoppingImage,
        screen: const OrderScreen(),
      ),
      NavigationModel(
        name: 'wishlist',
        icon: Images.wishImage,
        screen: const LocalWishlistScreen(),
      ),
    ];

    // Cart bar animation
    _cartBarAnimController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _cartBarSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _cartBarAnimController,
      curve: Curves.easeOutCubic,
    ));
    _cartBarFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _cartBarAnimController,
        curve: Curves.easeOut,
      ),
    );

    NetworkInfo.checkConnectivity(context);
  }

  @override
  void dispose() {
    _cartBarAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (val) async {
        if (_pageIndex != 0) {
          _setPage(0);
          return;
        } else {
          // Don't show exit dialog if a drawer is open (the pop is just closing the drawer)
          final scaffoldState = _scaffoldKey.currentState;
          if (scaffoldState != null) {
            final scaffold = Scaffold.maybeOf(context);
            if (scaffold != null && scaffold.isDrawerOpen) {
              return;
            }
          }
          await Future.delayed(const Duration(milliseconds: 150));
          showModalBottomSheet(
            backgroundColor: Colors.transparent,
            context: Get.context!,
            builder: (_) => const AppExitCard(),
          );
        }
        return;
      },
      child: Scaffold(
        key: _scaffoldKey,
        body: PageStorage(
          bucket: bucket,
          child: _screens[_pageIndex].screen,
        ),
        bottomNavigationBar: Consumer<LocalCartController>(
          builder: (context, localCart, _) {
            final hasCartItems = localCart.totalQuantity > 0;
            final bottomPadding = MediaQuery.of(context).padding.bottom;

            // Animate the cart bar
            if (hasCartItems) {
              _cartBarAnimController.forward();
            } else {
              _cartBarAnimController.reverse();
            }

            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    offset: const Offset(0, -4),
                    blurRadius: 20,
                    spreadRadius: 0,
                    color: Colors.black.withOpacity(0.06),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ── Checkout bar (animated, only when cart has items) ──
                    if (hasCartItems)
                      SlideTransition(
                        position: _cartBarSlideAnimation,
                        child: FadeTransition(
                          opacity: _cartBarFadeAnimation,
                          child: _CartCheckoutBar(localCart: localCart),
                        ),
                      ),

                    // ── Navigation icons ──
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: bottomPadding > 0 ? 0 : 4,
                        top: 4,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: _getBottomWidget(singleVendor),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _setPage(int pageIndex) {
    setState(() {
      _pageIndex = pageIndex;
    });
  }

  /// Switches to the home tab (the app bar logo calls this).
  void showHomeTab() => _setPage(0);

  List<Widget> _getBottomWidget(bool isSingleVendor) {
    List<Widget> list = [];
    for (int index = 0; index < _screens.length; index++) {
      list.add(
        Expanded(
          child: CustomMenuWidget(
            isSelected: _pageIndex == index,
            name: _screens[index].name,
            icon: _screens[index].icon,
            showCartCount: _screens[index].showCartIcon ?? false,
            onTap: () => _setPage(index),
          ),
        ),
      );
    }
    return list;
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Sleek checkout bar shown above nav when the local cart has items
// ────────────────────────────────────────────────────────────────────────────

class _CartCheckoutBar extends StatelessWidget {
  final LocalCartController localCart;

  const _CartCheckoutBar({required this.localCart});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: GestureDetector(
        onTap: () {
          final cartItems = localCart.items
              .map((item) => ItemPlaceOrderModel(
                    itemId: item.productId,
                    price: item.unitPrice * item.quantity,
                    quantity: item.quantity,
                    isPackage: false,
                  ))
              .toList();

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CheckoutScreen(
                itemPlaceOrderModel: cartItems.first,
                cartItems: cartItems,
                quantity: localCart.totalQuantity,
                totalOrderAmount: localCart.totalPrice,
                shippingFee: 0,
                discount: 0,
                tax: 0,
                hasPhysical: true,
              ),
            ),
          );
        },
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                primaryColor,
                primaryColor.withOpacity(0.85),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                // Cart icon with item count badge
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(
                      Icons.shopping_bag_outlined,
                      color: Colors.white,
                      size: 22,
                    ),
                    Positioned(
                      top: -6,
                      right: -8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Text(
                          '${localCart.totalQuantity}',
                          style: titilliumSemiBold.copyWith(
                            color: primaryColor,
                            fontSize: 9,
                            height: 1,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(width: 12),

                // Total price
                Expanded(
                  child: Text(
                    '৳${localCart.totalPrice.toStringAsFixed(0)}',
                    style: robotoBold.copyWith(
                      color: Colors.white,
                      fontSize: Dimensions.fontSizeLarge,
                    ),
                  ),
                ),

                // Checkout label + arrow
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Checkout',
                        style: titilliumSemiBold.copyWith(
                          color: Colors.white,
                          fontSize: Dimensions.fontSizeDefault,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ],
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
