import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/screens/auth_screen_registration.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/controllers/splash_controller.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_button_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/screens/auth_screen_login.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/screens/reset_password_screen.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart';

class VerificationScreen extends StatefulWidget {
  final String tempToken;
  final String mobileNumber;
  final String? email;
  final bool fromForgetPassword;
  final bool fromDigitalProduct;
  final int? orderId;

  const VerificationScreen(this.tempToken, this.mobileNumber, this.email,
      {super.key, this.fromForgetPassword = false,  this.fromDigitalProduct = false, this.orderId});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  Timer? _timer;
  int? _seconds = 0;

  @override
  void initState() {
    super.initState();
    print("===23456==>>${widget.mobileNumber}");
    _startTimer();
  }

  void _startTimer() {
    _seconds = 45;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _seconds = _seconds! - 1;
      if(_seconds == 0) {
        timer.cancel();
        _timer?.cancel();
      }
      setState(() {});
    });
  }



  @override
  void dispose() {
    super.dispose();
    _timer?.cancel();
  }
  @override
  Widget build(BuildContext context) {
    int minutes = (_seconds! / 60).truncate();
    String minutesStr = (minutes % 60).toString().padLeft(2, '0');

    return Scaffold(

      body: Consumer<SplashController>(
          builder: (context, splashProvider, _) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Consumer<AuthController>(
                builder: (context, authProvider, child) => Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
                    const SizedBox(height: 155),
                    Image.asset(Images.icon, width: 100, height: 100,),
                    const SizedBox(height: 40),


                    Padding(padding: const EdgeInsets.symmetric(horizontal: 50),
                      child: Center(child: Text(
                      '${getTranslated('please_enter_4_digit_code', context)}',
                        textAlign: TextAlign.center,)),),


                    Padding(padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 35),
                      child: PinCodeTextField(
                        length: 4,
                        appContext: context,
                        obscureText: false,
                        showCursor: true,
                        keyboardType: TextInputType.number,
                        animationType: AnimationType.fade,
                        pinTheme: PinTheme(
                          shape: PinCodeFieldShape.box,
                          fieldHeight: 60,
                          fieldWidth: 52,
                          borderWidth: 1.5,
                          borderRadius: BorderRadius.circular(12),
                          selectedColor: Theme.of(context).primaryColor,
                          selectedFillColor: Theme.of(context).cardColor,
                          inactiveFillColor: Theme.of(context).cardColor,
                          inactiveColor: Theme.of(context).dividerColor.withOpacity(0.3),
                          activeColor: Theme.of(context).primaryColor,
                          activeFillColor: Theme.of(context).cardColor,
                        ),
                        animationDuration: const Duration(milliseconds: 300),
                        backgroundColor: Colors.transparent,
                        enableActiveFill: true,
                        onChanged: authProvider.updateVerificationCode,
                        beforeTextPaste: (text) {
                          return true;
                        },
                      ),
                    ),


                    if(_seconds! <= 0)
                      Column(children: [
                        Center(child: Text(getTranslated('i_didnt_receive_the_code', context)!,)),


                        Center(child: InkWell(onTap: () {
                          if(1==1){
                            authProvider.sendOTPtoPhone(widget.mobileNumber).then((value) {
                              if (value.response?.statusCode == 200) {
                                _startTimer();
                              }
                            });
                          }
                          },
                          child: Padding(padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                              child: Text(getTranslated('resend_code', context)??"",
                                  style: robotoBold.copyWith(color: Theme.of(context).primaryColor)))))]
                      ),





                    if(_seconds! > 0)
                      Text('${getTranslated('resend_code', context)} ${getTranslated('after', context)} ${_seconds! > 0 ? '$minutesStr:${_seconds! % 60}' : ''} ${'Sec'}'),



                    const SizedBox(height: 48),



                    if(!widget.fromDigitalProduct)
                      Padding(padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
                        child: authProvider.isEnableVerificationCode ? !authProvider.isPhoneNumberVerificationButtonLoading ?
                        CustomButton(buttonText: getTranslated('verify', context),
                          onTap: () {
                            Navigator.pushAndRemoveUntil(context, MaterialPageRoute(
                              builder: (_) => AuthScreenRegistrationRegistrationRegistration(phoneNumber: widget.mobileNumber)),
                              (route) => false);
                          },
                        ):  Center(child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor)))
                            : const SizedBox.shrink(),
                      )


                  ],
                ),
              ),
            );
          }
      ),
    );
  }
}
