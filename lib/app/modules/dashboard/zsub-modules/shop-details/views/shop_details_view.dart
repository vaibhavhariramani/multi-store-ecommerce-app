import 'dart:math';

import 'package:bot_toast/bot_toast.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_slideshow/flutter_image_slideshow.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';
import 'package:intl/intl.dart';
import 'package:rating_dialog/rating_dialog.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../../models/ProductDealType.dart';
import '../../../../../../models/list_type.dart';
import '../../../../../../services/data_service.dart';
import '../../../../../../widgets/components/gridview/grid_list.dart';
import '../../../../../../widgets/custom_appbar.dart';
import '../../../../../routes/app_pages.dart';
import '../../../../utils/shimmer_files/shimmer_helper.dart';
import '../../../../utils/wrapper_files/padding_wrapper.dart';
import '../../../../utils/wrapper_files/scroll_wrapper.dart';
import '../controllers/shop_details_controller.dart';

class ShopDetailsView extends GetView<ShopDetailsController> {
  const ShopDetailsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final DateTime date = DateTime.now();
    var newDate = DateTime(date.year, date.month, date.day + 3);
    final DateFormat formatter = DateFormat('dd-MM-yyyy');
    return Obx(
      () => ScrollWrapper(
        appBar: CustomAppBar(
          titleColor: Colors.green,
          currentPage: Routes.SHOP_DETAILS,
          showShareButton: true,
          showFavoriteButton: true,
          isFavoriteItemValue: controller.isFavoriteShop.value,
          onFavoriteButtonPressed: (bool _isFavShop) async {
            DataService.to.toggleFavorite(
              isFavValue: _isFavShop,
              favShopItem: controller.selectedShop.value!,
            );
          },
          title: controller.selectedShop.value?.name ?? '',
        ),
        slivers: [
          _buildImageSlider(context),
          _buildShopInfo(context),
          // _buildGiveRating(context),
          _buildIconsButtonRow(context),
          ...controller.deal_type.value == ProductDealType.GREENDEALS ||
                  controller.deal_type.value == null
              ? _buildShopProducts(context, ProductDealType.GREENDEALS)
              : [],
          ...controller.deal_type.value == ProductDealType.HOTDEALS ||
                  controller.deal_type.value == null
              ? _buildShopProducts(context, ProductDealType.HOTDEALS)
              : [],
        ],
      ),
    );
  }

  Widget _buildImageSlider(BuildContext context) {
    List<Widget> templist = [];
    return PaddingWrapper(
      isSliverItem: true,
      child: SliverToBoxAdapter(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Get.width * 0.03),
          child: controller.selectedShop.value!.img_token == null
              ? const Center(
                  child: Text('No image'),
                )
              : ImageSlideshow(
                  width: double.infinity,
                  height: Get.height * 0.25,
                  initialPage: 1,
                  indicatorColor: Theme.of(context).indicatorColor,
                  children: controller.selectedShop.value!.img_token!
                      .map((String _image) {
                    return Hero(
                      tag: 'shopImage${controller.selectedShop.value!.id}',
                      child: _image.contains('http') || _image.contains('https')
                          ? CachedNetworkImage(
                              fit: BoxFit.fill,
                              imageUrl: _image,
                              progressIndicatorBuilder: (_, __, ___) =>
                                  ShimmerHelper.buildBasicShimmer(
                                showIcon: true,
                              ),
                              errorWidget: (_, __, ___) => Center(
                                child: Icon(
                                  Icons.error,
                                  color: Theme.of(context).iconTheme.color,
                                ),
                              ),
                            )
                          : Image.asset(
                              _image,
                              fit: BoxFit.fill,
                            ),
                    );
                  }).toList(),
                  autoPlayInterval: 3000,
                  isLoop: true,
                ),
        ),
      ),
    );
  }

  Widget _buildShopInfo(BuildContext context) {
    return PaddingWrapper(
      isSliverItem: true,
      topPadding: Get.height * 0.02,
      child: SliverToBoxAdapter(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.maxFinite,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Flexible(
                    flex: 1,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          IconlyLight.location,
                          color: Theme.of(context).iconTheme.color,
                        ),
                        SizedBox(
                          width: Get.width * 0.01,
                        ),
                        Flexible(
                          child: Text(
                            controller.selectedShop.value!.phy_address ?? '',
                            textScaleFactor: 1.0,
                            style:
                                Theme.of(context).textTheme.bodyText1?.copyWith(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w400,
                                      fontStyle: FontStyle.normal,
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        Get.width * 0.01,
                      ),
                      border: Border.all(
                        color: Theme.of(context).shadowColor,
                        width: 0.3,
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: Get.width * 0.01,
                        horizontal: Get.width * 0.02,
                      ),
                      child: InkWell(
                        onTap: () => showDialog(
                            context: context,
                            builder: (_) => RatingDialog(
                                  starSize: 30,
                                  initialRating: 1.0,
                                  // your app's name?
                                  title: Text(
                                    "Rate " +
                                        (controller.selectedShop.value!.name ??
                                            ""),
                                    textAlign: TextAlign.center,
                                    textScaleFactor: 1.0,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  // encourage your user to leave a high rating?
                                  // message: const Text(
                                  //   'Tap a star to set your rating. Add more description here if you want.',
                                  //   textAlign: TextAlign.center,
                                  //   style: TextStyle(fontSize: 15),
                                  // ),
                                  // your app's logo?
                                  image: Image.asset('assets/icons/logo.png'),
                                  submitButtonText: 'Submit',
                                  // commentHint: 'Comment',
                                  onCancelled: () => print('cancelled'),
                                  onSubmitted: (response) {
                                    BotToast.showText(
                                        text: "Thankyou for your Response");
                                    print(
                                        'rating: ${response.rating}, comment: ${response.comment}');

                                    // TODO: add your own logic
                                    if (response.rating < 3.0) {
                                      // send their comments to your email or anywhere you wish
                                      // ask the user to contact you instead of leaving a bad review
                                    } else {
                                      // _rateAndReviewApp();
                                    }
                                  },
                                )),
                        child: Row(
                          children: [
                            Text(
                              controller.selectedShop.value!.rating.toString(),
                              textScaleFactor: 1.0,
                              style:
                                  Theme.of(context).textTheme.caption?.copyWith(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w400,
                                        fontStyle: FontStyle.normal,
                                      ),
                            ),
                            const Icon(
                              Icons.star,
                              color: Colors.green,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(
              height: Get.height * 0.01,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(
                  IconlyLight.time_circle,
                  color: Theme.of(context).iconTheme.color,
                ),
                SizedBox(
                  width: Get.width * 0.01,
                ),
                RichText(
                  textScaleFactor: 1.0,
                  textAlign: TextAlign.left,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Timings - '.tr,
                        style: Theme.of(context).textTheme.bodyText1?.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              fontStyle: FontStyle.normal,
                            ),
                      ),
                      TextSpan(
                        // text: timeFormatter(
                        //   controller.selectedShop.value!.opening_time!.toString(),
                        // ),
                        // text: controller.selectedShop.value!.opening_time!
                        //     .toString(),
                        // text: timeFormatter(DateTime.tryParse(
                        //       (controller.selectedShop.value?.opening_time ??
                        //               '')
                        //           .toString(),
                        //     ) ??
                        //     DateTime.now()),
                        text:
                            controller.selectedShop.value!.opening_time != null
                                ? controller.selectedShop.value!.opening_time
                                    .toString()
                                    .substring(0, 5)
                                : "",
                        style: Theme.of(context).textTheme.bodyText1?.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              fontStyle: FontStyle.normal,
                            ),
                      ),
                      TextSpan(
                        text: ' to '.tr,
                        style: Theme.of(context).textTheme.bodyText1?.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              fontStyle: FontStyle.normal,
                            ),
                      ),
                      TextSpan(
                        // text: timeFormatter(
                        //   controller.selectedShop.value!.closing_time!,
                        // ),
                        text:
                            controller.selectedShop.value!.closing_time != null
                                ? controller.selectedShop.value!.closing_time
                                    .toString()
                                    .substring(0, 5)
                                : "",
                        style: Theme.of(context).textTheme.bodyText1?.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              fontStyle: FontStyle.normal,
                            ),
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

  // Widget _buildGiveRating(BuildContext context) {
  //   return PaddingWrapper(
  //     isSliverItem: true,
  //     topPadding: Get.height * 0.01,
  //     // bottomPadding: Get.height * 0.01,
  //     child: SliverToBoxAdapter(
  //       child: Row(
  //         mainAxisSize: MainAxisSize.min,
  //         crossAxisAlignment: CrossAxisAlignment.center,
  //         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //         children: [
  //           RatingBar.builder(
  //             initialRating: 3,
  //             minRating: 1,
  //             direction: Axis.horizontal,
  //             allowHalfRating: true,
  //             itemCount: 5,
  //             itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
  //             itemBuilder: (context, _) => const Icon(
  //               Icons.star,
  //               color: Colors.amber,
  //             ),
  //             onRatingUpdate: (rating) {
  //               print(rating);
  //             },
  //           )
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildIconsButtonRow(BuildContext context) {
    Widget _buildButton(
        {required IconData icon,
        required String title,
        required VoidCallback onTap}) {
      return InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: Theme.of(context).iconTheme.color,
              size: 24,
            ),
            Divider(
              height: Get.height * 0.005,
            ),
            Text(
              title.tr,
              textScaleFactor: 1.0,
              textAlign: TextAlign.left,
              style: Theme.of(context).textTheme.button?.copyWith(
                    color: Theme.of(context).textTheme.bodyText1?.color,
                  ),
            ),
          ],
        ),
      );
    }

    return PaddingWrapper(
      isSliverItem: true,
      topPadding: Get.height * 0.02,
      bottomPadding: Get.height * 0.03,
      child: SliverToBoxAdapter(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildButton(
                icon: IconlyLight.call,
                title: 'Call Us'.tr,
                onTap: () {
                  launch("tel:${controller.selectedShop.value!.phn_number}");
                }),
            _buildButton(
                icon: IconlyLight.location,
                title: 'Location'.tr,
                onTap: () {
                  launch(
                      "http://maps.google.com/maps?z=20&t=m&q=loc:${controller.selectedShop.value!.lat}+${controller.selectedShop.value!.lon}");
                }),
            _buildButton(
                icon: IconlyLight.info_circle,
                title: 'About Us'.tr,
                onTap: () {
                  Get.toNamed(Routes.WEBVIEW, arguments: {
                    "title": "About US",
                    "url": controller.selectedShop.value?.url
                  });
                }),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildShopProducts(
      BuildContext context, ProductDealType dealtype) {
    return [
      SliverToBoxAdapter(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).disabledColor.withOpacity(0.1),
          ),
          child: Center(
            child: SizedBox(
              width: Get.width * 0.85,
              child: PaddingWrapper(
                isSliverItem: false,
                topPadding: Get.height * 0.015,
                bottomPadding: Get.height * 0.015,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      dealtype == ProductDealType.GREENDEALS
                          ? "Green Deals".tr
                          : dealtype == ProductDealType.HOTDEALS
                              ? "Hot Deals".tr
                              : "Other Deals".tr,
                      textScaleFactor: 1.0,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headline6?.copyWith(
                            color: const Color(0xff4c795f),
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            fontStyle: FontStyle.normal,
                            wordSpacing: Get.width * 0.005,
                          ),
                    ),
                    // Text(
                    //   'before '.tr,
                    //   textScaleFactor: 1.0,
                    //   textAlign: TextAlign.center,
                    //   style:
                    //       Theme.of(context).textTheme.headline6?.copyWith(
                    //             color: const Color(0xff4c795f),
                    //             fontSize: 20,
                    //             fontWeight: FontWeight.w600,
                    //             fontStyle: FontStyle.normal,
                    //             wordSpacing: Get.width * 0.005,
                    //           ),
                    // ),
                    // Text(
                    //   formatter.format(newDate),
                    //   textScaleFactor: 1.0,
                    //   textAlign: TextAlign.center,
                    //   style:
                    //       Theme.of(context).textTheme.headline6?.copyWith(
                    //             color: const Color(0xff4c795f),
                    //             fontSize: 20,
                    //             fontWeight: FontWeight.w600,
                    //             fontStyle: FontStyle.normal,
                    //             wordSpacing: Get.width * 0.005,
                    //           ),
                    // ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      SliverVisibility(
        visible: controller.isProductsLoading.value &&
            controller.shopProducts.isEmpty,
        sliver: PaddingWrapper(
          isSliverItem: true,
          topPadding: Get.height * 0.02,
          child: ShimmerHelper.buildGridShimmer(
            sliverItem: true,
            showIcon: true,
          ),
        ),
      ),
      SliverVisibility(
        visible: !controller.isProductsLoading.value &&
            controller.shopProducts
                .where((p0) => p0.deal_type == dealtype)
                .isEmpty,
        sliver: PaddingWrapper(
          isSliverItem: true,
          topPadding: Get.height * 0.02,
          child: SliverToBoxAdapter(
            child: Center(
                child:
                    Text("No Products in ${dealtype.name.toLowerCase()}".tr)),
          ),
        ),
      ),
      SliverVisibility(
        visible: !controller.isProductsLoading.value &&
            controller.shopProducts.isNotEmpty,
        sliver: PaddingWrapper(
          isSliverItem: true,
          topPadding: Get.height * 0.02,
          bottomPadding: Get.height * 0.02,
          child: GridList(
            listType: ListType.ProductList,
            productItems: controller.shopProducts
                .where((p0) => p0.deal_type == dealtype)
                .toList(),
            // onPressed: (_product) {
            //   Get.toNamed(
            //     Routes.PRODUCT_DETAILS,
            //     arguments: {
            //       'title': '${_product.name}',
            //       'product': _product,
            //     },
            //   );
            // },
          ),
        ),
      ),
    ];
  }
}
