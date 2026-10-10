import 'dart:convert';

import 'package:flutter_sixvalley_ecommerce/data/model/api_response.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/domain/models/place_order_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/domain/services/checkout_service_interface.dart';
import 'package:flutter_sixvalley_ecommerce/helper/api_checker.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/screens/digital_payment_order_place_screen.dart';
import 'package:flutter_sslcommerz/model/SSLCAdditionalInitializer.dart';
import 'package:flutter_sslcommerz/model/SSLCCustomerInfoInitializer.dart';
import 'package:flutter_sslcommerz/model/SSLCEMITransactionInitializer.dart';
import 'package:flutter_sslcommerz/model/SSLCSdkType.dart';
import 'package:flutter_sslcommerz/model/SSLCShipmentInfoInitializer.dart';
import 'package:flutter_sslcommerz/model/SSLCTransactionInfoModel.dart';
import 'package:flutter_sslcommerz/model/SSLCommerzInitialization.dart';
import 'package:flutter_sslcommerz/model/SSLCurrencyType.dart';
import 'package:flutter_sslcommerz/sslcommerz.dart';


//enum paymentStatus {}

class CheckoutController with ChangeNotifier {
  final CheckoutServiceInterface checkoutServiceInterface;
  CheckoutController({required this.checkoutServiceInterface});

  int? _addressIndex;
  int? _billingAddressIndex;
  int? get billingAddressIndex => _billingAddressIndex;
  int? _shippingIndex;
  bool _isLoading = false;
  bool _isCheckCreateAccount = false;
  bool _newUser = false;

  int _paymentMethodIndex = -1;
  bool _onlyDigital = true;
  bool get onlyDigital => _onlyDigital;
  int? get addressIndex => _addressIndex;
  int? get shippingIndex => _shippingIndex;
  bool get isLoading => _isLoading;
  int get paymentMethodIndex => _paymentMethodIndex;
  bool get isCheckCreateAccount => _isCheckCreateAccount;


  List<String> deliveryOptions = ['ঢাকার ভিতরে', 'ঢাকার বাইরে'];

  int? _selectedDeliveryOption = 1;
  int? get selectedDeliveryOption => _selectedDeliveryOption;







  String selectedPaymentName = '';
  void setSelectedPayment(String payment){
    selectedPaymentName = payment;
    notifyListeners();
  }



  void setSelectedDeliveryOption(int payment){
    _selectedDeliveryOption = payment;
    notifyListeners();
  }


  final TextEditingController orderNoteController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  List<String> inputValueList = [];



  Future<void> placeOrder({required Function callback,
    // String? addressID,
    // String? couponCode, String? couponAmount,
    // String? billingAddressId, String? orderNote, String? transactionId,
    // String? paymentNote, int? id, String? name,bool isfOffline = false, bool wallet = false
    PlaceOrderModel? placeOrderModel
  }) async {
    for(TextEditingController textEditingController in inputFieldControllerList) {
      inputValueList.add(textEditingController.text.trim());

    }

    _isLoading = true;
    _newUser = false;
    notifyListeners();

    print("====SSlCommarzResponce=====>>SSlCall111");
    sslcommerz();

    ApiResponse apiResponse;
    // isfOffline?
    // apiResponse = await checkoutServiceInterface.offlinePaymentPlaceOrder(addressID, couponCode,couponAmount, billingAddressId, orderNote, keyList, inputValueList, offlineMethodSelectedId, offlineMethodSelectedName, paymentNote, _isCheckCreateAccount, passwordController.text.trim()):
    // wallet?
    // apiResponse = await checkoutServiceInterface.walletPaymentPlaceOrder(addressID, couponCode,couponAmount, billingAddressId, orderNote, _isCheckCreateAccount, passwordController.text.trim()):
    // apiResponse = await checkoutServiceInterface.cashOnDeliveryPlaceOrder(placeOrderModel!);
    //
    // if (apiResponse.response != null && apiResponse.response!.statusCode == 201) {
    //   print("====PlaceOrderApiResponce====>>${apiResponse.response!.data}");
    //
    //   _isCheckCreateAccount = false;
    //   _isLoading = false;
    //   _selectedDeliveryOption = 1;
    //   _paymentMethodIndex = -1;
    //   sameAsBilling = false;
    //
    //
    //   // OrderResponseModel orderResponseModel = OrderResponseModel.from
    //
    //   /// toDo  Order Payment
    //   // placeOrderPayment
    //
    //   String message = apiResponse.response!.data.toString();
    //   callback(true, message, '', _newUser);
    // } else {
    //   _isLoading = false;
    //  ApiChecker.checkApi(apiResponse);
    // }
    notifyListeners();
  }






  void sslcommerz() async {
  String uniqueTranId = "T${DateTime.now().millisecondsSinceEpoch}";

    Sslcommerz sslcommerz = Sslcommerz(
      initializer: SSLCommerzInitialization(
        multi_card_name: "visa,master,bkash",
        currency: SSLCurrencyType.BDT,
        product_category: "Digital Product",
        sdkType: SSLCSdkType.LIVE,
        store_id: "ttopresellershop0live",
        store_passwd: "665E027AC18DC54750",
        total_amount: 1.00,
        tran_id: uniqueTranId,
      ),
    );


    await Future.delayed(const Duration(seconds: 10));

    final response = await sslcommerz.payNow();

    if (response.status == 'VALID') {
      print(jsonEncode(response));

      print('Payment completed, TRX ID: ${response.tranId}');
      print(response.tranDate);
    }

    if (response.status == 'Closed') {
      print('Payment closed');
    }

    if (response.status == 'FAILED') {
      print('Payment failed');
      print(jsonEncode(response));
    }

    _isLoading = false;
    notifyListeners();
  }



  void placeOrderPayment() async {
    print("====SSlCommarzResponce=====>>SSlCall");

    // Sslcommerz? sslcommerz;

    //   Sslcommerz  sslcommerz = Sslcommerz(
    //     initializer: SSLCommerzInitialization(
    //       multi_card_name: "visa,bkash",
    //       currency: SSLCurrencyType.BDT,
    //       product_category: "Food",
    //       sdkType:
    //       // _sdkType == SdkType.TESTBOX
    //       // ? SSLCSdkType.TESTBOX:
    //       SSLCSdkType.LIVE,
    //       store_id: 'u1rAichangePasswd',
    //       store_passwd: 'editu1rAi',
    //       total_amount: 1.0,
    //       tran_id: "Ttop6547889",
    //     ),
    //   );
    //
    // sslcommerz
    //     .addShipmentInfoInitializer(
    //   sslcShipmentInfoInitializer: SSLCShipmentInfoInitializer(
    //     shipmentMethod: "yes",
    //     numOfItems: 5,
    //     shipmentDetails: ShipmentDetails(
    //         shipAddress1: "Ship address 1",
    //         shipCity: "Faridpur",
    //         shipCountry: "Bangladesh",
    //         shipName: "Ship name 1",
    //         shipPostCode: "7860"),
    //   ),
    // );
    //     sslcommerz.addCustomerInfoInitializer(
    //   customerInfoInitializer: SSLCCustomerInfoInitializer(
    //     customerState: "Chattogram",
    //     customerName: "Abu Sayed Chowdhury",
    //     customerEmail: "abc@gmail.com",
    //     customerAddress1: "Anderkilla",
    //     customerCity: "Chattogram",
    //     customerPostCode: "200",
    //     customerCountry: "Bangladesh",
    //     customerPhone: '0174455588',
    //   ),
    // );
    //
    // final responce = await sslcommerz!.payNow();


    try {
      String uniqueTranId = "T${DateTime.now().millisecondsSinceEpoch}";

      Sslcommerz sslcommerz = Sslcommerz(
        initializer: SSLCommerzInitialization(
          ipn_url: 'http://www.ttopresellershop.com',
          multi_card_name: "bkash",
          currency: SSLCurrencyType.BDT,
          product_category: "ecommerce",
          sdkType: SSLCSdkType.LIVE, // Use LIVE for production, TESTBOX for testing
          store_id: 'ttopresellershop0live',
          store_passwd: '665E027AC18DC54750',
          total_amount: 1.00,
          tran_id: uniqueTranId,
        ),
      );

      var result = await sslcommerz.payNow();
      if (result != null) {
        if (result.status == "VALID") {
          print("Payment Successful: ${result.toJson()}");
        } else {
          print("Payment Failed: ${result.toJson()}");
        }
      } else {
        print("Payment Cancelled");
      }
    } catch (e) {
      print("Error: $e");
    }


    _isLoading = false;
    notifyListeners();
   // print("====SSlCommarzResponce=====>>${responce.toJson()}");

  }


  void setAddressIndex(int index) {
    _addressIndex = index;
    notifyListeners();
  }
  void setBillingAddressIndex(int index) {
    _billingAddressIndex = index;
    notifyListeners();
  }


  void resetPaymentMethod(){
    _paymentMethodIndex = -1;
    codChecked = false;
    walletChecked = false;
    offlineChecked = false;
  }


  void shippingAddressNull(){
    _addressIndex = null;
    notifyListeners();
  }

  void billingAddressNull(){
    _billingAddressIndex = null;
    notifyListeners();
  }

  void setSelectedShippingAddress(int index) {
    _shippingIndex = index;
    notifyListeners();
  }
  void setSelectedBillingAddress(int index) {
    _billingAddressIndex = index;
    notifyListeners();
  }


  bool offlineChecked = false;
  bool codChecked = false;
  bool walletChecked = false;

  void setOfflineChecked(String type){
    if(type == 'offline'){
      offlineChecked = !offlineChecked;
      codChecked = false;
      walletChecked = false;
      _paymentMethodIndex = 3;
      setOfflinePaymentMethodSelectedIndex(0);
    }else if(type == 'cod'){
      codChecked = true;
      offlineChecked = false;
      walletChecked = false;
      _paymentMethodIndex = 1;      offlineChecked = false;

    }else if(type == 'digital'){
      walletChecked = true;
      codChecked = false;
      _paymentMethodIndex = 2;
    }

    notifyListeners();
  }



  String selectedDigitalPaymentMethodName = '';

  void setDigitalPaymentMethodName(int index, String name) {
    _paymentMethodIndex = index;
    selectedDigitalPaymentMethodName = name;
    codChecked = false;
    walletChecked = false;
    offlineChecked = false;
    notifyListeners();
  }


  void digitalOnly(bool value, {bool isUpdate = false}){
    _onlyDigital = value;
    if(isUpdate){
      notifyListeners();
    }

  }



  // OfflinePaymentModel? offlinePaymentModel;
  // Future<ApiResponse> getOfflinePaymentList() async {
  //   ApiResponse apiResponse = await checkoutServiceInterface.offlinePaymentList();
  //   if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
  //     offlineMethodSelectedIndex = 0;
  //     offlinePaymentModel = OfflinePaymentModel.fromJson(apiResponse.response?.data);
  //   }
  //   else {
  //     ApiChecker.checkApi( apiResponse);
  //   }
  //   notifyListeners();
  //   return apiResponse;
  // }

  List<TextEditingController> inputFieldControllerList = [];
  List <String?> keyList = [];
  int offlineMethodSelectedIndex = -1;
  int offlineMethodSelectedId = 0;
  String offlineMethodSelectedName = '';

  void setOfflinePaymentMethodSelectedIndex(int index, {bool notify = true}){
    keyList = [];
    inputFieldControllerList = [];
    offlineMethodSelectedIndex = index;


    if(notify){
      notifyListeners();
    }

  }

  Future<ApiResponse> digitalPaymentPlaceOrder({String? orderNote, String? customerId,
    String? addressId, String? billingAddressId,
    String? couponCode,
    String? couponDiscount,
    String? paymentMethod}) async {
    _isLoading =true;

    ApiResponse apiResponse = await checkoutServiceInterface.digitalPaymentPlaceOrder(orderNote, customerId, addressId, billingAddressId, couponCode, couponDiscount, paymentMethod, _isCheckCreateAccount, passwordController.text.trim());
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      _addressIndex = null;
      _billingAddressIndex = null;
      sameAsBilling = false;
      _isLoading = false;
      // Navigator.pushReplacement(Get.context!, MaterialPageRoute(builder: (_) => DigitalPaymentScreen(url: apiResponse.response?.data['redirect_link'])));

    } else if(apiResponse.error == 'Already registered '){
      _isLoading = false;
      showCustomSnackBar('${getTranslated(apiResponse.error, Get.context!)}', Get.context!);
    } else {
      _isLoading = false;
      showCustomSnackBar('${getTranslated('payment_method_not_properly_configured', Get.context!)}', Get.context!);
    }
    notifyListeners();
    return apiResponse;
  }

  bool sameAsBilling = false;
  void setSameAsBilling(){
    sameAsBilling = !sameAsBilling;
    notifyListeners();
  }

  void clearData(){
    orderNoteController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    _isCheckCreateAccount = false;
  }


  void setIsCheckCreateAccount(bool isCheck, {bool update = true}) {
    _isCheckCreateAccount = isCheck;
    if(update) {
      notifyListeners();
    }
  }

}
