import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/domain/models/login_auth_data.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/screens/auth_screen_login.dart';
import 'package:flutter_sixvalley_ecommerce/features/dashboard/screens/dashboard_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/controllers/dealer_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/models/dealer_models.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/screens/dealer_new_order_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/screens/dealer_orders_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/screens/dealer_panel_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/screens/dealer_shops_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/screens/dealer_stock_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/screens/dealer_team_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/widgets/dealer_widgets.dart';
import 'package:flutter_sixvalley_ecommerce/features/referal_code/referal_chain_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/referal_code/referal_code_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/wallet/screens/add_fund_to_wallet_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/wallet/screens/wallet_screen.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:provider/provider.dart';

class CustomDrawer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    bool _isLoggedIn = Provider.of<AuthController>(context, listen: false).isLoggedIn();
    UserData? _userData = Provider.of<AuthController>(context, listen: false).userData;
    bool isPaid = _isLoggedIn && _userData?.paymentStatus == 'paid';
    // merchant dealer, dealer and shop accounts get the partner panel menus (website: /dealer)
    final String? partnerRole = _isLoggedIn && DealerRoles.isPartner(_userData?.role) ? _userData?.role : null;

    return Drawer(
      width: MediaQuery.of(context).size.width * 0.7,
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[

          Container(
            color: isPaid ? Colors.green.withOpacity(0.70) : Theme.of(context).primaryColor.withOpacity(0.25),
            child: SizedBox(
              height: (isPaid ? 280 : 200) + (partnerRole != null ? 30 : 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: isPaid ? 30 :0), //
                  CircleAvatar(
                    radius: 40, // Adjust the radius as needed
                    backgroundImage: AssetImage(Images.icon), // Path to your image
                  ),
                  SizedBox(height: 10), //

                  if(_isLoggedIn)...[
                    Text(
                      _userData?.name ?? '',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      _userData?.phone ?? '',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),

                    if(partnerRole != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                        child: Text(DealerText.role(partnerRole),
                            style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold, fontSize: 12)),
                      ),

                    if(isPaid)...[
                      Divider(color: Colors.red,),
                      SizedBox(height: 10),
                      Text("প্রিমিয়াম অ্যাকাউন্ট",
                        style: titilliumSemiBold.copyWith(color: Theme.of(context).primaryColor, fontSize: Dimensions.fontSizeLarge)
                      ),
                      SizedBox(height: 10),

                      Container(
                        padding: const EdgeInsets.all(10), // Padding inside the container
                        decoration: BoxDecoration(
                          color: Colors.white, // White background
                          borderRadius: BorderRadius.circular(50), // Rounded corners
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.5),
                              spreadRadius: 2,
                              blurRadius: 5,
                              offset: Offset(0, 3), // Shadow position
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'অ্যাফিলিয়েট আইডি : ',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12, // Adjust the font size
                                fontWeight: FontWeight.w400, // Bold text
                                color: Colors.black, // Text color
                              ),
                            ),
                            Text(
                              '${_userData?.referralCode ?? ''}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ]


                  ]

                ],
              ),
            ),
          ),



          ListTile(
            dense: true,
            leading: Icon(Icons.home, color: Theme.of(context).primaryColor),
            title: Text('হোম'),
            onTap: () {
              Navigator.pop(context); // Close the drawer
              Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const DashBoardScreen()), (route) => false);
            },
          ),




          if(partnerRole != null)
            ..._partnerMenu(context, partnerRole),

          if(_isLoggedIn)...[
            SizedBox(height: 1, child: Divider(thickness: 1, color: Theme.of(context).hintColor)),
            ListTile(
              dense: true,
              leading: Icon(Icons.card_giftcard, color: Theme.of(context).primaryColor),
              title: Text('আমার পয়েন্ট'), // "My Points" in Bangla
              onTap: () {
                Navigator.pop(context); // Close the drawer
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => TransactionPointsScreen()), (route) => false);
              },
            ),

            SizedBox(height: 1, child: Divider(thickness: 1, color: Theme.of(context).hintColor)),

            ListTile(
              dense: true,
              leading: Icon(Icons.code, color: Theme.of(context).primaryColor),
              title: Text('রেফারেল কোড'), // "Referral Code" in Bangla
              onTap: () {
                // showCustomSnackBar('Coming Soon...', context, isError: false);

                Navigator.pop(context); // Close the drawer
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => ReferralCodeScreen()), (route) => false);
              },
            ),
            SizedBox(height: 1, child: Divider(thickness: 1, color: Theme.of(context).hintColor)),

            ListTile(
              dense: true,
              leading: Icon(Icons.person_add, color: Theme.of(context).primaryColor),
              title: Text('রেফারাল চেইন'), // "Referral Code" in Bangla
              onTap: () {
                if(!_isLoggedIn) {
                  showCustomSnackBar('Coming Soon...', context, isError: false);
                } else {
                  Navigator.pop(context); // Close the drawer
                  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const ReferralChainScreen()), (route) => false);
                }
              },
            ),
            SizedBox(height: 1, child: Divider(thickness: 1, color: Theme.of(context).hintColor)),


            ListTile(
              dense: true,
              leading: Icon(Icons.money, color: Theme.of(context).primaryColor),
              title: Text('উইথড্র রিকোয়েস্ট'), // "Withdrawal Method" in Bangla
              onTap: () {
               // Navigator.pop(context); // Close the drawer
                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => WithdrawRequestScreen()), (route) => false);
              },
            ),
          ],


          SizedBox(height: 1, child: Divider(thickness: 1, color: Theme.of(context).hintColor)),
          ListTile(
            dense: true,
            leading: Icon(Icons.privacy_tip, color: Theme.of(context).primaryColor),
            title: Text('গোপনীয়তা নীতি'),
            onTap: () {
              showCustomSnackBar('Coming Soon...', context, isError: false);
            },
          ),

          SizedBox(height: 1, child: Divider(thickness: 1, color: Theme.of(context).hintColor)),
          ListTile(
            dense: true,
            leading: Icon(Icons.policy, color: Theme.of(context).primaryColor),
            title: Text('শর্ত ও নীতিমালা'),
            onTap: () {
              showCustomSnackBar('Coming Soon...', context, isError: false);
            },
          ),

          SizedBox(height: 1, child: Divider(thickness: 1, color: Theme.of(context).hintColor)),
          ListTile(
            dense: true,
            leading: Icon(Icons.contact_mail, color: Theme.of(context).primaryColor),
            title: Text('যোগাযোগ'),
            onTap: () {
              showCustomSnackBar('Coming Soon...', context, isError: false);
            },
          ),


          SizedBox(height: 1, child: Divider(thickness: 1, color: Theme.of(context).hintColor)),
          ListTile(
            dense: true,
            leading: Icon(
              _isLoggedIn ?  Icons.login : Icons.logout,
              color: Theme.of(context).primaryColor),

            title: Text(
              _isLoggedIn ? 'লগ আউট' :
              getTranslated('login_registrationn', context)!,
            ),
            onTap: () {
              Navigator.of(context).pop(); // close drawer
              if(_isLoggedIn){
                Provider.of<AuthController>(context, listen: false).logOut();
                Provider.of<DealerController>(context, listen: false).clear();
              }
              // Use a small delay so the drawer fully closes before pushing
              Future.delayed(const Duration(milliseconds: 150), () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => AuthScreen()));
              });
            },
          ),
          SizedBox(
              height: 1,
              child: Divider(thickness: 1, color: Theme.of(context).hintColor)
          ),





        ],
      ),
    );
  }

  /// The partner panel's menus for this role; the panel screen itself checks approval and shows the dealership status.
  List<Widget> _partnerMenu(BuildContext context, String role) {
    final primary = Theme.of(context).primaryColor;
    final canSell = role == DealerRoles.merchantDealer || role == DealerRoles.dealer;

    Widget item(IconData icon, String title, Widget Function() screen) => ListTile(
          dense: true,
          leading: Icon(icon, color: primary),
          title: Text(title),
          onTap: () {
            Navigator.pop(context); // close the drawer
            Navigator.push(context, MaterialPageRoute(builder: (_) => screen()));
          },
        );

    return [
      SizedBox(height: 1, child: Divider(thickness: 1, color: Theme.of(context).hintColor)),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
        child: Text(DealerText.panelTitle(role), style: TextStyle(color: primary, fontWeight: FontWeight.bold, fontSize: 13)),
      ),
      item(Icons.dashboard_outlined, 'প্যানেল ড্যাশবোর্ড', () => const DealerPanelScreen()),
      item(Icons.shopping_bag_outlined, 'আমার অর্ডার', () => const DealerOrdersScreen(kind: 'orders')),
      item(Icons.add_shopping_cart, 'নতুন অর্ডার', () => const DealerNewOrderScreen(forBuyer: false)),
      if (canSell) item(Icons.local_shipping_outlined, 'বিক্রয় অর্ডার', () => const DealerOrdersScreen(kind: 'sales')),
      item(Icons.inventory_2_outlined, 'আমার স্টক', () => const DealerStockScreen()),
      item(Icons.groups_outlined, 'আমার টিম', () => const DealerTeamScreen()),
      if (role == DealerRoles.merchantDealer) item(Icons.account_tree_outlined, 'নেটওয়ার্ক অর্ডার', () => const DealerOrdersScreen(kind: 'network')),
      if (role == DealerRoles.dealer) item(Icons.storefront_outlined, 'আমার শপ', () => const DealerShopsScreen()),
    ];
  }
}
