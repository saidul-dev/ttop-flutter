import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/banner/controllers/banner_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/banner/widgets/banner_shimmer.dart';
import 'package:flutter_sixvalley_ecommerce/theme/controllers/theme_controller.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_image_widget.dart';
import 'package:provider/provider.dart';

class BannersWidget extends StatelessWidget {
  const BannersWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
        Consumer<BannerController>(
          builder: (context, bannerProvider, child) {

            double width = MediaQuery.of(context).size.width;
            return Stack(children: [
                bannerProvider.mainBannerList != null ? bannerProvider.mainBannerList!.isNotEmpty ?
                SizedBox(height: width * 0.46, width: width,
                  child: Column(children: [
                      SizedBox(height: width * 0.46, width: width,
                        child: CarouselSlider.builder(
                          options: CarouselOptions(
                            aspectRatio: 3 / 1,
                            viewportFraction: 0.92,
                            autoPlayInterval: const Duration(seconds: 3),
                            autoPlay: true,
                            pauseAutoPlayOnTouch: true,
                            pauseAutoPlayOnManualNavigate: true,
                            pauseAutoPlayInFiniteScroll: true,
                            enlargeFactor: .18,
                            enlargeCenterPage: true,
                            disableCenter: true,
                            onPageChanged: (index, reason) {
                              Provider.of<BannerController>(context, listen: false).setCurrentIndex(index);}),
                          itemCount: bannerProvider.mainBannerList!.isEmpty ? 1 : bannerProvider.mainBannerList?.length,
                          itemBuilder: (context, index, _) {

                            return InkWell(
                              onTap: () { },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(Dimensions.paddingSizeSmall),
                                child: Container(
                                  width: double.infinity,
                                  height: double.infinity,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                                    color: Provider.of<ThemeController>(context, listen: false).darkTheme?
                                    Theme.of(context).primaryColor.withOpacity(.1) :
                                    Theme.of(context).primaryColor.withOpacity(.05)),
                                  child: CustomImageWidget(
                                    image: '${bannerProvider.mainBannerList?[index].image}',
                                    width: double.infinity,
                                    height: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            );

                          },
                        ),
                      ),
                    ],
                  ),
                ) : const SizedBox() : const BannerShimmer(),

                  if (bannerProvider.mainBannerList != null && bannerProvider.mainBannerList!.isNotEmpty)
                    Positioned(
                      bottom: 8,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: bannerProvider.mainBannerList!.asMap().entries.map((entry) {
                          final index = entry.key;
                          final isSelected = index == bannerProvider.currentIndex;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            height: 6,
                            width: isSelected ? 18 : 6,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Theme.of(context).primaryColor
                                  : Theme.of(context).primaryColor.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
              ],
            );
          },
        ),
        const SizedBox(height: 5),
      ],
    );
  }


}

