import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/api_response.dart';
import 'package:flutter_sixvalley_ecommerce/features/dashboard/screens/dashboard_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/wallet/domain/models/transaction_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/wallet/domain/models/wallet_bonus_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/wallet/domain/services/wallet_service_interface.dart';
import 'package:flutter_sixvalley_ecommerce/features/wallet/screens/add_fund_to_wallet_screen.dart';
import 'package:flutter_sixvalley_ecommerce/helper/api_checker.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';

class WalletController extends ChangeNotifier {
  final WalletServiceInterface walletServiceInterface;
  WalletController({required this.walletServiceInterface});


  bool _isLoading = false;
  bool _firstLoading = false;
  bool _isConvert = false;
  bool get isConvert => _isConvert;

  bool _isReqConvert = false;
  bool get isReqConvert => _isReqConvert;

  bool get isLoading => _isLoading;
  bool get firstLoading => _firstLoading;
  int? _transactionPageSize;
  int? get transactionPageSize=> _transactionPageSize;
  TransactionPointsModel? _walletTransactionModel;
  TransactionPointsModel? get walletTransactionModel => _walletTransactionModel;



  Future<void> getTransactionPointList(int offset) async {
    ApiResponse apiResponse = await walletServiceInterface.getWalletTransactionList(offset, '');
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      _walletTransactionModel = TransactionPointsModel.fromJson(apiResponse.response!.data);
      print("===WalletTransctionModel===>>${_walletTransactionModel?.toJson()}");
    } else {
      ApiChecker.checkApi( apiResponse);
    }
    notifyListeners();
  }


  void showBottomLoader() {
    _isLoading = true;
    notifyListeners();
  }

  void removeFirstLoading() {
    _firstLoading = true;
    notifyListeners();
  }

  Future <void> withdrawRequest(String userId, String amount, String note) async {
    _isReqConvert = true;
    notifyListeners();
    ApiResponse apiResponse = await walletServiceInterface.addFundToWallet(userId, amount, note);

    print("====Apiresponce=======>>>${apiResponse.response?.data}");
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      _isReqConvert= false;
      
      getTransactionPointList(int.parse(userId));
      // Navigator.pushReplacement(Get.context!, MaterialPageRoute(builder: (_) =>
      //     AddFundToWalletScreen(url: apiResponse.response!.data['redirect_link'])));
      showCustomSnackBar(apiResponse.response?.data, Get.context!, isError: false);
      Navigator.of(Get.context!).pushReplacement(MaterialPageRoute(builder: (BuildContext context) => const DashBoardScreen()));
    }else{
      _isReqConvert = false;
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
  }



  WalletBonusModel? walletBonusModel;
  Future<void> getWalletBonusBannerList() async {
    ApiResponse apiResponse = await walletServiceInterface.getWalletBonusBannerList();
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      walletBonusModel = WalletBonusModel.fromJson(apiResponse.response?.data);
    } else {
      ApiChecker.checkApi( apiResponse);
    }
    notifyListeners();
  }

  int currentIndex = 0;
  void setCurrentIndex(int index) {
    currentIndex = index;
    notifyListeners();
  }


  List<String> types = ['all','order_place','loyalty_point', 'add_fund', 'add_fund_by_admin', 'order_refund'];
  List<String> filterTypes = ["All Transaction", "Order Transactions", "Converted from Loyalty Point", 'Added via Payment Method', 'Add Fund by Admin', 'Order refund'];

  String selectedFilterType = 'all_transaction';
  int selectedIndexForFilter = 0;
  void setSelectedFilterType(String type, int index, {bool reload = true}){
    selectedIndexForFilter = index;
    if(type == filterTypes[0]){
      selectedFilterType = types[0];
    }else if(type == filterTypes[1]){
      selectedFilterType = types[1];
    }else if(type == filterTypes[2]){
      selectedFilterType = types[2];
    }else if(type == filterTypes[3]){
      selectedFilterType = types[3];
    }else if(type == filterTypes[4]){
      selectedFilterType = types[4];
    }else if(type == filterTypes[5]){
      selectedFilterType = types[5];
    }
    //getTransactionList(Get.context!, 1, selectedFilterType);

    if(reload){
      notifyListeners();
    }

  }



}
