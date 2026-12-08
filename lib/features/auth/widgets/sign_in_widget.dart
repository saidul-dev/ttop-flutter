import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/domain/models/login_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/screens/auth_screen_registration.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/screens/forget_password_screen.dart';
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
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_textfield_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/screens/mobile_verify_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/dashboard/screens/dashboard_screen.dart';
import 'package:provider/provider.dart';
import '../screens/otp_verification_screen.dart';

class SignInWidget extends StatefulWidget {
  const SignInWidget({super.key});

  @override
  SignInWidgetState createState() => SignInWidgetState();
}

class SignInWidgetState extends State<SignInWidget> {
  /// Registration asks for an OTP first. Off for now: users register straight away with their phone
  /// number, no OTP. The OTP screens are kept; set this to true to bring the OTP step back.
  static const bool _registrationNeedsOtp = false;

  TextEditingController? _emailController;
  TextEditingController? _passwordController;
  GlobalKey<FormState>? _formKeyLogin;

  @override
  void initState() {
    super.initState();
    _formKeyLogin = GlobalKey<FormState>();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _emailController!.text = (Provider.of<AuthController>(context, listen: false).getUserEmail());
    _passwordController!.text = (Provider.of<AuthController>(context, listen: false).getUserPassword());
  }

  @override
  void dispose() {
    _emailController!.dispose();
    _passwordController!.dispose();
    super.dispose();
  }

  final FocusNode _emailNode = FocusNode();
  final FocusNode _passNode = FocusNode();
  LoginModel loginBody = LoginModel();

  void loginUser() async {
    if (_formKeyLogin!.currentState!.validate()) {
      _formKeyLogin!.currentState!.save();
      String email = _emailController!.text.trim();
      String password = _passwordController!.text.trim();


      if (Provider.of<AuthController>(context, listen: false).isRemember!) {
        Provider.of<AuthController>(context, listen: false).saveUserEmail(email, password);
      } else {
        Provider.of<AuthController>(context, listen: false).clearUserEmailAndPassword();
      }
      loginBody.email = email;
      loginBody.password = password;


      if(email.isEmpty){
        showCustomSnackBar(getTranslated('user_name_is_required', context), context);
      }else if (password.isEmpty){
        showCustomSnackBar(getTranslated('password_is_required', context), context);
      }else if (password.length<8){
        showCustomSnackBar(getTranslated('minimum_password_length', context), context);
      }else{
        await Provider.of<AuthController>(context, listen: false).login(loginBody, route);
      }

    }
  }

  route() async {
    if (1 == 1) {
      Navigator.pushAndRemoveUntil(Get.context!, MaterialPageRoute(builder: (_) => const DashBoardScreen()), (route) => false);
    } else {

    }
  }

  @override
  Widget build(BuildContext context) {
    Provider.of<AuthController>(context, listen: false).isRemember;

    return Padding(padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
      child: Form(key: _formKeyLogin,
        child: Column(children: [

          // InkWell(
          //   onTap: () {
          //     Provider.of<AuthController>(context, listen: false).getUserData();
          //   },
          //   child: Text("===hello===")
          // ),


            const SizedBox(height: Dimensions.paddingSizeExtraSmall),

            Hero(tag: 'phone',
              child: CustomTextFieldWidget(
                hintText: getTranslated('enter_phone_number', context),
                labelText: getTranslated('phone_number', context),
                focusNode: _emailNode,
                nextFocus: _passNode,
                isRequiredFill: true,
                inputType: TextInputType.phone,
                controller: _emailController,
                prefixIcon: Images.phoneIcon,
                showLabelText: true,
                  required: true,
                  validator: (value) =>ValidateCheck.validateEmptyText(value, "enter_phone_number"))),
            const SizedBox(height: Dimensions.paddingSizeDefault,),


            CustomTextFieldWidget(
              showLabelText: true, required: true,
              labelText: getTranslated('password', context),
              hintText: getTranslated('enter_your_password', context),
              inputAction: TextInputAction.done,
              isPassword: true,
              prefixIcon: Images.pass,
              focusNode: _passNode,
              controller: _passwordController,
                validator: (value) =>ValidateCheck.validateEmptyText(value, 'enter_your_password')),




            const SizedBox(height: Dimensions.paddingSizeLarge),




            Container(margin: const EdgeInsets.only(bottom: 20, top: 30),
              child: Provider.of<AuthController>(context).isLoading ?
              Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor,),),) :
              Hero(tag: "onTap",
              child: CustomButton(onTap: loginUser, buttonText: getTranslated('loginn', context))),),
            const SizedBox(width: Dimensions.paddingSizeDefault),



//            const SocialLoginWidget(),

            Consumer<AuthController>(
              builder: (context, authProvider, _) {
                return GestureDetector(onTap: () {
                    if (!authProvider.isLoading) {
                      // Provider.of<AuthController>(context, listen: false).getGuestIdUrl();
                      Navigator.push(context, MaterialPageRoute(builder: (_) => _registrationNeedsOtp
                          // Old flow: phone number -> OTP code -> registration form.
                          ? const ForgetPasswordScreen()
                          // Straight to the registration form; the phone number is typed there.
                          : const AuthScreenRegistrationRegistrationRegistration(phoneNumber: '')));
                    }
                  },
                  child: Container(width: double.infinity, height: 40, alignment: Alignment.center,
                    decoration: BoxDecoration(color: Colors.transparent, borderRadius: BorderRadius.circular(6),),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text(getTranslated('dont_have_an_account', context)!, style: titleRegular.copyWith(color: ColorResources.getHint(context))),
                        const SizedBox(width: Dimensions.paddingSizeExtraSmall,),
                        Text(getTranslated('register_here', context)!, style: titleHeader),
                      ],
                    ),
                  ),
                );
              }
            ),
          ],
        ),
      ),
    );
  }

}
