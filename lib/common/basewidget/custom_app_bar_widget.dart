import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/screens/auth_screen_login.dart';
import 'package:flutter_sixvalley_ecommerce/features/dashboard/screens/dashboard_screen.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:provider/provider.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool isBackButtonExist;
  final bool showActionButton;
  final Function()? onBackPressed;
  final bool centerTitle;
  final double? fontSize;
  final bool showResetIcon;
  final Widget? reset;
  final bool showLogo;
  final bool showMenu;
  final bool showAuthAction;

  const CustomAppBar({
    super.key,
    required this.title,
    this.isBackButtonExist = true,
    this.onBackPressed,
    this.centerTitle = false,
    this.showActionButton = true,
    this.fontSize,
    this.showResetIcon = false,
    this.reset,
    this.showLogo = false,
    this.showMenu = true,
    this.showAuthAction = false,
  });

  @override
  Widget build(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(50.0),
      child: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        toolbarHeight: 50,
        iconTheme: IconThemeData(color: Theme.of(context).textTheme.bodyLarge?.color),
        automaticallyImplyLeading: false,
        title: Semantics(
          button: true,
          label: 'Home',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _goHome(context),
            child: Image.asset(
              Images.logoWithNameImage,
              height: 44,
              width: 114,
              fit: BoxFit.contain,
            ),
          ),
        ),
        centerTitle: true,
        excludeHeaderSemantics: true,
        titleSpacing: 0,
        elevation: 1,
        clipBehavior: Clip.none,
        shadowColor: Theme.of(context).primaryColor.withOpacity(.1),
        leadingWidth: 50,
        leading: showMenu
            ? IconButton(
                icon: Icon(
                  Icons.menu,
                  size: 32,
                  color: Theme.of(context).primaryColor,
                ),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              )
            : null,
        actions: showAuthAction
            ? [
                Consumer<AuthController>(
                  builder: (context, authController, _) {
                    if (authController.isLoggedIn()) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(right: Dimensions.paddingSizeSmall),
                      child: Center(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const AuthScreen()),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Theme.of(context).primaryColor.withOpacity(0.45),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.person_outline_rounded,
                                  size: 15,
                                  color: Theme.of(context).primaryColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'লগইন / রেজি.',
                                  style: textMedium.copyWith(
                                    fontSize: 11,
                                    color: Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ]
            : null,
      ),
    );
  }

  /// Logo tap: on a dashboard tab, switch to the home tab; on any other screen, go back to the
  /// dashboard's home tab, closing the screens on top.
  void _goHome(BuildContext context) {
    final dashboard = context.findAncestorStateOfType<DashBoardScreenState>();
    if (dashboard != null) {
      dashboard.showHomeTab();
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const DashBoardScreen()),
      (route) => false,
    );
  }

  @override
  Size get preferredSize => Size(MediaQuery.of(Get.context!).size.width, 50);
}