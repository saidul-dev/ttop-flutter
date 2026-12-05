# Project Current State (`PROJECT_CURRENT_STATE.md`)

> **Audit Scope:** Ground-truth audit of `d:\Ttop-reseller`. All file paths, class names, JSON fields, and endpoint statuses are verified directly against the codebase.
> **Origin Note:** The codebase is a customized **6Valley (`flutter_sixvalley_ecommerce`)** Flutter template. It contains a mix of newly integrated **Ttop custom APIs (`/api/...`)**, **offline local `SharedPreferences` features (`local_cart`, `local_wishlist`, `local_address`)**, and **legacy/unused 6Valley `/api/v1/...` methods** left in repositories and `AppConstants`.

---

## 1. Current Implementation & Architecture Overview

### Tech Stack & Core Packages
Defined in `pubspec.yaml`:
- **Framework / SDK:** Flutter, Dart SDK `>=3.2.1 <4.0.0` (App version `1.0.1+4`).
- **State Management:** `provider: ^6.1.1` (`MultiProvider` in `lib/main.dart`) with `ChangeNotifier` controllers.
- **Dependency Injection:** `get_it: ^7.6.4` (`sl` in `lib/di_container.dart`).
- **Networking:** `dio: ^5.4.0` wrapped by `DioClient` (`lib/data/datasource/remote/dio/dio_client.dart`) and `LoggingInterceptor` (`lib/data/datasource/remote/dio/logging_interceptor.dart`). `MyHttpOverrides` in `lib/main.dart` bypasses SSL certificate validation globally (`badCertificateCallback => true`).
- **Local Persistence:** `shared_preferences: ^2.2.2` (auth token, user JSON, local cart, local wishlist, local addresses).
- **UI & Media:** `cached_network_image: ^3.3.1`, `carousel_slider: ^5.0.0`, `flutter_staggered_grid_view: ^0.7.0`, `shimmer: ^3.0.0`, `flutter_svg: ^2.0.9`.
- **Payments:** `flutter_sslcommerz: 2.3.9` (wired in `CheckoutController.sslcommerz` in `lib/features/checkout/controllers/checkout_controller.dart`).
- **Firebase / Notifications:** `firebase_core: ^2.24.2`, `firebase_messaging: ^14.7.9`, `flutter_local_notifications: ^17.2.2` (Note: `Firebase.initializeApp(...)` is commented out in `lib/main.dart`; FCM calls are wrapped in `try/catch` and fail silently).

### Routing Setup
- **Imperative Navigation Only:** Uses `Navigator.push`, `Navigator.pushAndRemoveUntil`, and `Navigator.pushReplacement` with `MaterialPageRoute` / `PageRouteBuilder` and a global `navigatorKey` (`Get.context!`) in `lib/main.dart`. There is no named route table or declarative router (`go_router`).
- **Entry Flow:**
  1. `SplashScreen` (`lib/features/splash/screens/splash_screen.dart`) waits a **hardcoded 3-second `Timer`** (the `config` / `getGuestIdUrl` version-check logic is commented out in `_route()`) and pushes `DashBoardScreen` (`lib/features/dashboard/screens/dashboard_screen.dart`).
  2. `DashBoardScreen` hosts 4 bottom-navigation tabs inside `PageStorage`:
     - Tab 0: `HomePage` (`lib/features/home/screens/home_screens.dart`)
     - Tab 1: `LocalCartScreen` (`lib/features/local_cart/screens/local_cart_screen.dart`)
     - Tab 2: `OrderScreen` (`lib/features/order/screens/order_screen.dart`)
     - Tab 3: `LocalWishlistScreen` (`lib/features/local_wishlist/screens/local_wishlist_screen.dart`)

### High-Level Folder Structure
```text
lib/
├── main.dart                     # App bootstrap, MultiProvider, MyApp, MyHttpOverrides
├── di_container.dart             # GetIt (sl) registrations for Dio, Repos, Services, Controllers
├── common/basewidget/            # Shared UI widgets (ProductWidget, CustomAppBar, CustomDrawer, etc.)
├── data/
│   ├── datasource/remote/        # DioClient, LoggingInterceptor, ApiErrorHandler
│   └── model/                    # ApiResponse, ErrorResponse, ResponseModel, ImageFullUrl
├── features/                     # Feature-first modules:
│   ├── auth/                     # Login, SignUp, OTP, Referral chain, UserData
│   ├── banner/                   # Home banner carousel
│   ├── cart/                     # Legacy 6Valley server cart (unused on main flow)
│   ├── category/                 # Home product categories
│   ├── checkout/                 # CheckoutScreen, PlaceOrderModel, SSLCommerz, COD submit
│   ├── dashboard/                # Bottom nav + animated local cart bar
│   ├── home/                     # Active HomePage + Home widgets + Admin/Vendor product models
│   ├── local_address/            # Offline SharedPreferences address book
│   ├── local_cart/               # Offline SharedPreferences cart (active cart)
│   ├── local_wishlist/           # Offline SharedPreferences wishlist (active wishlist)
│   ├── order/                    # Order list (purchase-order)
│   ├── order_details/            # Order details (order-details/{id})
│   ├── product/                  # ProductController + ProductListWidget
│   ├── product_details/          # ProductDetails screen + TtopProductDetailsModel
│   ├── profile/                  # Legacy profile repo (AuthController handles /api/auth/user-data)
│   ├── referal_code/             # Referral code & referral chain screens
│   ├── shipping/                 # Legacy 6Valley shipping
│   ├── shop/                     # Legacy 6Valley shop/seller screens
│   ├── splash/                   # SplashScreen & legacy ConfigModel
│   ├── wallet/                   # Points transactions & withdraw request
│   └── more/ & setting/          # Legacy settings/more screens
├── helper/                       # PriceConverter, ApiChecker, NetworkInfo, DateConverter, etc.
├── localization/                 # JSON-backed translations (assets/language/)
├── push_notification/            # FCM & local notification helpers
├── theme/                        # light_theme.dart, dark_theme.dart, ThemeController
└── utill/                        # AppConstants, ColorResources, Dimensions, Images
```

### Current Basic Order Flow (Step-by-Step Trace)
1. **Product Discovery (Live API):**
   - `HomePage` calls `HomePage.loadData()` after the first frame, fetching `admin-products` (featured carousel) and `vendor-products` (grid) via `ProductController`.
   - Price displayed on `ProductWidget` (`lib/common/basewidget/product_widget.dart`) depends on auth/membership state:
     - Paid logged-in user (`userData?.paymentStatus == 'paid'`) or package (`packageId != null`) → `discountPrice` (if `> 0`) else `regularPrice`.
     - Guest or unpaid user → `maxRetailPrice`.
2. **Product Selection & Cart (Local/Cached — Offline):**
   - **Quick Add:** Tapping `+` on `CartAddButton` adds/increments the item in `LocalCartController` (`lib/features/local_cart/controllers/local_cart_controller.dart`, persisted in `SharedPreferences` under key `local_cart_items`).
   - **Detail View (Live API):** Tapping a product card opens `ProductDetails` (`lib/features/product_details/screens/product_details_screen.dart`), which calls `GET /api/product-details/{id}`. Tapping `"অর্ডার প্লেস করুন"` (`BottomBarButton`) bypasses the cart and navigates directly to `CheckoutScreen` with a single `ItemPlaceOrderModel`.
3. **Cart Review (Local/Cached):**
   - When `LocalCartController.totalQuantity > 0`, `DashBoardScreen` slides up a bottom cart bar, or the user opens Tab 1 (`LocalCartScreen`). Proceeding to checkout converts `LocalCartItem`s into `List<ItemPlaceOrderModel>` and pushes `CheckoutScreen`.
4. **Checkout Setup (Local/Cached + Hardcoded):**
   - `CheckoutScreen` (`lib/features/checkout/screens/checkout_screen.dart`) pre-fills `phone` and `address` from `LocalAddressController.selectedAddress` (`SharedPreferences` key `local_saved_addresses`), falling back to `AuthController.userData?.phone`.
   - Delivery fee is **Hardcoded / Mock** in `CheckoutScreen`: `selectedDeliveryOption == 1 ? 70.0 : selectedDeliveryOption == 3 ? 0.0 : 150.0` (`70` inside Dhaka, `150` outside Dhaka, `0` for option 3).
   - Payment method: `1` (`'cash on'`) or `2` (`'digital'`).
5. **Order Submission (Live API for COD / Incomplete for Digital):**
   - **Cash on Delivery (`'cash on'`):** `CheckoutController.placeOrder` calls `CheckoutRepository.cashOnDeliveryPlaceOrder` → `POST /api/submit-order` with `PlaceOrderModel` (`address`, `phone`, `payment_method`, `ordered_item_id[]`, `ordered_item_quantity[]`, `delivery_charge`, `order_total`, `note`).
   - **Digital Payment (`'digital'`):** Calls `CheckoutController.sslcommerz()` with **hardcoded `total_amount: 1.00`** and `SSLCSdkType.LIVE` credentials, waits 10 seconds, and on `VALID` only `print`s the response—it **never submits the order to `/api/submit-order`**.
6. **Order History & Details (Live API):**
   - Tab 2 (`OrderScreen`) fetches `GET /api/purchase-order`; tapping an order opens `OrderDetailsScreen` (`GET /api/order-details/{id}`).

---

## 2. Home Page Component Breakdown

Active Home screen: `HomePage` (`lib/features/home/screens/home_screens.dart`, rendered as Tab 0 of `DashBoardScreen`).
*(Note: `aster_theme_home_screen.dart` and `fashion_theme_home_screen.dart` exist in `lib/features/home/screens/` as unused template files.)*

Listed in exact **top-to-bottom render order**:

| # | Component / Widget Name | File Path | Purpose / UI Behavior | Data Source Status |
|---|---|---|---|---|
| 1 | `CustomAppBar` & `CustomDrawer` | `lib/common/basewidget/custom_app_bar_widget.dart`, `lib/common/basewidget/custome_drawer.dart` | Top app bar with menu icon (opens `CustomDrawer`) and centered brand logo (`Images.logoWithNameImage`). Note: `title: 'asfsadf'` is passed in `HomePage` but ignored by `CustomAppBar`. Drawer shows user info, premium/affiliate ID badge, and navigation links. | **Static Assets** (AppBar) / **Local/Cached + Live API** (Drawer reads `AuthController.userData` synced from `/api/auth/user-data`) |
| 2 | `CunstomerAffiliateBar` | `lib/features/home/widgets/cunstomer_affiliate_bar.dart` | Two-tab toggle bar (`"কাস্টমার"` / `"অ্যাফিলিয়েট"` with lock icon). Rendered only when `!AuthController.isLoggedIn()`. | **Hardcoded/Dummy** (static Bangla labels; `onCustomerTap` is an empty callback) |
| 3 | `BannersWidget` | `lib/features/banner/widgets/banners_widget.dart` | Auto-playing `CarouselSlider` of promotional banners with animated pill dot indicators (`BannerShimmer` while loading). | **Live API** (`GET /api/home`) |
| 4 | `FeaturedProductWidget` | `lib/features/home/widgets/featured_product_widget.dart` | Branded header (`Images.icon` + company name & `"your_trusted_reseller_shop"` tagline) followed by an auto-playing `CarouselSlider` of `ProductWidget` cards (Admin Products). | **Live API** (`GET /api/admin-products`) |
| 5 | `CategoryGrid` | `lib/features/home/widgets/home_business_category_view.dart` | 5-column static grid of 10 business/service categories (e.g., অনলাইন শপ, টিটিপ প্রডাক্ট, রিসেলিং প্রডাক্ট, ক্রাউড বিজনেস, etc.) rendered via `BusinessCategoryWidget`. | **Hardcoded/Dummy** (hardcoded `List<Map<String, dynamic>>` with Material `Icons`) |
| 6 | `CategoryListWidget` | `lib/features/category/widgets/category_list_widget.dart` | `"CATEGORY"` `TitleRowWidget` + 5-column `GridView` (capped at 20 items) rendering circular category thumbnails and names via `CategoryWidget`. | **Live API** (`GET /api/product-category`) |
| 7 | `TitleRowWidget` | `lib/common/basewidget/title_row_widget.dart` | Section header displaying translated `'your_nessery_products'` above the main product grid. | **Local/Cached** (localization JSON) |
| 8 | `ProductListWidget` (using `ProductWidget`) | `lib/features/product/widgets/products_list_widget.dart`, `lib/common/basewidget/product_widget.dart` | 2-column (3 on tablet) `MasonryGridView` of vendor products (`ProductType.newArrival`), each with image, quick-add `CartAddButton`, `FavouriteButtonWidget`, title, and role-based pricing. | **Live API** (`GET /api/vendor-products`) + **Local/Cached** (`LocalCartController` & `LocalWishlistController`) |

---

## 3. Component Data Binding & Field Mapping

| Component Name | State / Controller / Provider | Data Model / Entity (File Path) | Bound Fields (Property / JSON Key → UI Location) | User Actions / Navigation |
|---|---|---|---|---|
| `CustomAppBar` & `CustomDrawer` | `AuthController` (`lib/features/auth/controllers/auth_controller.dart`) | `UserData` (`lib/features/auth/domain/models/login_auth_data.dart`) | `Images.logoWithNameImage` (AppBar); `userData.name` (`name`), `userData.phone` (`phone`), `userData.paymentStatus` (`payment_status` == `'paid'` gates green header & `"প্রিমিয়াম অ্যাকাউন্ট"`), `userData.referralCode` (`referral_code` in pill badge) | Menu icon opens `CustomDrawer`; drawer items navigate to `DashBoardScreen`, `TransactionPointsScreen`, `AddFundToWalletScreen`, `ReferalCodeScreen`, `ReferalChainScreen`, `AuthScreen`, or logout. |
| `CunstomerAffiliateBar` | `AuthController` (checked via `isLoggedIn()`), wrapped in `Consumer<SplashController>` | None (stateless UI) | Hardcoded strings `"কাস্টমার"` and `"অ্যাফিলিয়েট"` | `onCustomerTap`: **No-op** (`() {}`). `onAffiliateTap`: `Navigator.pushAndRemoveUntil` → `AuthScreen()` (clears stack). |
| `BannersWidget` | `BannerController` (`lib/features/banner/controllers/banner_controller.dart`) | `HomePageData` / `Contents` (`lib/features/banner/domain/models/home_banner_model.dart`) | `mainBannerList[index].image` (`image` → `CustomImageWidget`); `currentIndex` → active dot indicator | Carousel `onPageChanged` updates `BannerController.setCurrentIndex(index)`. Banner `onTap` is **empty (`() {}`)**. |
| `FeaturedProductWidget` | `ProductController` (`lib/features/product/controllers/product_controller.dart`) + `AuthController` (inside `ProductWidget`) | `AdminProductModel` / `ProductData` (`lib/features/home/data/model/admin_product_model.dart`) | `featuredProductList[index]` → `ProductWidget`: `id` (`id`), `name` (`name`), `imageFullUrl` (`image_full_url`), `packageId` (`package_id`), `regularPrice` (`regular_price`), `discountPrice` (`discount_price`), `maxRetailPrice` (`max_retail_price`) | Tapping card → `ProductDetails(productId: productModel.id)`. Tapping `+`/`-` (`CartAddButton`) → `LocalCartController`. Tapping heart (`FavouriteButtonWidget`) → `LocalWishlistController`. |
| `CategoryGrid` | None (local widget field) | Hardcoded `List<Map<String, dynamic>>` | `categories[index]['name']` (label), `categories[index]['icon']` (icon) | Index `1` → scrolls to `_adminProductsKey` (`FeaturedProductWidget`); Index `2` → scrolls to `_necessaryProductsKey` (`ProductListWidget`); All other indices → `showCustomSnackBar('Coming Soon...')`. |
| `CategoryListWidget` | `CategoryController` (`lib/features/category/controllers/category_controller.dart`) | `HomeCategory` / `CategoryData` (`lib/features/category/domain/models/homepage_category_model.dart`) | `category.imageFullUrl` (`image_full_url` → circular `CustomImageWidget`); `category.name` (`name` → 2-line `Text`) | `TitleRowWidget.onTap` and `CategoryWidget` `onTap` are **commented out** (tapping does nothing). |
| `TitleRowWidget` | `LocalizationController` | Translation JSON (`assets/language/`) | Key `'your_nessery_products'` | None (`onTap` not passed). |
| `ProductListWidget` (`ProductWidget`) | `ProductController` (`latestProductList`), `AuthController`, `LocalCartController`, `LocalWishlistController` | `AdminProductModel` / `ProductData` (`lib/features/home/data/model/admin_product_model.dart`) | `id` (`id`), `name` (`name`), `imageFullUrl` (`image_full_url`), `packageId` (`package_id`), `regularPrice` (`regular_price`), `discountPrice` (`discount_price`), `maxRetailPrice` (`max_retail_price`). Price selection: `(isPackage \|\| (isLoggedIn && isPaid))` → `discountPrice > 0 ? discountPrice : regularPrice`; otherwise `maxRetailPrice`. | Tapping card → `ProductDetails(productId: productModel.id)`. `CartAddButton` → `LocalCartController.addItem/decreaseItem`. `FavouriteButtonWidget` → `LocalWishlistController`. Scroll listener attempts pagination via `getLatestProductList(offset)` (note: endpoint ignores `offset`). |

---

## 4. Live Integrated API Endpoints Inventory

### Base URL & Environment Setup
- **Base URL:** `https://ttop.com.bd` defined as a static constant in `AppConstants.baseUrl` (`lib/utill/app_constants.dart`, with commented-out staging IP `http://165.232.177.225:8080`). There is no `.env` or flavor-based environment switching.
- **HTTP Client:** `DioClient` (`lib/data/datasource/remote/dio/dio_client.dart`) (`connectTimeout: 60s`, `receiveTimeout: 60s`, `Content-Type: application/json; charset=UTF-8`, `Accept: application/json`, `lang` header).

### Auth & Header Handling
- **Token Injection:** On app startup, `DioClient` reads `AppConstants.userLoginToken` from `SharedPreferences` and sets `'Authorization': 'Bearer $token'` on every request (even if `token` is `null`, sending `'Bearer null'`). On login/registration, `AuthRepository.saveUserToken(token)` calls `dioClient.updateHeader(token, null)` and persists the token.
- **Guest vs. Logged-in Session:** Guest users browse `/api/home`, `/api/admin-products`, `/api/vendor-products`, `/api/product-category`, and `/api/product-details/{id}` without a valid Bearer token, and can place COD orders using `LocalCartController` + `LocalAddressController` (the legacy 6Valley `getGuestIdUri` call in `SplashScreen` is commented out). Logged-in users additionally fetch `/api/auth/user-data` (to check `payment_status == 'paid'` for reseller pricing), `/api/purchase-order`, `/api/order-details/{id}`, `/api/parent-referrals/{id}`, and `/api/point-transaction/{id}`.

### Integrated Endpoints Table

> **Note on Legacy Endpoints:** `AppConstants` and several repositories (`CartRepository`, `ShippingRepository`, `ShopRepository`, `SplashRepository`, and unused methods in `ProductRepository`/`CheckoutRepository`/`AuthRepository`) still contain `/api/v1/...` 6Valley endpoints. Those are **not wired** to the active UI flows and are excluded from the live table below (except where noted as `Partial`).

| Module / Flow | HTTP Method | Endpoint Path | Request Params / Payload | Key Response Fields | Service / File Path | Status (Live / Mock / Partial) |
|---|---|---|---|---|---|---|
| **Home / Banners** | `GET` | `/api/home` | None | `status`, `statusCode`, `data[].contents[].{id, name, image, title, url}` | `BannerRepository.getList` (`lib/features/banner/domain/repositories/banner_repository.dart`) | **Live** |
| **Home / Featured (Admin) Products** | `GET` | `/api/admin-products` | None (`offset` param in controller is ignored by repo) | `status`, `statusCode`, `data.data[].{id, name, package_id, regular_price, discount_price, max_retail_price, image_full_url, product_category, unit, package}` | `ProductRepository.getFeaturedProductList` (`lib/features/product/domain/repositories/product_repository.dart`) | **Live** |
| **Home / Vendor Products** | `GET` | `/api/vendor-products` | None (`offset` param in controller is ignored by repo) | Same paginated `AdminProductModel` structure (`data.data[]` → `ProductData`) | `ProductRepository.getLatestProductList` (`lib/features/product/domain/repositories/product_repository.dart`) | **Live** (pagination param unused) |
| **Home / Categories** | `GET` | `/api/product-category` | None | `status`, `statusCode`, `data.data[].{id, name, image, image_full_url}` | `CategoryRepository.getList` (`lib/features/category/domain/repositories/category_repo.dart`) | **Live** |
| **Product Details** | `GET` | `/api/product-details/{id}` | Path param: `productID` | `product_details.{id, name, package_id, regular_price, discount_price, max_retail_price, product_details, image_full_url}`, `related_products[]` | `ProductDetailsRepository.get` (`lib/features/product_details/domain/repositories/product_details_repository.dart`) | **Live** |
| **Auth / Login** | `POST` | `/api/auth/login` | JSON body from `LoginModel` (`email`/`phone`, `password`) | `status`, `token`, `token_type`, `expires_in`, `userData.{id, name, phone, email, role, status, payment_status, referral_code, sponsor_id}` | `AuthRepository.login` (`lib/features/auth/domain/repositories/auth_repository.dart`) | **Live** |
| **Auth / Sign Up** | `POST` | `/api/auth/signUp` | JSON body from `RegisterModel` (name, phone, password, referral/sponsor, etc.) | `status`, `token`, `userData` | `AuthRepository.registration` (`lib/features/auth/domain/repositories/auth_repository.dart`) | **Live** |
| **Auth / Send OTP** | `POST` | `/api/auth/send-otp` | `{"phone": identity}` | OTP send confirmation | `AuthRepository.forgetPassword` (`lib/features/auth/domain/repositories/auth_repository.dart`) | **Live** |
| **Auth / User Profile** | `GET` | `/api/auth/user-data` | Bearer token in header | `userData` (`id`, `name`, `phone`, `payment_status`, `referral_code`, `sponsor_id`) | `AuthRepository.getProfileInfo` (`lib/features/auth/domain/repositories/auth_repository.dart`) | **Live** |
| **Referral / Chain** | `GET` | `/api/parent-referrals/{id}` | Path param: `id` (user ID) | Parent referral chain list/data | `AuthRepository.getReferalChain` (`lib/features/auth/domain/repositories/auth_repository.dart`) | **Live** |
| **Checkout / Place Order (COD)** | `POST` | `/api/submit-order` | `PlaceOrderModel`: `{address, phone, payment_method, ordered_item_id[], ordered_item_quantity[], delivery_charge, order_total, note}` | `message`, `order_id` | `CheckoutRepository.cashOnDeliveryPlaceOrder` (`lib/features/checkout/domain/repositories/checkout_repository.dart`) | **Live** (COD only) |
| **Checkout / Digital Payment** | SDK | SSLCommerz Live SDK (`flutter_sslcommerz`) | Hardcoded `total_amount: 1.00`, `store_id: "ttopresellershop0live"` | `SSLCTransactionInfoModel` (`status`, `tranId`, `tranDate`) | `CheckoutController.sslcommerz` (`lib/features/checkout/controllers/checkout_controller.dart`) | **Partial / Mock** (hardcoded `1.00` BDT; never posts order to backend) |
| **Orders / List** | `GET` | `/api/purchase-order` | None (`offset` & `status` params ignored by repo) | `OrderListModel`: `status`, `data.data[].{id, phone, address, order_total, status, payment_status, delivery_charge, created_at}` | `OrderRepository.getOrderList` (`lib/features/order/domain/repositories/order_repository.dart`) | **Live** (no server-side filtering/pagination) |
| **Orders / Details** | `GET` | `/api/order-details/{id}` | Path param: `orderID` | `TtopOrderDetailsModel`: `data.{id, user_id, phone, address, note, payment_method, order_total, status, payment_status, delivery_charge, ordered_item[]}` | `OrderDetailsRepository.get` (`lib/features/order_details/domain/repositories/order_details_repository.dart`) | **Live** |
| **Wallet / Transactions** | `GET` | `/api/point-transaction/{userId}` | Path param: `offset` (used as `userId` in `WalletController`) | `TransactionPointsModel` (points history) | `WalletRepository.getWalletTransactionList` (`lib/features/wallet/domain/repositories/wallet_repository.dart`) | **Live** |
| **Wallet / Withdraw Request** | `POST` | `/api/withdraw-request` | `{"user_id": userId, "points": amount, "note": paymentMethod}` | Response message string | `WalletRepository.addFundToWallet` (`lib/features/wallet/domain/repositories/wallet_repository.dart`) | **Live** |

---

## 5. Quick Readiness Notes (For Upcoming Reseller Transition)

- **Pricing & Reseller Margin Model:** `ProductData` (`lib/features/home/data/model/admin_product_model.dart`) only carries `regular_price`, `discount_price`, and `max_retail_price` (all as `String?`), with binary visibility gated by `userData?.paymentStatus == 'paid'`. There are no fields for reseller commission, custom reseller selling price, or margin calculation—and `PlaceOrderModel` (`lib/features/checkout/domain/models/place_order_model.dart`) sends only `ordered_item_id[]`, `ordered_item_quantity[]`, and `order_total` without per-item reseller price or commission metadata.
- **Single-Party Customer Address Assumption:** `CheckoutScreen` (`lib/features/checkout/screens/checkout_screen.dart`) pulls `phone` and `address` from `LocalAddressController` (`SharedPreferences`), and `PlaceOrderModel` has no separate `reseller_id`, `customer_name`, or `end_customer_phone/address` distinction. Placing orders on behalf of end-customers will require separating the authenticated reseller identity from the delivery recipient.
- **Offline Cart & Address Coupling:** The active cart (`LocalCartController`), wishlist (`LocalWishlistController`), and address book (`LocalAddressController`) are 100% local to `SharedPreferences`. Clearing app data or switching devices loses cart/address state, and `LocalCartItem` caches `unitPrice` at add-time without re-validating against live API prices or stock before checkout.
- **Hardcoded Checkout Values & Incomplete Digital Payment:** Delivery charges are hardcoded (`70.0` / `150.0` / `0.0` in `CheckoutScreen`), and `CheckoutController.sslcommerz()` hardcodes `total_amount: 1.00`, embeds live store credentials in client code, and never calls `/api/submit-order` after a `VALID` payment.
- **Pagination & Filtering Ignored by Repositories:** `ProductRepository.getFeaturedProductList`, `ProductRepository.getLatestProductList`, and `OrderRepository.getOrderList` accept `offset`/`status` parameters from controllers and scroll listeners, but ignore them when calling `/api/admin-products`, `/api/vendor-products`, and `/api/purchase-order`.
- **Dead / Unwired Home Interactions & Template Leftovers:** On `HomePage`, banner taps (`BannersWidget`), category taps (`CategoryListWidget`), and `"কাস্টমার"` bar taps (`CunstomerAffiliateBar`) are no-ops/commented out, while `CategoryGrid` is hardcoded with 8/10 items showing `"Coming Soon..."`. Numerous unused 6Valley `/api/v1/...` repositories and screens remain in `lib/features/`, increasing maintenance surface.
- **Security & Startup Caveats:** `MyHttpOverrides` in `lib/main.dart` disables SSL certificate verification globally, `DioClient` sends `'Authorization: Bearer null'` when logged out, and `SplashScreen` bypasses app version/maintenance checks with a fixed 3-second timer.
