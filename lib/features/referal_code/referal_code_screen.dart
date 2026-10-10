import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custome_drawer.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/domain/models/login_auth_data.dart';
import 'package:flutter_sixvalley_ecommerce/features/dashboard/screens/dashboard_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/wallet/controllers/wallet_controller.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:provider/provider.dart';

class ReferralCodeScreen extends StatefulWidget {
  @override
  State<ReferralCodeScreen> createState() => _ReferralCodeScreenState();
}

class _ReferralCodeScreenState extends State<ReferralCodeScreen> {

  @override
  void initState() {
    super.initState();
  }




  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (val) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (BuildContext context) => const DashBoardScreen()));
        return;
      },
      child: Scaffold(
        appBar: const CustomAppBar(title: ''),
        drawer: CustomDrawer(),
        body: Consumer<AuthController>(
            builder: (context, authProvider,_) {
              final String referralCode = authProvider.userData?.referralCode ?? '';
              final bool isPaid = authProvider.userData?.paymentStatus == 'paid';
              print("=======>>$isPaid");
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 16),
                  Text(
                    'আপনার রেফারাল কোড শেয়ার করুন!',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'বন্ধুদের রেফার করুন।',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  // Referral Code Box
                  isPaid?
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.0),
                      border: Border.all(color: Theme.of(context).primaryColor, width: 2),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          referralCode,
                        ),
                        IconButton(
                          icon: Icon(Icons.copy, color: Theme.of(context).primaryColor),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: referralCode));
                            showCustomSnackBar('রেফারাল কোড কপি করা হয়েছে!', context, isError: false);
                          },
                        ),
                      ],
                    ),
                  ): Center(
                    child: Text("রেফারাল কোড পাওয়ার জন্য আপনাকে প্রিমিয়াম ইউজার হতে হবে।",
                      style: titilliumSemiBold.copyWith(color: Theme.of(context).primaryColor, fontSize: Dimensions.fontSizeLarge, ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Share Button
                  ElevatedButton.icon(
                    onPressed: () {
                      showCustomSnackBar('Coming Soon...', context, isError: false);
                    },
                    icon: const Icon(Icons.share, color: Colors.white,),
                    label: const Text('শেয়ার করুন', style: TextStyle(color: Colors.white),),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Referral Benefits
                  Text(
                    'রেফারেল সুবিধা',
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    leading: Icon(Icons.check_circle, color: Theme.of(context).primaryColor),
                    title: const Text('রেফার করার মাধ্যমে আরও বেশি ইনকাম করুন।'),
                  ),
                  ListTile(
                    leading: Icon(Icons.check_circle, color: Theme.of(context).primaryColor),
                    title: const Text('রেফার করুন এবং পয়েন্ট অর্জন করুন, যা কেনাকাটার জন্য ব্যবহার করা যাবে।'),
                  ),
                  ListTile(
                    leading: Icon(Icons.check_circle, color: Theme.of(context).primaryColor),
                    title: const Text('আপনার রেফারেলের মাধ্যমে সীমাহীন সুবিধা উপভোগ করুন।'),
                  ),
                ],
              ),
            );
          }
        ),
      ),
    );
  }
}
