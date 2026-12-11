import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';
import 'package:tap_debouncer/tap_debouncer.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/responsive.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/shimmer_files/shimmer_helper.dart';
import 'package:multi_store_ecommerce_app/models/Shop.dart';
import 'package:multi_store_ecommerce_app/services/data_service.dart';
import 'package:multi_store_ecommerce_app/themes/app_theme.dart';
import 'package:multi_store_ecommerce_app/widgets/components/cards/common_card.dart';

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
    final double cardWidth = Responsive.value(
      context,
      mobile: 172.0,
      tablet: 208.0,
      desktop: 232.0,
    );
    final List<String> images = shopItem.img_token ?? [];
    final String? imageUrl = images.isNotEmpty ? images.first : null;

    return TapDebouncer(
      onTap: () async {
        onPressed(shopItem);
        await Future<void>.delayed(400.milliseconds);
      },
      builder: (BuildContext context, TapDebouncerFunc? onTap) {
        return CommonCard(
          onTap: onTap,
          radius: AppRadius.lg,
          padding: EdgeInsets.zero,
          child: SizedBox(
            width: cardWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AspectRatio(
                  aspectRatio: 1.2,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildImage(context, imageUrl, cardWidth),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: _FavoriteButton(
                          shopItem: shopItem,
                          onFavoritePressed: onFavoritePressed,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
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
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildImage(BuildContext context, String? imageUrl, double width) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return Container(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Center(
          child: Icon(
            Icons.storefront_outlined,
            color: Theme.of(context).disabledColor,
            size: 32,
          ),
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
        memCacheWidth: (width * 2).round(),
        fit: BoxFit.cover,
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
          child: Icon(Icons.error_outline, color: Theme.of(context).disabledColor),
        ),
      ),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  final Shop shopItem;
  final ValueChanged<bool> onFavoritePressed;

  const _FavoriteButton({
    required this.shopItem,
    required this.onFavoritePressed,
  });

  @override
  Widget build(BuildContext context) {
    return TapDebouncer(
      onTap: () async {
        onFavoritePressed(
          DataService.to.isShopFavorite(shopId: shopItem.id!),
        );
        await Future<void>.delayed(400.milliseconds);
      },
      builder: (BuildContext context, TapDebouncerFunc? onTap) {
        return Obx(() {
          final bool isFav =
              DataService.to.isShopFavorite(shopId: shopItem.id!);
          return Material(
            color: Colors.black.withOpacity(0.35),
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onTap,
              customBorder: const CircleBorder(),
              child: Padding(
                padding: const EdgeInsets.all(6.0),
                child: Icon(
                  isFav ? IconlyBold.heart : IconlyLight.heart,
                  size: 18,
                  color: isFav ? AppTheme.error : Colors.white,
                ),
              ),
            ),
          );
        });
      },
    );
  }
}

class _RatingPill extends StatelessWidget {
  final String? rating;

  const _RatingPill({required this.rating});

  @override
  Widget build(BuildContext context) {
    final String display =
        (rating == null || rating!.isEmpty) ? '—' : rating!;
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
