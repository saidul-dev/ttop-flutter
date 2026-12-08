import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/order/domain/models/order_list_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/order_details/screens/order_details_screen.dart';
import 'package:flutter_sixvalley_ecommerce/helper/date_converter.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';

class OrderWidget extends StatelessWidget {
  final OrderData? orderModel;
  const OrderWidget({super.key, this.orderModel});

  @override
  Widget build(BuildContext context) {
    return InkWell(onTap: () {Navigator.of(context).push(MaterialPageRoute(builder: (context) => OrderDetailsScreen(orderId: orderModel!.id)));},
      child: Stack(children: [
          Container(margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall,
              left: Dimensions.paddingSizeSmall, right: Dimensions.paddingSizeSmall),
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            decoration: BoxDecoration(color: Theme.of(context).highlightColor,
              borderRadius: BorderRadius.circular(5),
              boxShadow:  [BoxShadow(color: Colors.grey.withOpacity(.2), spreadRadius: 1, blurRadius: 7, offset: const Offset(0, 1))],),

            child: Padding(padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 5,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text('${getTranslated('order', context)!}# ${orderModel!.id.toString()}',
                          style: textBold.copyWith(fontSize: Dimensions.fontSizeDefault, fontWeight: FontWeight.bold)))]),
                    const SizedBox(height: Dimensions.paddingSizeSmall),

                    Text(DateConverter.localDateToIsoStringAMPMOrder(DateTime.parse(orderModel!.createdAt!)),
                        style: textMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor)),
                    const SizedBox(height: Dimensions.paddingSizeSmall),

                    // order_total is the products only; the customer also pays the delivery charge.
                    Text(PriceConverter.convertPrice(context, (orderModel!.orderTotal ?? 0) + (orderModel!.deliveryCharge ?? 0)),
                      style: textBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: ColorResources.getPrimary(context)),),])
                ),

                Container(alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall,vertical: Dimensions.paddingSizeExtraSmall),
                    decoration: BoxDecoration(
                      color: orderModel!.status == 'delivered'? ColorResources.getGreen(context).withOpacity(.10) :
                      orderModel!.status == 'pending'? Theme.of(context).primaryColor.withOpacity(.10) :
                      orderModel!.status == 'confirmed'? ColorResources.getGreen(context).withOpacity(.10)
                          :orderModel!.status == 'processing'? ColorResources.getPurple(context).withOpacity(.10):
                      orderModel!.status == 'canceled'? ColorResources.getRed(context).withOpacity(.10):
                      ColorResources.getYellow(context).withOpacity(.1), borderRadius: BorderRadius.circular(50)),

                    child: Text(getTranslated('${orderModel!.status}', context)??'',
                        style: textMedium.copyWith(fontSize: Dimensions.fontSizeSmall, fontWeight: FontWeight.w500,
                      color: orderModel!.status == 'delivered'?  ColorResources.getGreen(context) :
                      orderModel!.status == 'pending'? Theme.of(context).primaryColor :
                      orderModel!.status == 'confirmed'? ColorResources.getGreen(context)
                          :orderModel!.status == 'processing'? ColorResources.getPurple(context) :
                      (orderModel!.status == 'canceled' || orderModel!.status == "failed")? ColorResources.getRed(context) :
                      ColorResources.getYellow(context)))),

              ]),
            ),
          ),

        // Positioned(top: 2, left: Provider.of<LocalizationController>(context, listen: false).isLtr? 90 : MediaQuery.of(context).size.width-50, child: Container(
        //   height: 22,
        //   width: 22,
        //   padding: const EdgeInsets.all(3),
        //   decoration: BoxDecoration(color: Theme.of(context).primaryColor, shape: BoxShape.circle),
        //   child: FittedBox(child: Text(
        //     "${orderModel?.orderDetailsCount}",
        //     style: textRegular.copyWith(color: Colors.white),
        //     textAlign: TextAlign.center,
        //   )),
        // )),
        ],
      ),
    );
  }
}
