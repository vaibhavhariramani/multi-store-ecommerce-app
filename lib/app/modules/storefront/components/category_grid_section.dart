import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../models/ShopCategory.dart';
import '../../../../models/storefront/section_config.dart';
import '../../../../services/data_service.dart';
import '../../../../widgets/components/buttons/circle_button.dart';
import '../../../routes/app_pages.dart';
import '../../utils/shimmer_files/shimmer_helper.dart';
import '../services/storefront_products_service.dart';

/// Category chips for this store only. If the admin picked explicit
/// `categoryIds`, those are shown; otherwise the categories are derived
/// from this shop's own products (never the platform-wide category list),
/// so a merchant's storefront never surfaces categories they don't sell.
class CategoryGridSection extends StatelessWidget {
  final String shopId;
  final CategoryGridSectionConfig config;
  const CategoryGridSection({Key? key, required this.shopId, required this.config})
      : super(key: key);

  Future<List<ShopCategory>> _resolveCategories() async {
    if (config.categoryIds.isNotEmpty) {
      final List<ShopCategory> all = DataService.to.allCategories;
      final List<ShopCategory> matches = all
          .where((ShopCategory c) => config.categoryIds.contains(c.category_name))
          .toList();
      if (matches.isNotEmpty) return matches;
    }
    final List<String> derived =
        await StorefrontProductsService().getDistinctCategories(shopId);
    return derived
        .map((String name) => ShopCategory.fromJson({'CategoryName': name, 'CategoryPicture': ''}))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ShopCategory>>(
      future: _resolveCategories(),
      builder: (BuildContext context, AsyncSnapshot<List<ShopCategory>> snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return SizedBox(
            height: 108,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: 5,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, __) => ShimmerHelper.buildCircleShimmer(radius: 32),
            ),
          );
        }
        final List<ShopCategory> categories = snapshot.data ?? [];
        if (categories.isEmpty) return const SizedBox.shrink();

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
              const SizedBox(height: 8),
              SizedBox(
                height: 108,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (BuildContext context, int index) {
                    final ShopCategory category = categories[index];
                    return CircleButton(
                      title: category.category_name ?? '',
                      buttonImage: category.image_token ?? '',
                      // This store's own products in the category, not the
                      // marketplace's list of shops.
                      onPressed: () => Get.toNamed(
                        Routes.STORE_CATEGORY
                            .replaceFirst(':storeCode', shopId)
                            .replaceFirst(':categoryId',
                                Uri.encodeComponent(category.category_name ?? '')),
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
