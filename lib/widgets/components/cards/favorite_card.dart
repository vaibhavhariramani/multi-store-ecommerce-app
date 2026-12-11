import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';
import 'package:tap_debouncer/tap_debouncer.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/shimmer_files/shimmer_helper.dart';
import 'package:multi_store_ecommerce_app/app/routes/app_pages.dart';
import 'package:multi_store_ecommerce_app/models/Shop.dart';
import 'package:multi_store_ecommerce_app/services/data_service.dart';
import 'package:multi_store_ecommerce_app/themes/app_theme.dart';

import 'common_card.dart';

/// A saved shop, as a compact row - same visual language as [ShopCard]
/// (image treatment, rating pill, theme tokens) rather than the bespoke,
/// hardcoded-sizing layout this widget used to have.
class FavoriteCard extends StatelessWidget {
  final Shop shopItem;
  const FavoriteCard({
    Key? key,
    required this.shopItem,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<String> images = shopItem.img_token ?? [];
    final String? imageUrl = images.isNotEmpty ? images.first : null;

    return CommonCard(
      onTap: () =>
          Get.toNamed(Routes.SHOP_DETAILS.replaceFirst(':shopId', shopItem.id ?? '')),
      radius: AppRadius.md,
      padding: EdgeInsets.zero,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(AppRadius.md),
              bottomLeft: Radius.circular(AppRadius.md),
            ),
            child: SizedBox(
              width: 84,
              height: 84,
              child: _buildImage(context, imageUrl),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    (shopItem.name?.capitalize ?? '').tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        IconlyLight.location,
                        size: 13,
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          shopItem.phy_address ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _RatingPill(rating: shopItem.rating),
                ],
              ),
            ),
          ),
          TapDebouncer(
            onTap: () async {
              await DataService.to.toggleFavorite(
                isFavValue: DataService.to.isShopFavorite(shopId: shopItem.id!),
                favShopItem: shopItem,
              );
            },
            builder: (BuildContext context, TapDebouncerFunc? onTap) {
              return IconButton(
                icon: const Icon(IconlyBold.heart, color: AppTheme.error),
                onPressed: onTap,
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _buildImage(BuildContext context, String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return Container(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Icon(
          Icons.storefront_outlined,
          color: Theme.of(context).disabledColor,
        ),
      );
    }
    if (!imageUrl.contains('http')) {
      return Image.asset(imageUrl, fit: BoxFit.cover);
    }
    return Hero(
      tag: 'shopImage${shopItem.id}',
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        memCacheWidth: 168,
        fit: BoxFit.cover,
        placeholder: (_, __) => ShimmerHelper.buildBasicShimmer(
          showIcon: true,
          horizontalPadding: 0,
          verticalPadding: 0,
          height: double.maxFinite,
          width: double.maxFinite,
        ),
        errorWidget: (_, __, ___) => Icon(
          Icons.error_outline,
          color: Theme.of(context).disabledColor,
        ),
      ),
    );
  }
}

class _RatingPill extends StatelessWidget {
  final String? rating;

  const _RatingPill({required this.rating});

  @override
  Widget build(BuildContext context) {
    final String display = (rating == null || rating!.isEmpty) ? '—' : rating!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.amber.withOpacity(0.14),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(IconlyBold.star, size: 12, color: AppTheme.amber),
          const SizedBox(width: 3),
          Text(
            display,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppTheme.amber,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
