import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/cart/domain/models/cart_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/controllers/checkout_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/domain/models/place_order_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/widgets/payment_method_bottom_sheet_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_address/controllers/local_address_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_cart/controllers/local_cart_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/domain/models/item_place_order_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/delivery_charge_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/profile/controllers/profile_contrroller.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/cart/controllers/cart_controller.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/amount_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/animated_custom_dialog_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_button_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/widgets/order_place_dialog_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_textfield_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/widgets/choose_payment_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/widgets/shipping_details_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/dashboard/screens/dashboard_screen.dart';
import 'package:provider/provider.dart';

class CheckoutScreen extends StatefulWidget {
  // final List<CartModel> cartList;
  final ItemPlaceOrderModel itemPlaceOrderModel;
  final bool fromProductDetails;
  final double totalOrderAmount;
  final double shippingFee;
  final double discount;
  final double tax;
  final int? sellerId;
  final bool onlyDigital;
  final bool hasPhysical;
  final int quantity;

  /// Optional list of cart items for multi-item local cart checkout.
  /// When provided, these are used instead of the single [itemPlaceOrderModel]
  /// for building the order summary and PlaceOrderModel.
  final List<ItemPlaceOrderModel>? cartItems;

  const CheckoutScreen({super.key, required this.itemPlaceOrderModel, this.fromProductDetails = false,
    required this.discount, required this.tax, required this.totalOrderAmount, required this.shippingFee,
    this.sellerId, this.onlyDigital = false, required this.quantity, required this.hasPhysical,
    this.cartItems});

  /// Whether this checkout is for a multi-item local cart.
  bool get isLocalCart => cartItems != null && cartItems!.isNotEmpty;

  /// Total price across all cart items (or single item). Each item's price is already its line
  /// total (unit price × quantity), as the cart and the product page pass it.
  double get resolvedPrice => isLocalCart
      ? cartItems!.fold(0.0, (sum, item) => sum + (item.price ?? 0))
      : (itemPlaceOrderModel.price ?? 0);

  /// Total quantity across all cart items (or single item).
  int get resolvedQuantity => isLocalCart
      ? cartItems!.fold(0, (sum, item) => sum + (item.quantity ?? 1))
      : (quantity);

  /// All product IDs for the order.
  List<int> get resolvedItemIds => isLocalCart
      ? cartItems!.map((e) => e.itemId!).toList()
      : [itemPlaceOrderModel.itemId!];

  /// All quantities for the order.
  List<int> get resolvedItemQuantities => isLocalCart
      ? cartItems!.map((e) => e.quantity ?? 1).toList()
      : [itemPlaceOrderModel.isPackage! ? 0 : itemPlaceOrderModel.quantity!];


  @override
  CheckoutScreenState createState() => CheckoutScreenState();
}

class CheckoutScreenState extends State<CheckoutScreen> {
  final GlobalKey<ScaffoldMessengerState> _scaffoldKey = GlobalKey<ScaffoldMessengerState>();
  final TextEditingController _controller = TextEditingController();
  final GlobalKey<FormState> passwordFormKey = GlobalKey<FormState>();


  final FocusNode _orderNoteNode = FocusNode();
  double _order = 0;
  late bool _billingAddress;
  double? _couponDiscount;

  String? phone;
  String? address;

  int paymentMethodIndex = 1;



  @override
  void initState() {
    super.initState();

    final localAddrController = Provider.of<LocalAddressController>(context, listen: false);
    final selectedLocalAddress = localAddrController.selectedAddress;
    if (selectedLocalAddress != null) {
      phone = selectedLocalAddress.phone;
      address = selectedLocalAddress.address;
    } else if (Provider.of<AuthController>(context, listen: false).userData != null) {
      phone = Provider.of<AuthController>(context, listen: false).userData?.phone ?? '';
    }

    print("=====>${widget.itemPlaceOrderModel.toJson()}===");

  }

  @override
  Widget build(BuildContext context) {
    _order = widget.totalOrderAmount + widget.discount;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      key: _scaffoldKey,

      bottomNavigationBar: Consumer<CheckoutController>(
        builder: (context, orderProvider, child) {
          return Consumer<CartController>(
            builder: (context, cartProvider,_) {
              return Consumer<ProfileController>(
                builder: (context, profileProvider,_) {
                  final bottomInset = MediaQuery.of(context).padding.bottom;
                  return orderProvider.isLoading ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center, children: [
                      SizedBox(width: 30,height: 30,child: CircularProgressIndicator())],):

                  Padding(
                    padding: EdgeInsets.only(
                      left: Dimensions.paddingSizeDefault,
                      right: Dimensions.paddingSizeDefault,
                      top: Dimensions.paddingSizeDefault,
                      bottom: Dimensions.paddingSizeDefault + bottomInset,
                    ),
                    child: CustomButton(onTap: () async {

                      if((phone == null) || (address == null)) {
                        showCustomSnackBar('ফোন এবং ঠিকানা যাচাই করুন', context, isToaster: true);
                      } else if (orderProvider.paymentMethodIndex == -1) {
                        showCustomSnackBar('পেমেন্ট পদ্ধতি নির্বাচন করুন', context, isToaster: true);
                      } else if (orderProvider.selectedDeliveryOption == -1) {
                        showCustomSnackBar('ডেলিভারি অপশন নির্বাচন করুন', context, isToaster: true);
                      } else {
                        final deliveryCharge = orderProvider.selectedDeliveryOption == 1 ? 70.0 : orderProvider.selectedDeliveryOption == 3 ? 0.0 : 150.0;
                        PlaceOrderModel placeOrderBody = PlaceOrderModel(
                          address: address,
                          phone: phone,
                          paymentMethod: orderProvider.paymentMethodIndex == 1 ? 'cash on' : orderProvider.paymentMethodIndex == 2 ?  'digital' : '',
                          orderItemIds: widget.resolvedItemIds,
                          orderItemQuantities: widget.resolvedItemQuantities,
                          deliveryCharge: deliveryCharge,
                          orderTotal: widget.resolvedPrice, // products only, like the website; delivery is sent apart
                          note: orderProvider.orderNoteController.text,
                        );


                        orderProvider.placeOrder(
                          callback: _callback,
                          placeOrderModel: placeOrderBody
                        );

                      }


                        // if(orderProvider.addressIndex == null && widget.hasPhysical) {
                        //   // Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context) => const SavedAddressListScreen()));
                        //   //
                        //
                        // }else if((orderProvider.billingAddressIndex == null && !widget.hasPhysical && !orderProvider.sameAsBilling) || (orderProvider.billingAddressIndex == null && _billingAddress && !orderProvider.sameAsBilling)){
                        //   // Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context) => const SavedBillingAddressListScreen()));
                        //   // showCustomSnackBar(getTranslated('select_a_billing_address', context), context, isToaster: true);
                        //
                        // }
                        //
                        // // else if (orderProvider.isCheckCreateAccount && orderProvider.passwordController.text.isEmpty) {
                        // //   showCustomSnackBar(getTranslated('password_is_required', context), context);
                        // // } else if (orderProvider.isCheckCreateAccount && orderProvider.passwordController.text.length < 8){
                        // //   showCustomSnackBar(getTranslated('minimum_password_is_8_character', context), context);
                        // // } else if (orderProvider.isCheckCreateAccount && orderProvider.confirmPasswordController.text.isEmpty){
                        // //   showCustomSnackBar(getTranslated('confirm_password_must_be_required', context), context);
                        // // }else if (orderProvider.isCheckCreateAccount && (orderProvider.passwordController.text != orderProvider.confirmPasswordController.text)) {
                        // //   showCustomSnackBar(getTranslated('confirm_password_not_matched', context), context);
                        // // }
                        //
                        // else {
                        //   if(!orderProvider.isCheckCreateAccount || (orderProvider.isCheckCreateAccount && (passwordFormKey.currentState?.validate() ?? false))) {
                        //     String orderNote = orderProvider.orderNoteController.text.trim();
                        //     // String couponCode = couponProvider.discount != null && couponProvider.discount != 0? couponProvider.couponCode : '';
                        //     // String couponCodeAmount = couponProvider.discount != null && couponProvider.discount != 0?
                        //     // couponProvider.discount.toString() : '0';
                        //
                        //     String addressId = '';
                        //     // !widget.onlyDigital? locationProvider.addressList![orderProvider.addressIndex!].id.toString():'';
                        //     String billingAddressId = '';
                        //     // (_billingAddress)? orderProvider.sameAsBilling? addressId:
                        //     // locationProvider.addressList![orderProvider.billingAddressIndex!].id.toString() : '';
                        //
                        //
                        //     // orderProvider.addressIndex != null ?
                        //     // locationProvider.addressList![orderProvider.addressIndex!].id.toString() : '';
                        //     //
                        //     // String billingAddressId = (_billingAddress)?
                        //     // !orderProvider.sameAsBilling ?
                        //     // locationProvider.addressList![orderProvider.billingAddressIndex!].id.toString() : locationProvider.addressList![orderProvider.addressIndex!].id.toString() : '';
                        //
                        //
                        //
                        //     if(orderProvider.paymentMethodIndex != -1){
                        //       orderProvider.digitalPaymentPlaceOrder(
                        //           orderNote: orderNote,
                        //           customerId: Provider.of<AuthController>(context, listen: false).isLoggedIn()?
                        //           profileProvider.userInfoModel?.id.toString() : Provider.of<AuthController>(context, listen: false).getGuestToken(),
                        //           addressId: addressId,
                        //           billingAddressId: billingAddressId,
                        //           couponCode: 'couponCode',
                        //           couponDiscount: 'couponCodeAmount',
                        //           paymentMethod: orderProvider.selectedDigitalPaymentMethodName);
                        //
                        //     }else if (orderProvider.codChecked && !widget.onlyDigital){
                        //       orderProvider.placeOrder(callback: _callback,
                        //           addressID : addressId,
                        //           couponCode : 'couponCode',
                        //           couponAmount : 'couponCodeAmount',
                        //           billingAddressId : billingAddressId,
                        //           orderNote : orderNote);}
                        //
                        //     else if(orderProvider.offlineChecked){
                        //       //Navigator.of(context).push(MaterialPageRoute(builder: (_)=>
                        //          // OfflinePaymentScreen(payableAmount: _order, callback: _callback)));
                        //       }
                        //
                        //     else if(orderProvider.walletChecked){
                        //       showAnimatedDialog(context, WalletPaymentWidget(
                        //           currentBalance: profileProvider.balance ?? 0,
                        //           orderAmount: _order + widget.shippingFee - widget.discount - _couponDiscount! + widget.tax,
                        //           onTap: (){if(profileProvider.balance! <
                        //               (_order + widget.shippingFee - widget.discount - _couponDiscount! + widget.tax)){
                        //             showCustomSnackBar(getTranslated('insufficient_balance', context), context, isToaster: true);
                        //           }else{
                        //             Navigator.pop(context);
                        //             orderProvider.placeOrder(callback: _callback,wallet: true,
                        //                 addressID : addressId,
                        //                 couponCode : 'couponCode',
                        //                 couponAmount : 'couponCodeAmount',
                        //                 billingAddressId : billingAddressId,
                        //                 orderNote : orderNote);
                        //
                        //           }}), dismissible: false, willFlip: true);
                        //     }
                        //     else {
                        //       showModalBottomSheet(
                        //         context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
                        //         builder: (c) =>   PaymentMethodBottomSheetWidget(onlyDigital: widget.onlyDigital),
                        //       );
                        //     }
                        //   }
                        // }

                      },
                      buttonText: 'অর্ডার করুন',
                    ),
                  );
                }
              );
            }
          );
        }
      ),

      appBar: CustomAppBar(title: getTranslated('checkout', context), showMenu: false, ),
      body: Consumer<AuthController>(
        builder: (context, authProvider,_) {
          return Consumer<CheckoutController>(
            builder: (context, orderProvider,_) {
              return Column(children: [

                  Expanded(child: ListView(physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(0), children: [

                      const SizedBox(height: Dimensions.paddingSizeSmall),
                      Padding(padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
                        child: ShippingDetailsWidget(
                          hasPhysical: true,
                          billingAddress: false,
                          phoneNumber: phone,
                          address: address,
                          onSubmit: (value1, value2){
                            setState(() {
                              phone = value1;
                              address = value2;
                            });

                            print("==12==>>${value1}===");
                            print("==23==>>${value2}===");
                          },
                          passwordFormKey: passwordFormKey)
                      ),

                     Padding(padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                      child: ChoosePaymentWidget(onlyDigital: widget.onlyDigital)),


                      const SizedBox(height: Dimensions.paddingSizeSmall),
                                            Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Theme.of(context).dividerColor.withOpacity(0.12),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.receipt_long_outlined,
                                  size: 20,
                                  color: Theme.of(context).primaryColor,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  getTranslated('order_summary', context) ?? 'অর্ডার সামারি',
                                  style: textBold.copyWith(
                                    fontSize: 15,
                                    color: Theme.of(context).textTheme.bodyLarge?.color,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 18, thickness: 0.8),
                            Consumer<CheckoutController>(
                              builder: (context, checkoutController, child) {
                                _couponDiscount = 12;
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    widget.resolvedQuantity > 1
                                        ? AmountWidget(
                                            title: '${getTranslated('sub_total', context)} (${widget.resolvedQuantity} ${getTranslated('items', context)})',
                                            amount: PriceConverter.convertPrice(context, widget.resolvedPrice),
                                          )
                                        : AmountWidget(
                                            title: '${getTranslated('sub_total', context)} (${widget.resolvedQuantity} ${getTranslated('item', context)})',
                                            amount: PriceConverter.convertPrice(context, widget.resolvedPrice),
                                          ),
                                    AmountWidget(
                                      title: getTranslated('shipping_fee', context),
                                      amount: PriceConverter.convertPrice(
                                        context,
                                        orderProvider.selectedDeliveryOption == 1
                                            ? 70
                                            : orderProvider.selectedDeliveryOption == 3
                                                ? 0
                                                : 150,
                                      ),
                                    ),
                                    Divider(height: 12, color: Theme.of(context).dividerColor.withOpacity(0.2)),
                                    AmountWidget(
                                      title: getTranslated('total_payable', context),
                                      amount: PriceConverter.convertPrice(
                                        context,
                                        (widget.resolvedPrice +
                                            (orderProvider.selectedDeliveryOption == 1
                                                ? 70
                                                : orderProvider.selectedDeliveryOption == 3
                                                    ? 0
                                                    : 150)),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Theme.of(context).dividerColor.withOpacity(0.12),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.note_alt_outlined,
                                  size: 20,
                                  color: Theme.of(context).primaryColor,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'অর্ডার নোট',
                                  style: textBold.copyWith(
                                    fontSize: 15,
                                    color: Theme.of(context).textTheme.bodyLarge?.color,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            CustomTextFieldWidget(
                              hintText: getTranslated('enter_note', context),
                              inputType: TextInputType.multiline,
                              inputAction: TextInputAction.done,
                              maxLines: 3,
                              focusNode: _orderNoteNode,
                              controller: orderProvider.orderNoteController,
                            ),
                          ],
                        ),
                      ),
                    ]),
                  ),
                ],
              );
            }
          );
        }
      ),
    );
  }

  void _callback(bool isSuccess, String message, String orderID, bool createAccount) async {
    if(isSuccess) {
        // The cart's items are in this order now; leaving them would invite a second order by mistake.
        if (widget.isLocalCart) {
          Provider.of<LocalCartController>(context, listen: false).clearCart();
        }
        Navigator.of(Get.context!).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const DashBoardScreen()), (route) => false);
        showAnimatedDialog(context, OrderPlaceDialogWidget(
          icon: Icons.check,
          title: getTranslated(createAccount ? 'order_placed_Account_Created' : 'order_placed', context),
          description: getTranslated('your_order_placed', context),
          isFailed: false,
        ), dismissible: false, willFlip: true);
    }else {
      showCustomSnackBar(message, context, isToaster: true);
    }
  }
}


