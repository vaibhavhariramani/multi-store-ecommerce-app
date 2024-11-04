import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';
import 'package:tap_debouncer/tap_debouncer.dart';
import 'package:vds_ecom/app/modules/utils/shimmer_files/shimmer_helper.dart';
import 'package:vds_ecom/app/modules/utils/wrapper_files/padding_wrapper.dart';
import 'package:vds_ecom/app/routes/app_pages.dart';
import 'package:vds_ecom/models/Shop.dart';
import 'package:vds_ecom/services/data_service.dart';

import 'common_card.dart';

class FavoriteCard extends StatelessWidget {
  final Shop shopItem;
  const FavoriteCard({
    Key? key,
    required this.shopItem,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final RxBool isFavPressed = false.obs;

    return CommonCard(
      onTap: () {
        Get.toNamed(
          Routes.SHOP_DETAILS,
          arguments: {
            'shop': shopItem,
          },
        );
      },
      elevation: 4,
      padding: EdgeInsets.zero,
      child: SizedBox(
        height: Get.height * 0.13,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: double.maxFinite,
              width: Get.width * 0.3,
              child: Hero(
                tag: 'shopImage${shopItem.id}',
                child: (shopItem.img_token ?? []).isEmpty
                    ? const Center(
                        child: Text('No image'),
                      )
                    : shopItem.img_token![0].contains("http") ||
                            shopItem.img_token![0].contains("https")
                        ? CachedNetworkImage(
                            imageUrl: shopItem.img_token![0],
                            fit: BoxFit.fill,
                            alignment: Alignment.bottomLeft,
                            progressIndicatorBuilder: (_, __, ___) =>
                                ShimmerHelper.buildBasicShimmer(
                              width: double.maxFinite,
                              height: double.maxFinite,
                            ),
                            errorWidget: (_, __, ___) => Icon(
                              Icons.error,
                              color: Theme.of(context).iconTheme.color,
                            ),
                          )
                        : FadeInImage(
                            alignment: Alignment.bottomLeft,
                            placeholder: AssetImage(shopItem.img_token![0]),
                            image: AssetImage(shopItem.img_token![0]),
                            fit: BoxFit.fill,
                          ),
              ),
            ),
            Expanded(
              child: PaddingWrapper(
                isSliverItem: false,
                horizontalPadding: 0,
                leftPadding: 10,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    RichText(
                      textScaleFactor: 1.0,
                      maxLines: 3,
                      textAlign: TextAlign.left,
                      overflow: TextOverflow.ellipsis,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: shopItem.name,
                            style:
                                Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.w400,
                                      fontStyle: FontStyle.normal,
                                      letterSpacing: -0.28,
                                    ),
                          ),
                          TextSpan(
                              text: shopItem.phy_address == null ? '' : '\n'),
                          TextSpan(
                            text: shopItem.phy_address ?? '',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  // fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  fontStyle: FontStyle.normal,
                                  letterSpacing: -0.28,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            TapDebouncer(
              onTap: () async {
                await DataService.to.toggleFavorite(
                  isFavValue:
                      DataService.to.isShopFavorite(shopId: shopItem.id!).value,
                  favShopItem: shopItem,
                );
              },
              builder: (BuildContext context, TapDebouncerFunc? onTap) {
                return IconButton(
                  icon: const Icon(
                    IconlyBold.heart,
                    color: Colors.green,
                  ),
                  onPressed: onTap,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
