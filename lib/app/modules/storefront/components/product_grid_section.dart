import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../models/Product.dart';
import '../../../../models/storefront/section_config.dart';
import '../../../../themes/app_theme.dart';
import '../../../../widgets/components/cards/product_card.dart';
import '../../../routes/app_pages.dart';
import '../../utils/responsive.dart';
import '../../utils/shimmer_files/shimmer_helper.dart';
import '../services/storefront_products_service.dart';

/// Shared by ProductGridSection/FeaturedProductsSection/BestSellersSection/
/// NewArrivalsSection - a titled grid of `ProductCard`s fed by a scoped
/// query. `desktopColumns` is a content hint only (never overrides the
/// mobile floor), matching the "responsiveness lives in Flutter, not
/// Firebase" requirement.
class ProductCollectionSection extends StatelessWidget {
  final String title;
  final Future<List<Product>> Function() fetch;
  final int desktopColumns;

  const ProductCollectionSection({
    Key? key,
    required this.title,
    required this.fetch,
    this.desktopColumns = 4,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Product>>(
      future: fetch(),
      builder: (BuildContext context, AsyncSnapshot<List<Product>> snapshot) {
        final int columns = Responsive.value(
          context,
          mobile: 2,
          tablet: 3,
          desktop: desktopColumns,
        );

        if (snapshot.connectionState != ConnectionState.done) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: ShimmerHelper.buildGridShimmer(
              item_count: columns * 2,
              item_height: 140,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: AppSpacing.sm,
                mainAxisSpacing: AppSpacing.sm,
                childAspectRatio: Responsive.isMobile(context) ? 0.68 : 0.74,
              ),
            ),
          );
        }
        final List<Product> products = snapshot.data ?? [];
        if (products.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title.isNotEmpty) ...[
                Text(title, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 14),
              ],
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: products.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: AppSpacing.sm,
                  mainAxisSpacing: AppSpacing.sm,
                  childAspectRatio: Responsive.isMobile(context) ? 0.68 : 0.74,
                ),
                itemBuilder: (BuildContext context, int index) {
                  return ProductCard(
                    productItem: products[index],
                    onPressed: (Product product) => _openStoreProduct(product),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _openStoreProduct(Product product) {
    // A storefront reached via /shop-details/:shopId (Home's "Shops near
    // me" etc.) has no `storeCode` param at all - only `shopId` - so this
    // must fall back the same way StorefrontBinding does, or the built URL
    // ends up as the malformed "/store//product/..." and silently fails
    // to navigate.
    final String storeCode = Get.parameters['storeCode'] ?? Get.parameters['shopId'] ?? '';
    Get.toNamed(Routes.STORE_PRODUCT_DETAILS
        .replaceFirst(':storeCode', storeCode)
        .replaceFirst(':productId', product.id ?? product.barcode ?? ''));
  }
}

class ProductGridSection extends StatelessWidget {
  final String shopId;
  final ProductGridSectionConfig config;
  const ProductGridSection({Key? key, required this.shopId, required this.config})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final StorefrontProductsService service = StorefrontProductsService();
    return ProductCollectionSection(
      title: config.title,
      desktopColumns: config.columns.clamp(2, 5),
      fetch: () => config.productIds.isNotEmpty
          ? service.getByIds(shopId, config.productIds)
          : service.getByShopId(shopId, limit: 20),
    );
  }
}

class FeaturedProductsSection extends StatelessWidget {
  final String shopId;
  final FeaturedProductsSectionConfig config;
  const FeaturedProductsSection({Key? key, required this.shopId, required this.config})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final StorefrontProductsService service = StorefrontProductsService();
    return ProductCollectionSection(
      title: config.title,
      fetch: () => config.productIds.isNotEmpty
          ? service.getByIds(shopId, config.productIds)
          : service.getByShopId(shopId, limit: 8),
    );
  }
}

class BestSellersSection extends StatelessWidget {
  final String shopId;
  final BestSellersSectionConfig config;
  const BestSellersSection({Key? key, required this.shopId, required this.config})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final StorefrontProductsService service = StorefrontProductsService();
    return ProductCollectionSection(
      title: config.title,
      fetch: () => service.getBestSellers(shopId, limit: config.limit),
    );
  }
}

class NewArrivalsSection extends StatelessWidget {
  final String shopId;
  final NewArrivalsSectionConfig config;
  const NewArrivalsSection({Key? key, required this.shopId, required this.config})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final StorefrontProductsService service = StorefrontProductsService();
    return ProductCollectionSection(
      title: config.title,
      fetch: () => service.getNewArrivals(shopId, limit: config.limit),
    );
  }
}
