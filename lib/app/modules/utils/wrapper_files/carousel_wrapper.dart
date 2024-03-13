import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:vds_ecom/app/routes/app_pages.dart';
import 'package:vds_ecom/models/AdvertisementBanner.dart';

import 'padding_wrapper.dart';

class CarouselWrapper extends StatelessWidget {
  final bool isSliverItem, showLoadingIcon;
  final List<AdvertisementBanner> items;

  const CarouselWrapper({
    Key? key,
    this.isSliverItem = true,
    this.showLoadingIcon = false,
    required this.items,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isSliverItem) {
      return PaddingWrapper(
        isSliverItem: isSliverItem,
        topPadding: Get.height * 0.01,
        horizontalPadding: Get.width * 0.03,
        child: SliverToBoxAdapter(
          child: items.isEmpty
              ? _buildShimmerLoader()
              : _buildCarousel(
                  banners: items,
                ),
        ),
      );
    } else {
      return PaddingWrapper(
        isSliverItem: isSliverItem,
        topPadding: Get.height * 0.01,
        horizontalPadding: Get.width * 0.03,
        child: items.isEmpty
            ? _buildShimmerLoader()
            : _buildCarousel(
                banners: items,
              ),
      );
    }
  }

  Widget _buildShimmerLoader() {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Material(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(15),
          ),
        ),
        color: showLoadingIcon
            ? Theme.of(Get.context!).secondaryHeaderColor
            : Theme.of(Get.context!).scaffoldBackgroundColor,
        elevation: 3,
        clipBehavior: Clip.antiAliasWithSaveLayer,
        child: Shimmer.fromColors(
          baseColor: showLoadingIcon
              ? Colors.transparent
              : Theme.of(Get.context!).secondaryHeaderColor,
          highlightColor: Theme.of(Get.context!).splashColor,
          child: Container(
            height: 120,
            width: double.maxFinite,
            decoration: BoxDecoration(
              color: showLoadingIcon ? Colors.transparent : Colors.white,
              borderRadius: BorderRadius.circular(15.0),
            ),
            child: Center(
              child: SizedBox.square(
                dimension: 150,
                child: Image.asset(
                  'assets/icons/loading_icon.png',
                  color: Theme.of(Get.context!).disabledColor,
                  scale: 1,
                  fit: BoxFit.scaleDown,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCarousel({required List<AdvertisementBanner> banners}) {
    final RxInt selected_slider = 0.obs;

    return CarouselSlider(
      options: CarouselOptions(
        height: Get.height * 0.35,
        aspectRatio: 2,
        viewportFraction: 1,
        initialPage: 0,
        enableInfiniteScroll: true,
        reverse: false,
        autoPlay: true,
        autoPlayInterval: 5.seconds,
        autoPlayAnimationDuration: 1000.milliseconds,
        autoPlayCurve: Curves.easeInOut,
        enlargeCenterPage: true,
        scrollDirection: Axis.horizontal,
        onPageChanged: (index, reason) => selected_slider(index),
      ),
      items: banners.map((AdvertisementBanner i) {
        return Builder(builder: (BuildContext context) {
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              InkWell(
                onTap: () {
                  Get.toNamed(Routes.WEBVIEW,
                      arguments: {"title": i.discription, "url": i.link_url});
                },
                child: Container(
                  height: Get.height * 0.002,
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 5.0,
                  ),
                  decoration: BoxDecoration(
                      border: Border.all(color: Colors.black, width: 1.5),
                      borderRadius: BorderRadius.circular(9)),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.all(
                      Radius.circular(8),
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: FadeInImage(
                      height: Get.height * 0.02,
                      placeholder: NetworkImage(i.img_token!),
                      image: NetworkImage(i.img_token!),
                      fit: BoxFit.fill,
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Obx(
                  () => Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: AnimatedSmoothIndicator(
                      count: banners.length,
                      effect: WormEffect(
                        dotHeight: 10,
                        dotWidth: 10,
                        activeDotColor:
                            Theme.of(context).scaffoldBackgroundColor,
                        dotColor: Theme.of(context).indicatorColor,
                      ),
                      activeIndex: selected_slider.value,
                    ),
                  ),
                ),
              )
            ],
          );
        });
      }).toList(),
    );
  }
}
