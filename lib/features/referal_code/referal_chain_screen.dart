import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custome_drawer.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/dashboard/screens/dashboard_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/referal_code/data/referal_chain_model.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:provider/provider.dart';


class ReferralChainScreen extends StatelessWidget {
  const ReferralChainScreen({Key? key,}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (val) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (BuildContext context) => const DashBoardScreen()));
        return;
      },
      child: Scaffold(
        appBar: const CustomAppBar(title: '', isBackButtonExist: true),
        drawer: CustomDrawer(),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Consumer<AuthController>(
              builder: (context, authProvider,_) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Center(
                    child: Text("Referral Chain", style: textMedium.copyWith(fontSize: Dimensions.fontSizeLarge),),
                  ),
                  const SizedBox(height: 16),

                  // Self Section
                  _buildProfileSection("আপনার তথ্য", authProvider.referalChainModel?.self),
                  const SizedBox(height: 16),
                  // Parent Section
                  authProvider.referalChainModel?.parent != null ?
                  _buildProfileSection("স্পন্সর তথ্য", authProvider.referalChainModel?.parent) :  const SizedBox(),

                  authProvider.referalChainModel?.parent != null ?
                  const SizedBox(height: 16) : const SizedBox(),
                  // Children Section
                  const Text(
                    "আপনার রেফারাল তালিকা",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (authProvider.referalChainModel?.childs != null &&
                      authProvider.referalChainModel!.childs!.isNotEmpty)
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: authProvider.referalChainModel!.childs!.length,
                      itemBuilder: (context, index) {
                        return _buildChildItem(authProvider.referalChainModel!.childs![index]);
                      },
                    )
                  else
                    const Text("কোনো রেফারাল নেই।"),
                ],
              );
            }
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSection(String title, Self? userData) {

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: NetworkImage(userData?.avatar ?? "https://via.placeholder.com/150"),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userData?.name ?? "নাম নেই",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        userData?.phone ?? "ফোন নম্বর নেই",
                        style: const TextStyle(color: Colors.grey),
                      ),
                      Text(
                        "রেফারেল কোড: ${userData?.referralCode ?? 'কোড নেই'}",
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChildItem(Self? childData) {

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 2,
      child: ListTile(
        leading: CircleAvatar(
          radius: 25,
          backgroundImage: NetworkImage(childData?.avatar ?? "https://via.placeholder.com/150"),
        ),
        title: Text(
          childData?.name ?? "নাম নেই",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          "ফোন: ${childData?.name ?? 'ফোন নম্বর নেই'}\nরেফারেল কোড: ${childData?.referralCode ?? 'কোড নেই'}",
        ),
      ),
    );
  }
}

// Mock Data for Testing
const _mockReferralData = {
  "self": {
    "id": 44,
    "avatar": "https://via.placeholder.com/150",
    "name": "Md. Saidul Islam",
    "phone": "01770496250",
    "email": "saidyul@email.com",
    "referral_code": "66832674",
  },
  "parent": null, // Example with null parent
  "childs": [
    {
      "id": 43,
      "avatar": "https://via.placeholder.com/150",
      "name": "সাগর",
      "phone": "01714840377",
      "referral_code": "32799430",
    },
    {
      "id": 42,
      "avatar": "https://via.placeholder.com/150",
      "name": "Ziaùl Hoque",
      "phone": "01611402050",
      "referral_code": "32388145",
    },
    {
      "id": 41,
      "avatar": null, // Example with missing avatar
      "name": null, // Example with missing name
      "phone": null,
      "referral_code": null,
    }
  ]
};
