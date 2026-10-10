import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custome_drawer.dart';
import 'package:flutter_sixvalley_ecommerce/features/dashboard/screens/dashboard_screen.dart';
import 'package:flutter_sixvalley_ecommerce/localization/controllers/localization_controller.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/widgets/sign_in_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/widgets/sign_up_widget.dart';
import 'package:provider/provider.dart';

class AuthScreen extends StatefulWidget{
  final bool fromLogout;
  const AuthScreen({super.key, this.fromLogout = false});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with SingleTickerProviderStateMixin {


  @override
  void initState() {
    Provider.of<AuthController>(context, listen: false).updateSelectedIndex(0, notify: false);
    super.initState();
  }
  bool scrolled = false;
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (val) async {
        Future.delayed(Duration.zero, () {
          if (Provider.of<AuthController>(context, listen: false).selectedIndex != 0) {
            Provider.of<AuthController>(context, listen: false).updateSelectedIndex(0);
          } else {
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
                  Container(height: 200, decoration: BoxDecoration(color: Theme.of(context).colorScheme.secondary.withOpacity(0.15))),

                  Padding(padding: EdgeInsets.only(top: MediaQuery.of(context).size.height * .05),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10.0),
                        child: Image.asset(Images.icon, width: 100, height: 100, fit: BoxFit.cover))
                    ]
                    )
                  ),

                  // Positioned(
                  //   top: Dimensions.paddingSizeThirtyFive,
                  //   left:  Provider.of<LocalizationController>(context, listen: false).isLtr ? Dimensions.paddingSizeLarge : null,
                  //   right: Provider.of<LocalizationController>(context, listen: false).isLtr ? null : Dimensions.paddingSizeLarge,
                  //   child: IconButton(
                  //     icon: const Icon(Icons.arrow_back_ios, size: 30, color: Colors.white),
                  //     onPressed: () {
                  //       if(widget.fromLogout) {
                  //         Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const DashBoardScreen()), (route) => false);
                  //       } else {
                  //         Navigator.of(context).pop();
                  //       }
                  //     },
                  //   )
                  // ),

                ]),

                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  transform: Matrix4.translationValues(0, -20, 0),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InkWell(
                        onTap: () => authProvider.updateSelectedIndex(0),
                        child: Column(
                          children: [
                            Text(
                              getTranslated('loginn', context) ?? 'লগইন',
                              style: textBold.copyWith(
                                color: Theme.of(context).primaryColor,
                                fontSize: Dimensions.fontSizeExtraLarge,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              height: 3.5,
                              width: 50,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.zero,
                  child: const SignInWidget(),
              )),

            ],
            );
          }
        ),
      ),
    );
  }
}

