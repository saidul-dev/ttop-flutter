import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/features/reseller/domain/repositories/reseller_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/controllers/dealer_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/repositories/dealer_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/notice/controllers/notice_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/facebook_login_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/google_login_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/domain/repositories/auth_repository_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/domain/services/auth_service.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/domain/services/auth_service_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/banner/controllers/banner_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/banner/domain/repositories/banner_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/banner/domain/repositories/banner_repository_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/banner/domain/services/banner_service.dart';
import 'package:flutter_sixvalley_ecommerce/features/banner/domain/services/banner_service_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/cart/domain/repositories/cart_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/cart/domain/repositories/cart_repository_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/cart/domain/services/cart_service.dart';
import 'package:flutter_sixvalley_ecommerce/features/cart/domain/services/cart_service_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/domain/repositories/category_repo.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/domain/repositories/category_repo_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/domain/services/category_service.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/domain/services/category_service_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/controllers/checkout_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/domain/repositories/checkout_repository_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/domain/services/checkout_service.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/domain/services/checkout_service_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/order/controllers/order_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/order/domain/repositories/order_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/order/domain/repositories/order_repository_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/order/domain/services/order_service.dart';
import 'package:flutter_sixvalley_ecommerce/features/order/domain/services/order_service_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/order_details/controllers/order_details_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/order_details/domain/repositories/order_details_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/order_details/domain/repositories/order_details_repository_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/order_details/domain/services/order_details_service.dart';
import 'package:flutter_sixvalley_ecommerce/features/order_details/domain/services/order_details_service_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/controllers/product_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/controllers/seller_product_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/domain/repositories/product_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/domain/repositories/product_repository_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/domain/repositories/seller_product_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/domain/repositories/seller_product_repository_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/domain/services/product_service.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/domain/services/product_service_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/domain/services/seller_product_service.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/domain/services/seller_product_service_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/controllers/product_details_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/domain/repositories/product_details_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/domain/repositories/product_details_repository_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/domain/services/product_details_service.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/domain/services/product_details_service_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/profile/controllers/profile_contrroller.dart';
import 'package:flutter_sixvalley_ecommerce/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/profile/domain/repositories/profile_repository_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/profile/domain/services/profile_service.dart';
import 'package:flutter_sixvalley_ecommerce/features/profile/domain/services/profile_service_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/shipping/controllers/shipping_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/shipping/domain/repositories/shipping_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/shipping/domain/repositories/shipping_repository_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/shipping/domain/services/shipping_service.dart';
import 'package:flutter_sixvalley_ecommerce/features/shipping/domain/services/shipping_service_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/shop/domain/repositories/shop_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/shop/domain/repositories/shop_repository_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/shop/domain/services/shop_service.dart';
import 'package:flutter_sixvalley_ecommerce/features/shop/domain/services/shop_service_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/controllers/splash_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/domain/repositories/splash_repository.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/domain/repositories/splash_repository_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/domain/services/splash_service.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/domain/services/splash_service_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/wallet/controllers/wallet_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:flutter_sixvalley_ecommerce/helper/network_info.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/cart/controllers/cart_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/controllers/category_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/shop/controllers/shop_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_cart/controllers/local_cart_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_wishlist/controllers/local_wishlist_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_address/controllers/local_address_controller.dart';
import 'package:flutter_sixvalley_ecommerce/theme/controllers/theme_controller.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_constants.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/datasource/remote/dio/logging_interceptor.dart';
import 'features/wallet/domain/repositories/wallet_repository_interface.dart';
import 'features/wallet/domain/services/wallet_service.dart';
import 'features/wallet/domain/services/wallet_service_interface.dart';
import 'localization/controllers/localization_controller.dart';
import 'features/catalog/domain/repositories/catalog_repository.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Core
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  sl.registerLazySingleton(() => Dio());
  sl.registerLazySingleton(() => LoggingInterceptor());
  sl.registerLazySingleton(() => Connectivity());
  sl.registerLazySingleton(() => NetworkInfo(sl()));
  sl.registerLazySingleton(() => DioClient(AppConstants.baseUrl, sl(), loggingInterceptor: sl(), sharedPreferences: sl()));


  // Repository
  sl.registerLazySingleton(() => CategoryRepository(dioClient: sl()));
  sl.registerLazySingleton(() => CatalogRepository(dioClient: sl()));
  sl.registerLazySingleton(() => ResellerRepository(dioClient: sl()));
  sl.registerLazySingleton(() => ProductRepository(dioClient: sl()));
  sl.registerLazySingleton(() => BannerRepository(dioClient: sl()));
  sl.registerLazySingleton(() => AuthRepository(dioClient: sl(), sharedPreferences: sl()));
  sl.registerLazySingleton(() => ProductDetailsRepository(dioClient: sl()));
  sl.registerLazySingleton(() => ShopRepository(dioClient: sl()));
  sl.registerLazySingleton(() => ProfileRepository(dioClient: sl(), sharedPreferences: sl()));
  sl.registerLazySingleton(() => CartRepository(dioClient: sl()));
  sl.registerLazySingleton(() => SplashRepository(sharedPreferences: sl(), dioClient: sl()));
  sl.registerLazySingleton(() => CheckoutRepository(dioClient: sl()));
  sl.registerLazySingleton(() => ShippingRepository(dioClient: sl()));
  sl.registerLazySingleton(() => SellerProductRepository(dioClient: sl()));
  sl.registerLazySingleton(() => OrderRepository(dioClient: sl()));
  sl.registerLazySingleton(() => OrderDetailsRepository(dioClient: sl()));
  sl.registerLazySingleton(() => WalletRepository(dioClient: sl()));
  sl.registerLazySingleton(() => DealerRepository(dioClient: sl()));


  // Provider
  sl.registerFactory(() => CategoryController(categoryServiceInterface: sl()));
  sl.registerFactory(() => ShopController(shopServiceInterface: sl()));
  sl.registerFactory(() => ProductController(productServiceInterface: sl()));
  sl.registerFactory(() => BannerController(bannerServiceInterface: sl()));
  sl.registerFactory(() => AuthController(authServiceInterface: sl()));
  sl.registerFactory(() => ProductDetailsController(productDetailsServiceInterface: sl()));
  sl.registerFactory(() => ProfileController(profileServiceInterface: sl()));
  sl.registerFactory(() => SplashController(splashServiceInterface: sl()));
  sl.registerFactory(() => CartController(cartServiceInterface: sl()));
  sl.registerFactory(() => ThemeController(sharedPreferences: sl()));
  //sl.registerFactory(() => GoogleSignInController());
  sl.registerFactory(() => CheckoutController(checkoutServiceInterface: sl()));
  sl.registerFactory(() => ShippingController(shippingServiceInterface: sl()));
  sl.registerFactory(() => SellerProductController(sellerProductServiceInterface: sl()));
  sl.registerFactory(() => OrderController(orderServiceInterface: sl()));
  sl.registerFactory(() => OrderDetailsController(orderDetailsServiceInterface: sl()));
  sl.registerFactory(() => WalletController(walletServiceInterface: sl()));
  sl.registerFactory(() => DealerController(repository: sl()));
  sl.registerFactory(() => NoticeController(dioClient: sl()));
  sl.registerFactory(() => LocalCartController(sharedPreferences: sl()));
  sl.registerFactory(() => LocalWishlistController(sharedPreferences: sl()));
  sl.registerFactory(() => LocalAddressController(sharedPreferences: sl()));

  //interface

  AuthRepoInterface authRepoInterface = AuthRepository(dioClient: sl(), sharedPreferences: sl());
  sl.registerLazySingleton(() => authRepoInterface);
  AuthServiceInterface authServiceInterface = AuthService(authRepoInterface: sl());
  sl.registerLazySingleton(() => authServiceInterface);


  BannerRepositoryInterface bannerRepositoryInterface = BannerRepository(dioClient: sl());
  sl.registerLazySingleton(() => bannerRepositoryInterface);
  BannerServiceInterface bannerServiceInterface = BannerService(bannerRepositoryInterface: sl());
  sl.registerLazySingleton(() => bannerServiceInterface);

  CartRepositoryInterface cartRepositoryInterface = CartRepository(dioClient: sl());
  sl.registerLazySingleton(() => cartRepositoryInterface);
  CartServiceInterface cartServiceInterface = CartService(cartRepositoryInterface: sl());
  sl.registerLazySingleton(() => cartServiceInterface);

  CategoryRepoInterface categoryRepoInterface = CategoryRepository(dioClient: sl());
  sl.registerLazySingleton(() => categoryRepoInterface);
  CategoryServiceInterface categoryServiceInterface = CategoryService(categoryRepoInterface: sl());
  sl.registerLazySingleton(() => categoryServiceInterface);


  ShippingRepositoryInterface shippingRepositoryInterface = ShippingRepository(dioClient: sl());
  sl.registerLazySingleton(() => shippingRepositoryInterface);
  ShippingServiceInterface shippingServiceInterface = ShippingService(shippingRepositoryInterface: sl());
  sl.registerLazySingleton(() => shippingServiceInterface);


  CheckoutRepositoryInterface checkoutRepositoryInterface = CheckoutRepository(dioClient: sl());
  sl.registerLazySingleton(() => checkoutRepositoryInterface);
  CheckoutServiceInterface checkoutServiceInterface = CheckoutService(checkoutRepositoryInterface: sl());
  sl.registerLazySingleton(() => checkoutServiceInterface);


  ProductDetailsRepositoryInterface productDetailsRepositoryInterface = ProductDetailsRepository(dioClient: sl());
  sl.registerLazySingleton(() => productDetailsRepositoryInterface);
  ProductDetailsServiceInterface productDetailsServiceInterface = ProductDetailsService(productDetailsRepositoryInterface: sl());
  sl.registerLazySingleton(() => productDetailsServiceInterface);

  SellerProductRepositoryInterface sellerProductRepositoryInterface = SellerProductRepository(dioClient: sl());
  sl.registerLazySingleton(() => sellerProductRepositoryInterface);
  SellerProductServiceInterface sellerProductServiceInterface = SellerProductService(sellerProductRepositoryInterface: sl());
  sl.registerLazySingleton(() => sellerProductServiceInterface);

  ShopRepositoryInterface shopRepositoryInterface = ShopRepository(dioClient: sl());
  sl.registerLazySingleton(() => shopRepositoryInterface);
  ShopServiceInterface shopServiceInterface = ShopService(shopRepositoryInterface: sl());
  sl.registerLazySingleton(() => shopServiceInterface);

  ProductRepositoryInterface productRepositoryInterface = ProductRepository(dioClient: sl());
  sl.registerLazySingleton(() => productRepositoryInterface);
  ProductServiceInterface productServiceInterface = ProductService(productRepositoryInterface: sl());
  sl.registerLazySingleton(() => productServiceInterface);

  ProfileRepositoryInterface profileRepositoryInterface = ProfileRepository(dioClient: sl(), sharedPreferences: sl());
  sl.registerLazySingleton(() => profileRepositoryInterface);
  ProfileServiceInterface profileServiceInterface = ProfileService(profileRepositoryInterface: sl());
  sl.registerLazySingleton(() => profileServiceInterface);

  SplashRepositoryInterface splashRepositoryInterface = SplashRepository(dioClient: sl(), sharedPreferences: sl());
  sl.registerLazySingleton(() => splashRepositoryInterface);
  SplashServiceInterface splashServiceInterface = SplashService(splashRepositoryInterface: sl());
  sl.registerLazySingleton(() => splashServiceInterface);


  OrderRepositoryInterface orderRepositoryInterface= OrderRepository(dioClient: sl());
  sl.registerLazySingleton(() => orderRepositoryInterface);
  OrderServiceInterface orderServiceInterface = OrderService(orderRepositoryInterface: sl());
  sl.registerLazySingleton(() => orderServiceInterface);


  OrderDetailsRepositoryInterface orderDetailsRepositoryInterface= OrderDetailsRepository(dioClient: sl());
  sl.registerLazySingleton(() => orderDetailsRepositoryInterface);
  OrderDetailsServiceInterface orderDetailsServiceInterface = OrderDetailsService(orderDetailsRepositoryInterface: sl());
  sl.registerLazySingleton(() => orderDetailsServiceInterface);

  WalletRepositoryInterface walletRepositoryInterface = WalletRepository(dioClient: sl());
  sl.registerLazySingleton(() => walletRepositoryInterface);
  WalletServiceInterface walletServiceInterface = WalletService(walletRepositoryInterface: sl());
  sl.registerLazySingleton(() => walletServiceInterface);

  //services
  sl.registerLazySingleton(() => AuthService(authRepoInterface : sl()));
  sl.registerLazySingleton(() => BannerService(bannerRepositoryInterface : sl()));
  sl.registerLazySingleton(() => CartService(cartRepositoryInterface : sl()));
  sl.registerLazySingleton(() => CategoryService(categoryRepoInterface : sl()));
  sl.registerLazySingleton(() => ShippingService(shippingRepositoryInterface : sl()));
  sl.registerLazySingleton(() => CheckoutService(checkoutRepositoryInterface : sl()));
  sl.registerLazySingleton(() => ProductDetailsService(productDetailsRepositoryInterface : sl()));
  sl.registerLazySingleton(() => SellerProductService(sellerProductRepositoryInterface : sl()));
  sl.registerLazySingleton(() => ShopService(shopRepositoryInterface : sl()));
  sl.registerLazySingleton(() => ProductService(productRepositoryInterface : sl()));
  sl.registerLazySingleton(() => ProfileService(profileRepositoryInterface : sl()));
  sl.registerLazySingleton(() => SplashService(splashRepositoryInterface : sl()));
  sl.registerLazySingleton(() => OrderService(orderRepositoryInterface : sl()));
  sl.registerLazySingleton(() => OrderDetailsService(orderDetailsRepositoryInterface : sl()));
  sl.registerFactory(() => LocalizationController(sharedPreferences: sl(), dioClient: sl()));
  sl.registerLazySingleton(() => WalletService(walletRepositoryInterface : sl()));

}
