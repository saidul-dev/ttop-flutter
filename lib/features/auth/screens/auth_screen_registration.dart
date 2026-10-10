import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custome_drawer.dart';
import 'package:flutter_sixvalley_ecommerce/features/dashboard/screens/dashboard_screen.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/widgets/sign_up_widget.dart';
import 'package:provider/provider.dart';

class AuthScreenRegistrationRegistrationRegistration extends StatefulWidget{
  final bool fromLogout;
  final String phoneNumber;
  const AuthScreenRegistrationRegistrationRegistration({super.key, this.fromLogout = false, required this.phoneNumber});

  @override
  State<AuthScreenRegistrationRegistrationRegistration> createState() => _AuthScreenRegistrationRegistrationRegistrationState();
}

class _AuthScreenRegistrationRegistrationRegistrationState extends State<AuthScreenRegistrationRegistrationRegistration> with SingleTickerProviderStateMixin {


  @override
  void initState() {
   // Provider.of<AuthController>(context, listen: false).updateSelectedIndex(0, notify: false);
    super.initState();
  }
  bool scrolled = false;
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (val) async {
        Future.delayed(Duration.zero, () {
          if( 1 == 1) {
            if(Navigator.canPop(context)) {
              Navigator.of(context).pop();
            }else{
              if (widget.fromLogout) {
                if (!Provider.of<AuthController>(context, listen: false).isLoading) {
                  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const DashBoardScreen()), (route) => false);
                }
              } else {
                //Navigator.of(context).pop();
              }
              //showModalBottomSheet(backgroundColor: Colors.transparent, context: context, builder: (_)=> const AppExitCard());
            }
          }
          //return val;
        });
      },
      child: Scaffold(
        appBar: const CustomAppBar(title: ''),
        drawer: CustomDrawer(),
        body: Consumer<AuthController>(
            builder: (context, authProvider,_) {
              return Column(children: [
                Stack(children: [

                  Container(height: 200, decoration: BoxDecoration(color: Theme.of(context).primaryColor)),
                  Image.asset(Images.loginBg,fit: BoxFit.cover,height: 200, opacity : const AlwaysStoppedAnimation(.15)),

                  Padding(padding: EdgeInsets.only(top: MediaQuery.of(context).size.height * .05),
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        ClipRRect(
                            borderRadius: BorderRadius.circular(10.0),
                            child: Image.asset(Images.icon, width: 100, height: 100, fit: BoxFit.cover))
                      ]
                      )
                  ),
                ]),

                AnimatedContainer(transform: Matrix4.translationValues(0, -20, 0),
                  curve: Curves.fastOutSlowIn,
                  decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(40))),
                  duration: const Duration(seconds: 2),
                  padding: EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraOverLarge, vertical: Dimensions.paddingSizeDefault),
                  child: Row(mainAxisSize: MainAxisSize.max, crossAxisAlignment: CrossAxisAlignment.center, children: [

                    InkWell(onTap: () {},
                      child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
                        Text(getTranslated('registerr', context)!, style: authProvider.selectedIndex == 0 ?
                        textRegular.copyWith(color: Theme.of(context).primaryColor, fontSize: Dimensions.fontSizeLarge) :
                        textRegular.copyWith(fontSize: Dimensions.fontSizeLarge)),
                        Container(height: 3, width: 90, margin: const EdgeInsets.only(top: 8),
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall),
                                color:  Theme.of(context).primaryColor))])),
                    const SizedBox(width: Dimensions.paddingSizeExtraLarge),
                    Row(children: [])

                  ]),
                ),

                Expanded(child: SingleChildScrollView(
                  padding: EdgeInsets.zero,
                  child: SignUpWidget(phoneNumber: widget.phoneNumber),
                )),

              ],
              );
            }
        ),
      ),
    );
  }
}

