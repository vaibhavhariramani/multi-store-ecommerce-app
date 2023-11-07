import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';
import 'package:tap_debouncer/tap_debouncer.dart';
import 'package:vds_ecom/app/modules/utils/shimmer_files/shimmer_helper.dart';
import 'package:vds_ecom/models/Shop.dart';
import 'package:vds_ecom/services/data_service.dart';
import 'package:vds_ecom/widgets/components/cards/common_card.dart';

class ShopCard extends StatelessWidget {
  final Shop shopItem;
  final ValueChanged<Shop> onPressed;
  final ValueChanged<bool> onFavoritePressed;
  const ShopCard({
    Key? key,
    required this.shopItem,
    required this.onPressed,
    required this.onFavoritePressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TapDebouncer(
      onTap: () async {
        onPressed(shopItem);
        await Future<void>.delayed(1.seconds);
      }, // your tap handler moved here
      builder: (BuildContext context, TapDebouncerFunc? onTap) {
        return CommonCard(
          onTap: onTap,
          margin: EdgeInsets.symmetric(
            vertical: Get.height * 0.005,
          ),
          color: Theme.of(context).cardColor,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          clipBehavior: Clip.antiAliasWithSaveLayer,
          child: SizedBox(
            width: Get.width * 0.38,
            height: double.maxFinite,
            child: Padding(
              padding: EdgeInsets.all(Get.height * 0.008),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: (shopItem.img_token ?? []).isNotEmpty
                        ? SizedBox(
                            width: double.maxFinite,
                            height: double.maxFinite,
                            child: Stack(
                              alignment: Alignment.center,
                              fit: StackFit.expand,
                              children: [
                                Hero(
                                  tag: 'shopImage${shopItem.id}'.tr,
                                  child: shopItem.img_token![0]
                                              .contains('http') ||
                                          shopItem.img_token![0]
                                              .contains('https')
                                      ? CachedNetworkImage(
                                          imageUrl: shopItem.img_token![0],
                                          placeholder: (_, __) => Center(
                                            child:
                                                ShimmerHelper.buildBasicShimmer(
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
                                              color: Theme.of(context)
                                                  .iconTheme
                                                  .color,
                                            ),
                                          ),
                                          fit: BoxFit.fill,
                                        )
                                      : FadeInImage(
                                          placeholder: AssetImage(
                                              shopItem.img_token![0]),
                                          image: AssetImage(
                                              shopItem.img_token![0]),
                                          fit: BoxFit.fill,
                                        ),
                                ),
                                Positioned(
                                  top: 3,
                                  right: 4,
                                  child: Card(
                                    shape: const CircleBorder(),
                                    elevation: 3,
                                    margin: EdgeInsets.zero,
                                    child: TapDebouncer(
                                      onTap: () async {
                                        onFavoritePressed(
                                          DataService.to
                                              .isShopFavorite(
                                                shopId: shopItem.id!,
                                              )
                                              .value,
                                        );
                                        await Future<void>.delayed(1.seconds);
                                      },
                                      builder: (BuildContext context,
                                          TapDebouncerFunc? onTap) {
                                        return Obx(
                                          () => IconButton(
                                            icon: DataService.to
                                                    .isShopFavorite(
                                                        shopId: shopItem.id!)
                                                    .value
                                                ? const Icon(
                                                    IconlyBold.heart,
                                                    color: Colors.green,
                                                  )
                                                : Icon(
                                                    Get.isDarkMode
                                                        ? IconlyLight.heart
                                                        : IconlyBold.heart,
                                                    color: Theme.of(context)
                                                        .disabledColor,
                                                  ),
                                            onPressed: onTap,
                                            iconSize: 24,
                                            constraints: BoxConstraints.loose(
                                              const Size(30, 30),
                                            ),
                                            padding: EdgeInsets.zero,
                                            hoverColor: Colors.transparent,
                                            splashColor: Colors.transparent,
                                            highlightColor: Colors.transparent,
                                            focusColor: Colors.transparent,
                                            disabledColor: Colors.transparent,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Center(
                            child: Text(
                              'No image'.tr,
                            ),
                          ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          (shopItem.name?.capitalize ?? '').tr,
                          textScaleFactor: 1.0,
                          style:
                              Theme.of(context).textTheme.bodyText1?.copyWith(
                                    fontWeight: FontWeight.w400,
                                    // color: Colors.green,
                                    fontSize: 16,
                                  ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                shopItem.phy_address ?? '',
                                textScaleFactor: 1.0,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.caption,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  shopItem.rating.toString(),
                                  textScaleFactor: 1.0,
                                  style: Theme.of(context)
                                      .textTheme
                                      .caption
                                      ?.copyWith(
                                        fontWeight: FontWeight.w400,
                                      ),
                                ),
                                SizedBox(
                                  width: Get.width * 0.005,
                                ),
                                Icon(
                                  IconlyBold.star,
                                  color: Colors.green,
                                  size: Theme.of(context)
                                      .textTheme
                                      .caption
                                      ?.fontSize,
                                ),
                              ],
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
