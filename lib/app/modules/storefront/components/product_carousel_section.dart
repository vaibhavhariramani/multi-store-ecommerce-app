import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../models/Product.dart';
import '../../../../models/storefront/section_config.dart';
import '../../../../widgets/components/cards/product_card.dart';
import '../../../routes/app_pages.dart';
import '../../utils/responsive.dart';
import '../../utils/shimmer_files/shimmer_helper.dart';
import '../services/storefront_products_service.dart';

class ProductCarouselSection extends StatelessWidget {
  final String shopId;
  final ProductCarouselSectionConfig config;
  const ProductCarouselSection({Key? key, required this.shopId, required this.config})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final StorefrontProductsService service = StorefrontProductsService();
    return FutureBuilder<List<Product>>(
      future: config.productIds.isNotEmpty
          ? service.getByIds(shopId, config.productIds)
          : service.getByShopId(shopId, limit: 10),
      builder: (BuildContext context, AsyncSnapshot<List<Product>> snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return SizedBox(
            height: Responsive.isMobile(context) ? 290 : 310,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: 4,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, __) => SizedBox(
                width: Responsive.isMobile(context) ? 158 : 184,
                child: ShimmerHelper.buildBasicShimmer(height: double.infinity),
              ),
            ),
          );
        }
        final List<Product> products = snapshot.data ?? [];
        if (products.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (config.title.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(config.title, style: Theme.of(context).textTheme.headlineSmall),
                ),
              const SizedBox(height: 14),
              SizedBox(
                height: Responsive.isMobile(context) ? 290 : 310,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: products.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (BuildContext context, int index) {
                    return SizedBox(
                      width: Responsive.isMobile(context) ? 158 : 184,
                      child: ProductCard(
                        productItem: products[index],
                        onPressed: (Product product) {
                          // See product_grid_section.dart's _openStoreProduct -
                          // storeCode isn't present when this storefront was
                          // reached via /shop-details/:shopId.
                          final String storeCode =
                              Get.parameters['storeCode'] ?? Get.parameters['shopId'] ?? '';
                          Get.toNamed(Routes.STORE_PRODUCT_DETAILS
                              .replaceFirst(':storeCode', storeCode)
                              .replaceFirst(':productId', product.id ?? product.barcode ?? ''));
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
