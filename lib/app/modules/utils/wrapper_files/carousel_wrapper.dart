import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/responsive.dart';
import 'package:multi_store_ecommerce_app/app/routes/app_pages.dart';
import 'package:multi_store_ecommerce_app/models/AdvertisementBanner.dart';
import 'package:multi_store_ecommerce_app/themes/app_theme.dart';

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

  double _height(BuildContext context) => Responsive.value(
        context,
        mobile: Get.height * 0.24,
        tablet: 320,
        desktop: 380,
      );

  @override
  Widget build(BuildContext context) {
    final Widget content =
        items.isEmpty ? _buildShimmerLoader(context) : _buildCarousel(context);

    if (isSliverItem) {
      return PaddingWrapper(
        isSliverItem: isSliverItem,
        topPadding: AppSpacing.sm,
        horizontalPadding: AppSpacing.md,
        child: SliverToBoxAdapter(child: content),
      );
    }
    return PaddingWrapper(
      isSliverItem: isSliverItem,
      topPadding: AppSpacing.sm,
      horizontalPadding: AppSpacing.md,
      child: content,
    );
  }

  Widget _buildShimmerLoader(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Shimmer.fromColors(
        baseColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        highlightColor: Theme.of(context).scaffoldBackgroundColor,
        child: Container(
          height: _height(context),
          width: double.infinity,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildCarousel(BuildContext context) {
    final RxInt selectedSlide = 0.obs;
    final double height = _height(context);
    final int memCacheWidth =
        (MediaQuery.of(context).size.width * MediaQuery.of(context).devicePixelRatio)
            .round();

    return SizedBox(
      height: height + 28,
      child: Stack(
        children: [
          CarouselSlider(
            options: CarouselOptions(
              height: height,
              viewportFraction: Responsive.isMobile(context) ? 0.94 : 0.6,
              initialPage: 0,
              enableInfiniteScroll: items.length > 1,
              autoPlay: items.length > 1,
              autoPlayInterval: 5.seconds,
              autoPlayAnimationDuration: 900.milliseconds,
              autoPlayCurve: Curves.easeOutCubic,
              enlargeCenterPage: true,
              scrollDirection: Axis.horizontal,
              onPageChanged: (index, reason) => selectedSlide(index),
            ),
            items: items.map((AdvertisementBanner banner) {
              return _BannerSlide(
                banner: banner,
                height: height,
                memCacheWidth: memCacheWidth,
              );
            }).toList(),
          ),
          if (items.length > 1)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Obx(
                () => Center(
                  child: AnimatedSmoothIndicator(
                    count: items.length,
                    activeIndex: selectedSlide.value,
                    effect: ExpandingDotsEffect(
                      dotHeight: 6,
                      dotWidth: 6,
                      spacing: 6,
                      activeDotColor: Theme.of(context).colorScheme.primary,
                      dotColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BannerSlide extends StatelessWidget {
  final AdvertisementBanner banner;
  final double height;
  final int memCacheWidth;

  const _BannerSlide({
    required this.banner,
    required this.height,
    required this.memCacheWidth,
  });

  @override
  Widget build(BuildContext context) {
    final String? imageUrl = banner.img_token;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Material(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        clipBehavior: Clip.antiAlias,
        elevation: 0,
        child: InkWell(
          onTap: () {
            if (banner.link_url == null || banner.link_url!.isEmpty) return;
            Get.toNamed(
              Routes.WEBVIEW,
              arguments: {"title": banner.discription, "url": banner.link_url},
            );
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (imageUrl != null && imageUrl.isNotEmpty)
                CachedNetworkImage(
                  imageUrl: imageUrl,
                  memCacheWidth: memCacheWidth,
                  fit: BoxFit.cover,
                  fadeInDuration: 200.milliseconds,
                  placeholder: (_, __) => Container(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  ),
                  errorWidget: (_, __, ___) => Container(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      color: Theme.of(context).disabledColor,
                    ),
                  ),
                )
              else
                Container(color: Theme.of(context).colorScheme.surfaceContainerHighest),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(18, 36, 18, 18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0),
                        Colors.black.withOpacity(0.68),
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Visibility(
                        visible: (banner.discription ?? '').isNotEmpty,
                        child: Text(
                          banner.discription ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                      ),
                      if ((banner.link_url ?? '').isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Shop now'.tr,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.arrow_forward,
                                size: 13,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
