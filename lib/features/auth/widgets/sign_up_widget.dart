import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/domain/models/register_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/screens/auth_screen_login.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/widgets/condition_check_box_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/profile/controllers/profile_contrroller.dart';
import 'package:flutter_sixvalley_ecommerce/helper/velidate_check.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/controllers/splash_controller.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_button_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_textfield_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/dashboard/screens/dashboard_screen.dart';
import 'package:provider/provider.dart';
import '../screens/otp_verification_screen.dart';

class SignUpWidget extends StatefulWidget {
  final String phoneNumber;
  const SignUpWidget({super.key, required this.phoneNumber});

  @override
  SignUpWidgetState createState() => SignUpWidgetState();
}

class SignUpWidgetState extends State<SignUpWidget> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _referController = TextEditingController();

  final FocusNode _fNameFocus = FocusNode();
  final FocusNode _lNameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();
  final FocusNode _referFocus = FocusNode();

  RegisterModel register = RegisterModel();
  final GlobalKey<FormState> signUpFormKey = GlobalKey<FormState>();



  route() async {
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => AuthScreen()), (route) => false);
  }


  @override
  void initState() {
    _phoneController.text = widget.phoneNumber;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    return Column(children: [
        Consumer<AuthController>(
          builder: (context, authProvider, _) {
            return Consumer<SplashController>(
              builder: (context, splashProvider,_) {
                return Form(
                  key: signUpFormKey,
                  child: Column(children: [
                    const SizedBox(height: Dimensions.paddingSizeExtraSmall,),
                    Container(
                        margin: const EdgeInsets.only(left: Dimensions.marginSizeDefault, right: Dimensions.marginSizeDefault),
                      child: CustomTextFieldWidget(
                        hintText: getTranslated('first_name', context),
                        labelText: getTranslated('first_name', context),
                        inputType: TextInputType.name,
                        required: true,
                        focusNode: _fNameFocus,
                        nextFocus: _lNameFocus,
                        prefixIcon: Images.username,
                        capitalization: TextCapitalization.words,
                        controller: _firstNameController,
                        validator: (value)  => ValidateCheck.validateEmptyText(value, "first_name_field_is_required"))),


                      Container(margin: const EdgeInsets.only(left: Dimensions.marginSizeDefault,
                          right: Dimensions.marginSizeDefault, top: Dimensions.marginSizeSmall),
                        child: CustomTextFieldWidget(
                          prefixIcon: Images.phoneIcon,
                          // Typed here when registering without OTP; fixed when it came from the OTP step.
                          isEnabled: widget.phoneNumber.isEmpty,
                          hintText: getTranslated('enter_mobile_number', context),
                          labelText: getTranslated('enter_mobile_number', context),
                          controller: _phoneController,
                          focusNode: _phoneFocus,
                          nextFocus: _passwordFocus,
                          required: true,
                          showCodePicker: false,
                          countryDialCode: authProvider.countryDialCode,
                          onCountryChanged: (CountryCode countryCode) {
                            _phoneFocus.requestFocus();
                            authProvider.countryDialCode = countryCode.dialCode!;
                            authProvider.setCountryCode(countryCode.dialCode!);
                          },
                          isAmount: true,
                          validator: (value)=> ValidateCheck.validateEmptyText(value, "phone_must_be_required"),
                          inputAction: TextInputAction.next,
                          inputType: TextInputType.phone)),




                      Container(margin: const EdgeInsets.only(left: Dimensions.marginSizeDefault,
                          right: Dimensions.marginSizeDefault, top: Dimensions.marginSizeSmall),
                        child: CustomTextFieldWidget(
                          hintText: getTranslated('minimum_password_length', context),
                          labelText: getTranslated('password', context),
                          controller: _passwordController,
                          focusNode: _passwordFocus,
                          isPassword: true,required: true,
                          nextFocus: _confirmPasswordFocus,
                          inputAction: TextInputAction.next,
                          validator: (value)=> ValidateCheck.validatePassword(value, "password_must_be_required"),
                          prefixIcon: Images.pass)),



                      Hero(tag: 'user',
                        child: Container(margin: const EdgeInsets.only(left: Dimensions.marginSizeDefault,
                            right: Dimensions.marginSizeDefault, top: Dimensions.marginSizeSmall),
                          child: CustomTextFieldWidget(
                            isPassword: true,required: true,
                            hintText: getTranslated('re_enter_password', context),
                            labelText: getTranslated('re_enter_password', context),
                            controller: _confirmPasswordController,
                            focusNode: _confirmPasswordFocus,
                            inputAction: TextInputAction.done,
                              validator: (value)=> ValidateCheck.validateConfirmPassword(value, _passwordController.text.trim()),
                              prefixIcon: Images.pass))),


                      if(true)
                      Padding(padding: const EdgeInsets.only(top: Dimensions.paddingSizeDefault, left: Dimensions.paddingSizeDefault),
                        child: Row(children: [Text(getTranslated('refer_code', context)??'')])),
                      if(true)
                      Container(margin: const EdgeInsets.only(left: Dimensions.marginSizeDefault,
                          right: Dimensions.marginSizeDefault, top: Dimensions.marginSizeSmall),
                        child: CustomTextFieldWidget(
                          hintText: getTranslated('enter_refer_code', context),
                          labelText: getTranslated('enter_refer_code', context),
                          controller: _referController,
                          focusNode: _referFocus,
                          inputAction: TextInputAction.done)),
                      Padding(
                        padding: const EdgeInsets.only(left: Dimensions.paddingSizeDefault, right: Dimensions.paddingSizeDefault, top: Dimensions.paddingSizeExtraSmall),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text('রেফার কোড না থাকলে খালি রাখুন',
                              style: textRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor)),
                        ),
                      ),

                    const SizedBox(height: Dimensions.paddingSizeDefault),
                    // const ConditionCheckBox(),

                    Container(margin: const EdgeInsets.all(Dimensions.marginSizeLarge), child: Hero(
                      tag: 'onTap',
                      child: CustomButton(
                        isLoading: authProvider.isLoading,
                        onTap: true ?  (){
                          String firstName = _firstNameController.text.trim();
                          String phoneNumber = _phoneController.text.trim();
                          String password = _passwordController.text.trim();

                          String? validateFirstName(String firstName) {
                            if (firstName.isEmpty) {
                              return 'নামের ঘরটি খালি রাখা যাবে না।';
                            }
                            if (firstName.length < 2) {
                              return 'নাম কমপক্ষে ২ অক্ষরের হতে হবে।';
                            }
                            return null;
                          }

                          String? validatePhoneNumber(String phoneNumber) {
                            if (phoneNumber.isEmpty) {
                              return 'ফোন নম্বরের ঘরটি খালি রাখা যাবে না।';
                            }
                            if (!RegExp(r'^\d{11}$').hasMatch(phoneNumber)) {
                              return 'ফোন নম্বর অবশ্যই 11 সংখ্যার হতে হবে।';
                            }
                            return null;
                          }

                          String? validatePassword(String password) {
                            if (password.isEmpty) {
                              return 'পাসওয়ার্ডের ঘরটি খালি রাখা যাবে না।';
                            }
                            if (password.length < 8) {
                              return 'পাসওয়ার্ড কমপক্ষে ৮ অক্ষরের হতে হবে।';
                            }
                            return null;
                          }


                          String? firstNameError = validateFirstName(firstName);
                          String? phoneNumberError = validatePhoneNumber(phoneNumber);
                          String? passwordError = validatePassword(password);

                          // Show errors or proceed
                          if (firstNameError != null) {
                            showCustomSnackBar(firstNameError, context);
                          } else if (phoneNumberError != null) {
                            showCustomSnackBar(phoneNumberError, context);
                          } else if (passwordError != null) {
                            showCustomSnackBar(passwordError, context);
                          }else if (password != _confirmPasswordController.text) {
                            showCustomSnackBar('আপনার দেওয়া পাসওয়ার্ড এবং কনফার্ম পাসওয়ার্ড এক হয়নি। অনুগ্রহ করে আবার যাচাই করুন।', context);
                          } else {
                            if(true) {
                              register.fName = firstName;
                              register.phone = phoneNumber;
                              register.password = password;
                              register.confirmPassword = password;
                              register.referalCode = _referController.text.trim();

                              print("======>>${register.toJson()}");
                              authProvider.registration(register, route);
                            }
                          }
                        } : null, buttonText: getTranslated('register_here', context),
                      ),
                    )),


                    // authProvider.isLoading ? const SizedBox() :
                    // Center(child: Padding(padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeExtraLarge),
                    //   child: InkWell(onTap: () {authProvider.getGuestIdUrl();
                    //     Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashBoardScreen()));},
                    //     child: Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.center, children: [
                    //         Text(getTranslated('skip_for_now', context)!,
                    //           style: titilliumRegular.copyWith(fontSize: Dimensions.fontSizeDefault,
                    //               color: ColorResources.getPrimary(context))),
                    //         Icon(Icons.arrow_forward, size: 15,color: Theme.of(context).primaryColor,)
                    //       ],
                    //     ),
                    //   ),
                    // )),
                    ],
                  ),
                );
              }
            );
          }
        ),
      ],
    );
  }
}
