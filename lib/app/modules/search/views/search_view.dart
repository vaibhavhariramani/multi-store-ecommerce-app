import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';

import '../../../../models/Product.dart';
import '../../../../models/Shop.dart';
import '../../../../models/list_type.dart';
import '../../../../themes/app_theme.dart';
import '../../../../widgets/components/gridview/grid_list.dart';
import '../../../../widgets/components/states/empty_state.dart';
import '../../../routes/app_pages.dart';
import '../../utils/responsive.dart';
import '../../utils/wrapper_files/scroll_wrapper.dart';
import '../controllers/search_controller.dart';

class SearchView extends GetView<AppSearchController> {
  const SearchView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ScrollWrapper(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: controller.textController,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: controller.onQueryChanged,
          decoration: InputDecoration(
            hintText: 'Search stores or products'.tr,
            border: InputBorder.none,
            prefixIcon: const Icon(IconlyLight.search, size: 20),
          ),
        ),
        actions: [
          Obx(
            () => controller.query.value.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: controller.clearQuery,
                  ),
          ),
        ],
      ),
      slivers: [
        Obx(() {
          final String q = controller.query.value.trim();

          if (q.isEmpty) {
            return SliverMaxWidthBox(sliver: _buildRecentSearches(context));
          }

          if (controller.isSearching.value) {
            return const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          if (controller.shopResults.isEmpty && controller.productResults.isEmpty) {
            return const SliverFillRemaining(
              hasScrollBody: false,
              child: AppEmptyState(
                icon: IconlyLight.search,
                title: 'No matches found',
                message: 'Try a different search term.',
              ),
            );
          }

          return SliverMaxWidthBox(sliver: _buildResults(context));
        }),
      ],
    );
  }

  Widget _buildRecentSearches(BuildContext context) {
    return Obx(() {
      if (controller.recentSearches.isEmpty) {
        return const SliverToBoxAdapter(child: SizedBox.shrink());
      }
      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        sliver: SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recent searches'.tr, style: Theme.of(context).textTheme.titleMedium),
                  TextButton(
                    onPressed: controller.clearRecentSearches,
                    child: Text('Clear'.tr),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: controller.recentSearches.map((String term) {
                  return InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    onTap: () => controller.selectRecent(term),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: Theme.of(context).dividerColor),
                      ),
                      child: Text(term, style: Theme.of(context).textTheme.bodyMedium),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildResults(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        if (controller.shopResults.isNotEmpty) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            sliver: SliverToBoxAdapter(
              child: Text('Stores'.tr, style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            sliver: SliverList.separated(
              itemCount: controller.shopResults.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (BuildContext context, int index) {
                return _ShopResultTile(shop: controller.shopResults[index]);
              },
            ),
          ),
        ],
        if (controller.productResults.isNotEmpty) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            sliver: SliverToBoxAdapter(
              child: Text('Products'.tr, style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            sliver: GridList(
              listType: ListType.ProductList,
              productItems: controller.productResults,
              onPressed: (dynamic product) => Get.toNamed(
                Routes.PRODUCT_DETAILS,
                arguments: {'title': '${(product as Product).name}', 'product': product},
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ShopResultTile extends StatelessWidget {
  final Shop shop;
  const _ShopResultTile({required this.shop});

  @override
  Widget build(BuildContext context) {
    final List<String> images = shop.img_token ?? [];
    final String? imageUrl = images.isNotEmpty ? images.first : null;

    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Get.toNamed(Routes.SHOP_DETAILS.replaceFirst(':shopId', shop.id ?? '')),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              height: 64,
              child: imageUrl == null || imageUrl.isEmpty
                  ? Container(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: Icon(Icons.storefront_outlined, color: Theme.of(context).disabledColor),
                    )
                  : CachedNetworkImage(imageUrl: imageUrl, fit: BoxFit.cover, memCacheWidth: 128),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      (shop.name?.capitalize ?? '').tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      shop.phy_address ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: Theme.of(context).disabledColor),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}
