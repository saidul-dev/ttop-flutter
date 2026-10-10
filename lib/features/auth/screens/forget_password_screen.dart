import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/helper/velidate_check.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/controllers/splash_controller.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/animated_custom_dialog_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_button_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/success_dialog_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_textfield_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/screens/otp_verification_screen.dart';
import 'package:provider/provider.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});
  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final TextEditingController _controller = TextEditingController();
  final GlobalKey<ScaffoldMessengerState> _key = GlobalKey();
  final TextEditingController _numberController = TextEditingController();
  final GlobalKey<FormState> forgetFormKey = GlobalKey<FormState>();


  @override
  void initState() {
    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _key,

      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            Navigator.pop(context); // Navigates back to the previous screen
          },
        ),
      ),

      body: Consumer<AuthController>(
        builder: (context, authProvider,_) {
          return Consumer<SplashController>(
            builder: (context, splashProvider, _) {
              return Form(
                key: forgetFormKey,
                child: ListView(padding: const EdgeInsets.all(Dimensions.paddingSizeDefault), children: [
                  Center(child: Padding(padding: const EdgeInsets.all(50),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10.0),
                        child: Image.asset(Images.icon, width: 100, height: 100, fit: BoxFit.cover)
                      )
                  )),

                  Text(getTranslated('write_11_digit_phone_number', context)!, style: textMedium.copyWith(fontSize: Dimensions.fontSizeLarge)),


                  Row(children: [
                    Expanded(flex: 1, child: Divider(thickness: 1,
                        color: Theme.of(context).primaryColor)),
                    Expanded(flex: 2, child: Divider(thickness: 0.2,
                        color: Theme.of(context).primaryColor))]),


                  // Text(getTranslated('send_otp_in_your_phone_number', context)!,
                  //     style: titilliumRegular.copyWith(color: Theme.of(context).hintColor,
                  //         fontSize: Dimensions.fontSizeDefault)),
                  const SizedBox(height: Dimensions.paddingSizeLarge),

                  CustomTextFieldWidget(
                    controller: _controller,
                    labelText: getTranslated('phone_number', context),
                    hintText: getTranslated('enter_phone_number', context),
                    inputAction: TextInputAction.done,
                    inputType: TextInputType.phone,
                    required: true,
                  ),
                  const SizedBox(height: 100),


                  CustomButton(
                    isLoading: authProvider.isLoading,
                    buttonText:  getTranslated('send_otp', context),
                    onTap: () {
                      String phoneNumber = _controller.text;

                      if (phoneNumber.isEmpty) {
                        showCustomSnackBar('ফোন নম্বর লিখুন', context);
                      } else if (phoneNumber.length != 11) {
                        print('ফোন নম্বর অবশ্যই ১১ সংখ্যার হতে হবে।');
                        showCustomSnackBar('ফোন নম্বর অবশ্যই ১১ সংখ্যার হতে হবে', context);
                      } else if (!RegExp(r'^[0-9]+$').hasMatch(phoneNumber)) {
                        showCustomSnackBar('ফোন নম্বরে কেবলমাত্র সংখ্যা থাকতে পারে', context);
                      } else {


                        authProvider.sendOTPtoPhone(phoneNumber).then((value) {
                          if(value.response?.statusCode == 200) {
                            FocusScopeNode currentFocus = FocusScope.of(context);
                            if (!currentFocus.hasPrimaryFocus) {
                              currentFocus.unfocus();
                            }
                            //_controller.clear();
                            Navigator.push(context, MaterialPageRoute(
                              builder: (_) => VerificationScreen('', _controller.text.trim(),''), settings: RouteSettings(arguments: 'number')),
                            );



                            // showAnimatedDialog(context, SuccessDialog(
                            //   icon: Icons.send,
                            //   title: getTranslated('sent', context),
                            //   description: getTranslated('recovery_link_sent', context),
                            //   rotateAngle: 5.5,
                            // ), dismissible: false);
                          }else{
                            showCustomSnackBar('ওটিপি পাঠাতে ব্যর্থ হয়েছে। অনুগ্রহ করে আবার চেষ্টা করুন', context);
                          }
                        });
                      }
                    },

                  ),
                ]),
              );
            }
          );
        }
      ),
    );
  }
}

