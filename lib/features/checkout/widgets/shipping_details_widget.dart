import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/controllers/checkout_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/widgets/address_bottom_sheet_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/checkout/widgets/create_account_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_address/controllers/local_address_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_address/screens/local_address_list_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_address/widgets/local_address_bottom_sheet_widget.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:provider/provider.dart';


class ShippingDetailsWidget extends StatefulWidget {
  final bool hasPhysical;
  final bool billingAddress;
  final GlobalKey<FormState> passwordFormKey;
  final Function(String phone, String address) onSubmit;
  final String? phoneNumber;
  final String? address;
  const ShippingDetailsWidget({super.key, required this.hasPhysical, required this.billingAddress, required this.passwordFormKey, required this.onSubmit, this.phoneNumber, this.address});

  @override
  State<ShippingDetailsWidget> createState() => _ShippingDetailsWidgetState();
}

class _ShippingDetailsWidgetState extends State<ShippingDetailsWidget> {

  @override
  Widget build(BuildContext context) {

    return Consumer<CheckoutController>(
        builder: (context, shippingProvider,_) {
          if(shippingProvider.sameAsBilling && !widget.hasPhysical){
            shippingProvider.setSameAsBilling();
          }

          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).dividerColor.withOpacity(0.12),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 20,
                          color: Theme.of(context).primaryColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'শিপিং ও ডেলিভারি তথ্য',
                          style: textBold.copyWith(
                            fontSize: 15,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: () {
                        final localAddrController = Provider.of<LocalAddressController>(context, listen: false);
                        if (localAddrController.isEmpty) {
                          // No saved addresses -> open LocalAddressListScreen
                          // Use the address added there, so the checkout doesn't ask to pick it again.
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LocalAddressListScreen(),
                            ),
                          ).then((_) {
                            final selected = localAddrController.selectedAddress;
                            if (mounted && selected != null) {
                              widget.onSubmit(selected.phone, selected.address);
                            }
                          });
                        } else {
                          // Saved addresses exist -> open bottom sheet with address list
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) {
                              return LocalAddressBottomSheetWidget(
                                onSelect: widget.onSubmit,
                              );
                            },
                          );
                        }
                      },
                      borderRadius: BorderRadius.circular(6),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Row(
                          children: [
                            Image.asset(
                              Images.edit,
                              width: 16,
                              height: 16,
                              color: Theme.of(context).primaryColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'এডিট',
                              style: textRegular.copyWith(
                                fontSize: 13,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 18, thickness: 0.8),
                AddressInfoItem(
                  icon: Images.callIcon,
                  title: widget.phoneNumber ?? 'ফোন নম্বর নির্বাচন করুন',
                ),
                AddressInfoItem(
                  icon: Images.address,
                  title: widget.address ?? 'ঠিকানা নির্বাচন করুন',
                ),
              ],
            ),
          );

          // return Consumer<AddressController>(
          //   builder: (context, locationProvider, _) {
          //     return Container(padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeSmall,
          //         Dimensions.paddingSizeSmall, Dimensions.paddingSizeSmall,0),
          //       child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          //
          //         widget.hasPhysical?
          //         Card(child: Container(padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          //           decoration: BoxDecoration(borderRadius: BorderRadius.circular(Dimensions.paddingSizeDefault),
          //             color: Theme.of(context).cardColor,),
          //           child: Column(crossAxisAlignment:CrossAxisAlignment.start, children: [
          //             Row(mainAxisAlignment:MainAxisAlignment.start, crossAxisAlignment:CrossAxisAlignment.start, children: [
          //               Expanded(child: Row(children: [
          //                 SizedBox(width: 18, child: Image.asset(Images.deliveryTo)),
          //                 Padding(padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
          //                   child: Text('${getTranslated('delivery_to', context)}',
          //                       style: textMedium.copyWith(fontSize: Dimensions.fontSizeLarge)))])),
          //
          //
          //               InkWell(onTap: () => Navigator.of(context).push(
          //                   MaterialPageRoute(builder: (BuildContext context) => const SavedAddressListScreen())),
          //                 child: SizedBox(width: 20, child: Image.asset(Images.edit,
          //                   scale: 3, color: Theme.of(context).primaryColor,)),),]),
          //             const SizedBox(height: Dimensions.paddingSizeDefault,),
          //
          //             Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          //               Text((shippingProvider.addressIndex == null || locationProvider.addressList!.isEmpty) ?
          //               '${getTranslated('address_type', context)}' :
          //               locationProvider.addressList![shippingProvider.addressIndex!].addressType!.capitalize(),
          //                 style: textRegular.copyWith(fontSize: Dimensions.fontSizeDefault), maxLines: 3, overflow: TextOverflow.fade),
          //               const Divider(thickness: .125),
          //
          //
          //               (shippingProvider.addressIndex == null || locationProvider.addressList!.isEmpty)?
          //               Text(getTranslated('add_your_address', context)??'',
          //                 style: titilliumRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
          //                 maxLines: 3, overflow: TextOverflow.fade):
          //               Column(children: [
          //                 AddressInfoItem(icon: Images.user,
          //                     title: locationProvider.addressList![shippingProvider.addressIndex!].contactPersonName??''),
          //                 AddressInfoItem(icon: Images.callIcon,
          //                     title: locationProvider.addressList![shippingProvider.addressIndex!].phone??''),
          //                 AddressInfoItem(icon: Images.address,
          //                     title: locationProvider.addressList![shippingProvider.addressIndex!].address??''),])]),
          //           ]))): const SizedBox(),
          //             SizedBox(height: widget.hasPhysical? Dimensions.paddingSizeSmall:0),
          //
          //             isGuestMode ? (widget.hasPhysical)?
          //             CreateAccountWidget(formKey: widget.passwordFormKey) : const SizedBox() : const SizedBox(),
          //
          //             isGuestMode ? const SizedBox(height: Dimensions.paddingSizeSmall) : const SizedBox(),
          //
          //             if(widget.hasPhysical && widget.billingAddress)
          //               Padding(padding:  EdgeInsets.only(bottom: widget.hasPhysical? Dimensions.paddingSizeSmall:0),
          //                 child: InkWell(highlightColor: Colors.transparent,focusColor: Colors.transparent, splashColor: Colors.transparent,
          //                   onTap: ()=> shippingProvider.setSameAsBilling(),
          //                   child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          //                     SizedBox(width : 20, height : 20,
          //                         child: Container(alignment: Alignment.center,
          //                             decoration: BoxDecoration(
          //                                 border: Border.all(color: Theme.of(context).primaryColor.withOpacity(.75), width: 1.5),
          //                                 borderRadius: BorderRadius.circular(6)),
          //                             child: Icon(CupertinoIcons.checkmark_alt,size: 15,
          //                                 color: shippingProvider.sameAsBilling? Theme.of(context).primaryColor.withOpacity(.75): Colors.transparent))),
          //
          //
          //                     Padding(padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
          //                         child: Text(getTranslated('same_as_delivery', context)!,
          //                             style: textRegular.copyWith(fontSize: Dimensions.fontSizeDefault)))]),
          //                 ),
          //               ),
          //
          //
          //             if(widget.billingAddress && !shippingProvider.sameAsBilling)
          //             Card(child: Container(padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          //               decoration: BoxDecoration(borderRadius: BorderRadius.circular(Dimensions.paddingSizeDefault),
          //                   color: Theme.of(context).cardColor),
          //                 child: Column(crossAxisAlignment:CrossAxisAlignment.start, children: [
          //                   Row(mainAxisAlignment:MainAxisAlignment.start, crossAxisAlignment:CrossAxisAlignment.start, children: [
          //                     Expanded(child: Row(children: [
          //                       SizedBox(width: 18, child: Image.asset(Images.billingTo)),
          //                       Padding(padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
          //                           child: Text('${getTranslated('billing_to', context)}',
          //                               style: textMedium.copyWith(fontSize: Dimensions.fontSizeLarge)))])),
          //
          //
          //                     InkWell(onTap: () => Navigator.of(context).push(MaterialPageRoute(
          //                         builder: (BuildContext context) => const SavedBillingAddressListScreen())),
          //                       child: SizedBox(width: 20,child: Image.asset(Images.edit, scale: 3, color: Theme.of(context).primaryColor,)),),]),
          //
          //
          //                     const SizedBox(height: Dimensions.paddingSizeDefault,),
          //                   Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          //                     Text((shippingProvider.billingAddressIndex != null && (locationProvider.addressList?.isNotEmpty ?? false))
          //                         ? locationProvider.addressList![shippingProvider.billingAddressIndex!].addressType!.capitalize()
          //                         : '${getTranslated('address_type', context)}',
          //
          //                       style: textRegular.copyWith(fontSize: Dimensions.fontSizeDefault),
          //                       maxLines: 1, overflow: TextOverflow.fade,
          //                     ),
          //                     const Divider(thickness: .125),
          //
          //                     (shippingProvider.billingAddressIndex != null && (locationProvider.addressList?.isNotEmpty ?? false))
          //                         ? ,
          //                   ]),
          //                 ]),
          //               )),
          //
          //         if(widget.billingAddress && shippingProvider.sameAsBilling)
          //           Card(child: Container(padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          //             decoration: BoxDecoration(borderRadius: BorderRadius.circular(Dimensions.paddingSizeDefault),
          //                 color: Theme.of(context).cardColor),
          //             child: Column(crossAxisAlignment:CrossAxisAlignment.start, children: [
          //               Row(mainAxisAlignment:MainAxisAlignment.start, crossAxisAlignment:CrossAxisAlignment.start, children: [
          //                 Expanded(child: Row(children: [
          //                   SizedBox(width: 18, child: Image.asset(Images.billingTo)),
          //                   Padding(padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
          //                       child: Row(children: [
          //                           Text('${getTranslated('billing_to', context)}',
          //                               style: textMedium.copyWith(fontSize: Dimensions.fontSizeLarge)),
          //
          //                         const SizedBox(width: Dimensions.paddingSizeSmall),
          //                         Text('(${getTranslated("same_as_delivery", context)})',
          //                             style: textMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).hintColor.withOpacity(.75))),
          //                         ],
          //                       ))])),
          //
          //
          //               ]),
          //             ],
          //             ),
          //           )),
          //
          //           isGuestMode ? (!widget.hasPhysical)?
          //           CreateAccountWidget(formKey: widget.passwordFormKey) : const SizedBox() : const SizedBox(),
          //
          //         ]),
          //     );
          //   }
          // );

        }
    );
  }
}

class AddressInfoItem extends StatelessWidget {
  final String? icon;
  final String? title;
  const AddressInfoItem({super.key, this.icon, this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeExtraSmall),
      child: Row(children: [
        SizedBox(width: 18, child: Image.asset(icon!)),
        Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
            child: Text(title??'',style: textRegular.copyWith(),maxLines: 2, overflow: TextOverflow.fade )))]),
    );
  }
}
extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}