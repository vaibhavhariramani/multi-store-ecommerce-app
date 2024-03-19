import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../../../widgets/custom_appbar.dart';
import '../../../../../routes/app_pages.dart';
import '../../../../utils/shimmer_files/shimmer_helper.dart';
import '../../../../utils/wrapper_files/padding_wrapper.dart';
import '../../../../utils/wrapper_files/scroll_wrapper.dart';
import '../controllers/product_details_controller.dart';

class ProductDetailsView extends GetView<ProductDetailsController> {
  const ProductDetailsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // if (Platform.isAndroid) WebView.platform = AndroidWebView();
    print(controller.selectedProduct.value?.img_token);
    return ScrollWrapper(
      appBar: CustomAppBar(
        titleColor: Colors.green,
        currentPage: Routes.PRODUCT_DETAILS,
        title: controller.selectedProduct.value?.name ?? '',
        showShareButton: true,
      ),
      slivers: [
        _buildProductImage(context),
        _buildProductDetails(context),
      ],
    );
  }

  _buildProductImage(BuildContext context) {
    return PaddingWrapper(
      isSliverItem: true,
      child: SliverToBoxAdapter(
        child: SizedBox.square(
          dimension: Get.height * 0.5,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Get.height * 0.01),
            child: Hero(
              tag: 'productImage${controller.selectedProduct.value?.id ?? ""}',
              child: CarouselSlider(
                options: CarouselOptions(
                  aspectRatio: 1,
                  viewportFraction: 1,
                  initialPage: 0,
                  enableInfiniteScroll: false,
                  reverse: false,
                  autoPlay: true,
                  autoPlayInterval: 5.seconds,
                  autoPlayAnimationDuration: 1000.milliseconds,
                  autoPlayCurve: Curves.easeInOut,
                  enlargeCenterPage: true,
                  scrollDirection: Axis.horizontal,
                  // onPageChanged: (index, reason) => selected_slider(index),
                ),
                items: [
                  controller.selectedProduct.value?.image != null
                      ? (controller.selectedProduct.value?.image ?? '')
                                  .contains('http') ||
                              (controller.selectedProduct.value?.img_token ??
                                      '')
                                  .contains('https')
                          ? CachedNetworkImage(
                              height: Get.height * 0.04,
                              imageUrl:
                                  controller.selectedProduct.value?.image! ??
                                      '',
                              placeholder: (_, __) => Center(
                                child: ShimmerHelper.buildBasicShimmer(
                                  showIcon: true,
                                  horizontalPadding: 0,
                                  verticalPadding: 0,
                                  height: double.maxFinite,
                                  width: double.maxFinite,
                                ),
                              ),
                              errorWidget: (_, __, ___) => Center(
                                child: Icon(
                                  Icons.error,
                                  color: Theme.of(context).iconTheme.color,
                                ),
                              ),
                              fit: BoxFit.fill,
                            )
                          : FadeInImage(
                              height: Get.height * 0.02,
                              width: Get.height * 0.02,
                              placeholder: AssetImage(
                                  controller.selectedProduct.value?.image![0] ??
                                      ''),
                              image: AssetImage(
                                controller.selectedProduct.value?.image![0] ??
                                    '',
                              ),
                              fit: BoxFit.fill,
                            )
                      : const Center(
                          child: Text('No Image'),
                        ),
                  // ...controller.selectedProduct.value?.ProductImages != null
                  //     ? controller.selectedProduct.value!.ProductImages!
                  //         .map((ProductImg i) {
                  //         return Builder(builder: (BuildContext context) {
                  //           return Stack(
                  //             fit: StackFit.expand,
                  //             children: <Widget>[
                  //               Container(
                  //                 width: double.infinity,
                  //                 margin: const EdgeInsets.symmetric(
                  //                   horizontal: 5.0,
                  //                 ),
                  //                 decoration: BoxDecoration(
                  //                     border: Border.all(
                  //                         color: Colors.black, width: 1.5),
                  //                     borderRadius: BorderRadius.circular(9)),
                  //                 child: ClipRRect(
                  //                   borderRadius: const BorderRadius.all(
                  //                     Radius.circular(8),
                  //                   ),
                  //                   clipBehavior: Clip.hardEdge,
                  //                   child: FadeInImage(
                  //                     placeholder: NetworkImage(i.img_token!),
                  //                     image: NetworkImage(i.img_token!),
                  //                     fit: BoxFit.fill,
                  //                   ),
                  //                 ),
                  //               ),
                  //             ],
                  //           );
                  //         });
                  //       }).toList()
                  //     : [],
                ],
              ),
              // child: controller.selectedProduct.value?.img_token != null
              //     ? (controller.selectedProduct.value?.img_token ?? '')
              //                 .contains('http') ||
              //             (controller.selectedProduct.value?.img_token ?? '')
              //                 .contains('https')
              //         ? CachedNetworkImage(
              //             imageUrl:
              //                 controller.selectedProduct.value?.img_token ?? '',
              //             placeholder: (_, __) => Center(
              //               child: ShimmerHelper.buildBasicShimmer(
              //                 showIcon: true,
              //                 horizontalPadding: 0,
              //                 verticalPadding: 0,
              //                 height: double.maxFinite,
              //                 width: double.maxFinite,
              //               ),
              //             ),
              //             errorWidget: (_, __, ___) => Center(
              //               child: Icon(
              //                 Icons.error,
              //                 color: Theme.of(context).iconTheme.color,
              //               ),
              //             ),
              //             fit: BoxFit.fill,
              //           )
              //         : FadeInImage(
              //             placeholder: AssetImage(
              //                 controller.selectedProduct.value?.img_token ??
              //                     ''),
              //             image: AssetImage(
              //               controller.selectedProduct.value?.img_token ?? '',
              //             ),
              //             fit: BoxFit.fill,
              //           )
              //     : const Center(
              //         child: Text('No Image'),
              //       ),
            ),
          ),
        ),
      ),
    );
  }

  _buildProductDetails(BuildContext context) {
    return PaddingWrapper(
      isSliverItem: true,
      child: SliverToBoxAdapter(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: RichText(
                textScaleFactor: 1.0,
                textAlign: TextAlign.left,
                maxLines: 10,
                text: TextSpan(
                  children: [
                    const TextSpan(text: "\n"),
                    TextSpan(
                      text: "Product Name: ".tr,
                      style: Theme.of(context).textTheme.bodyText1?.copyWith(
                            fontFamily: GoogleFonts.inter().fontFamily,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const TextSpan(text: "\n"),
                    TextSpan(
                      text: controller.selectedProduct.value!.name,
                      style: Theme.of(context).textTheme.bodyText2?.copyWith(
                            fontFamily: GoogleFonts.inter().fontFamily,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: RichText(
                textScaleFactor: 1.0,
                textAlign: TextAlign.left,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: (controller.selectedProduct.value!.discount != null)
                          ? "${controller.formatteddiscount} "
                          : '',
                      style: Theme.of(context).textTheme.bodyText1?.copyWith(
                            fontSize: 30,
                            color: Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    TextSpan(
                      text: "${controller.formattedprice} ",
                      style: Theme.of(context).textTheme.caption?.copyWith(
                            color: controller.selectedProduct.value!.discount !=
                                    null
                                ? Colors.grey
                                : Colors.green,
                            fontSize:
                                controller.selectedProduct.value!.discount !=
                                        null
                                    ? 20
                                    : 10,
                            fontWeight:
                                controller.selectedProduct.value!.discount !=
                                        null
                                    ? FontWeight.w500
                                    : FontWeight.w200,
                            decoration:
                                controller.selectedProduct.value!.discount !=
                                        null
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: RichText(
                textScaleFactor: 1.0,
                textAlign: TextAlign.left,
                maxLines: 10,
                text: TextSpan(
                  children: [
                    const TextSpan(text: "\n"),
                    TextSpan(
                      text: "You Save: ".tr,
                      style: Theme.of(context).textTheme.bodyText1?.copyWith(
                            fontFamily: GoogleFonts.inter().fontFamily,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const TextSpan(text: "\n"),
                    TextSpan(
                      text: controller.formattedsaved.value,
                      style: Theme.of(context).textTheme.bodyText2?.copyWith(
                            fontFamily: GoogleFonts.inter().fontFamily,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: RichText(
                textScaleFactor: 1.0,
                textAlign: TextAlign.left,
                maxLines: 10,
                text: TextSpan(
                  children: [
                    const TextSpan(text: "\n"),
                    TextSpan(
                      text: "Product's Description:".tr,
                      style: Theme.of(context).textTheme.bodyText1?.copyWith(
                            fontFamily: GoogleFonts.inter().fontFamily,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const TextSpan(text: "\n"),
                    TextSpan(
                      text:
                          controller.selectedProduct.value?.productDescription,
                      style: Theme.of(context).textTheme.bodyText2?.copyWith(
                            fontFamily: GoogleFonts.inter().fontFamily,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
