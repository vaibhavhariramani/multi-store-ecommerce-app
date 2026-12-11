import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:multi_store_ecommerce_app/app/modules/cart/controllers/cart_controller.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/responsive.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/shimmer_files/shimmer_helper.dart';
import 'package:multi_store_ecommerce_app/constants/constants.dart';
import 'package:multi_store_ecommerce_app/models/Product.dart';
import 'package:multi_store_ecommerce_app/models/ProductDealType.dart';
import 'package:multi_store_ecommerce_app/models/Shop.dart';
import 'package:multi_store_ecommerce_app/services/data_service.dart';
import 'package:multi_store_ecommerce_app/services/user_service.dart';
import 'package:multi_store_ecommerce_app/themes/app_theme.dart';
import 'package:multi_store_ecommerce_app/widgets/components/cards/common_card.dart';

class ProductCard extends StatelessWidget {
  final Product productItem;
  final ValueChanged<Product> onPressed;

  /// Shows which store this product belongs to - only meaningful where
  /// products from different merchants are mixed together (Home's Hot
  /// Deals row, the marketplace-wide product grid, search results).
  /// Left off by default since it would just be redundant clutter inside
  /// a single merchant's own storefront pages.
  final bool showStoreName;

  const ProductCard({
    Key? key,
    double? heightOfCrd,
    required this.productItem,
    required this.onPressed,
    this.showStoreName = false,
  }) : super(key: key);

  /// The struck-through reference price - the merchant's `mrp` when it's
  /// actually higher than what's charged, so a product with no real
  /// discount doesn't grow a fake strikethrough.
  double? get _strikePrice {
    final double? mrp = productItem.mrp;
    final double price = productItem.price ?? 0.0;
    if (mrp == null || mrp <= price) return null;
    return mrp;
  }

  int? get _discountPercent {
    final double? mrp = _strikePrice;
    final double price = productItem.price ?? 0.0;
    if (mrp == null || mrp <= 0) return null;
    return (((mrp - price) / mrp) * 100).round();
  }

  String? _dateCaption() {
    if (productItem.deal_type == ProductDealType.GREENDEALS &&
        productItem.expires_on != null) {
      return "Fresh until".tr + " " + dateFortter3(productItem.expires_on!);
    }
    if (productItem.deal_type == ProductDealType.HOTDEALS &&
        productItem.available_from != null &&
        productItem.expires_on != null) {
      return "${dateFortter3(productItem.available_from!)} - "
          "${dateFortter3(productItem.expires_on!)}";
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    // A tight parent (a grid cell, or an explicit SizedBox some callers
    // wrap this in) overrides this regardless - but a plain horizontal
    // ListView (e.g. Home's "Hot Deals" row) gives each child unbounded
    // width, and without a self-declared size here the card collapsed to
    // zero width and rendered as an empty row.
    final double cardWidth = Responsive.value(context, mobile: 158.0, tablet: 184.0, desktop: 200.0);
    final double? strikePrice = _strikePrice;
    final bool onSale = strikePrice != null;
    final String? caption = _dateCaption();
    final String imageUrl = (productItem.image ?? '').toString();

    // Callers that place this in a fixed-height row (Home's "Hot Deals",
    // which also turns on showStoreName - the tallest variant) size that
    // row for normal text metrics. Uncapped, a large system font-size
    // setting grows this card's text enough to overflow that fixed height;
    // clamping here keeps the layout intact while still letting the text
    // scale up somewhat for readability.
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
      ),
      child: SizedBox(
      width: cardWidth,
      child: CommonCard(
      onTap: () => onPressed(productItem),
      radius: AppRadius.lg,
      padding: EdgeInsets.zero,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              // A landscape crop keeps the image-led card compact without
              // squeezing the product name, price, and cart control.
              aspectRatio: 1.25,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildImage(context, imageUrl, cardWidth),
                  if (onSale)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.error,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Text(
                          'SALE'.tr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    (productItem.name ?? '').capitalize ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (showStoreName && (productItem.shop_id ?? '').isNotEmpty) ...[
                    const SizedBox(height: 2),
                    FutureBuilder<Shop?>(
                      future: DataService.to.getShopById(productItem.shop_id!),
                      builder: (BuildContext context, AsyncSnapshot<Shop?> snapshot) {
                        final String? name = snapshot.data?.name;
                        if (name == null || name.isEmpty) return const SizedBox.shrink();
                        return Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: 4),
                  // A Row, not the Wrap this used to be - Wrap silently grows
                  // to a second line whenever the strikethrough price and
                  // discount badge don't fit next to the main price, and
                  // that extra line's height was never budgeted for by the
                  // grid's fixed aspect ratio. A long product name pushing
                  // this row to the very bottom of the card was enough to
                  // tip it over ("Nova Professional Trimmer" etc.) - fixing
                  // this to always be exactly one line, with the least
                  // essential parts ellipsizing instead of wrapping, keeps
                  // the card's total height deterministic.
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        UserService.to.getCurrency(
                          currencytype: productItem.currency_type ?? "",
                          value: productItem.price ?? 0.0,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      if (onSale) ...[
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            UserService.to.getCurrency(
                              currencytype: productItem.currency_type ?? "",
                              value: strikePrice,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  decoration: TextDecoration.lineThrough,
                                ),
                          ),
                        ),
                        if (_discountPercent != null) ...[
                          const SizedBox(width: 6),
                          Text(
                            '$_discountPercent% ${'off'.tr}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: Theme.of(context).colorScheme.error,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ],
                    ],
                  ),
                  if (caption != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: _AddToCartControl(productItem: productItem),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildImage(BuildContext context, String imageUrl, double width) {
    if (imageUrl.isEmpty) {
      return Container(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            color: Theme.of(context).disabledColor,
          ),
        ),
      );
    }
    if (!imageUrl.contains('http')) {
      return Image.asset(imageUrl, fit: BoxFit.cover);
    }
    return Hero(
      // identityHashCode, not productItem.id - barcode-derived ids can be
      // blank or duplicated across products (bad merchant data entry), and
      // two Heroes sharing a tag while both mounted in the same list crashes
      // with "multiple heroes share the same tag within a subtree". The
      // object identity is always unique per card, and still matches the
      // details page's Hero since Get.arguments passes this exact instance
      // through rather than a re-fetched copy.
      tag: 'productImage${identityHashCode(productItem)}',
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

class _AddToCartControl extends StatelessWidget {
  final Product productItem;

  const _AddToCartControl({required this.productItem});

  String get _productId => productItem.id ?? productItem.barcode ?? '';

  @override
  Widget build(BuildContext context) {
    final CartController cart = CartController.to;
    return Obx(() {
      final int qty = cart.quantityInCart(_productId);
      if (qty <= 0) {
        return Material(
          color: Theme.of(context).colorScheme.primary,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => cart.addToCart(productItem),
            child: const Padding(
              padding: EdgeInsets.all(7),
              child: Icon(Icons.add_shopping_cart, size: 16, color: Colors.white),
            ),
          ),
        );
      }
      return DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _stepperButton(
              context,
              icon: Icons.remove,
              onTap: () => cart.decrementQuantity(_productId),
            ),
            SizedBox(
              width: 20,
              child: Text(
                '$qty',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            _stepperButton(
              context,
              icon: Icons.add,
              onTap: () => cart.incrementQuantity(_productId),
            ),
          ],
        ),
      );
    });
  }

  Widget _stepperButton(
    BuildContext context, {
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 13, color: Colors.white),
      ),
    );
  }
}
