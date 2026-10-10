import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/domain/models/login_auth_data.dart';
import 'package:flutter_sixvalley_ecommerce/features/wallet/controllers/wallet_controller.dart';
import 'package:provider/provider.dart';

class WithdrawRequestScreen extends StatefulWidget {
  @override
  State<WithdrawRequestScreen> createState() => _WithdrawRequestScreenState();
}

class _WithdrawRequestScreenState extends State<WithdrawRequestScreen> {
  final TextEditingController amountController = TextEditingController();
  final TextEditingController noteController = TextEditingController();
  UserData? _userData;

  @override
  void initState() {
    _userData = Provider.of<AuthController>(context, listen: false).userData;

    if(Provider.of<WalletController>(context, listen: false).walletTransactionModel != null) {
      amountController.text = Provider.of<WalletController>(context, listen: false).walletTransactionModel?.totalPoints?.toStringAsFixed(2) ?? '0';
    } else {
      Provider.of<WalletController>(context, listen: false).getTransactionPointList(_userData?.id ?? 0).then(
        (_){
          amountController.text = Provider.of<WalletController>(context, listen: false).walletTransactionModel?.totalPoints?.toStringAsFixed(2) ?? '0';
        }
      );
    }

    amountController.text = '5.0';

    super.initState();
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("উইথড্র রিকোয়েস্ট")),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Consumer<WalletController>(
            builder: (context, walletProvider,_) {
            return Column(
              children: [
                // 🔹 Top Portion - Form Fields
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 5,
                        spreadRadius: 2,
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      // Amount Field
                      TextField(
                        enabled: false,
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: "পয়েন্ট",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          prefixIcon: Icon(Icons.loyalty),
                        ),
                      ),
                      SizedBox(height: 10),

                      // Note Field
                      TextField(
                        controller: noteController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: "নোট: পেমেন্ট পদ্ধতির বিস্তারিত",
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Request Button
                      SizedBox(
                        width: double.infinity,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [

                            SizedBox(
                              width:150,
                              child: ElevatedButton(
                                onPressed: () {
                                  if(amountController.text.isEmpty || amountController.text == '0'){
                                    showCustomSnackBar('আপনার পর্যাপ্ত পয়েন্ট নেই', context);
                                  } else if(noteController.text.trim().isEmpty) {
                                    showCustomSnackBar('পেমেন্ট নোট খালি রাখা যাবে না।', context);
                                  } else {
                                    walletProvider.withdrawRequest(
                                      _userData?.id.toString() ?? '' , amountController.text, noteController.text
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(vertical: 10),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  backgroundColor: Theme.of(context).primaryColor,
                                ),
                                child: walletProvider.isReqConvert ? const Center(child: CircularProgressIndicator()) : Text(
                                  "রিকোয়েস্ট করুন",
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                              ),
                            )

                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }
        ),
      ),
    );
  }
}
