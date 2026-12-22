import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/responsive.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/shimmer_files/shimmer_helper.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/wrapper_files/scroll_wrapper.dart';
import 'package:multi_store_ecommerce_app/app/routes/app_pages.dart';
import 'package:multi_store_ecommerce_app/models/ShopCategory.dart';
import 'package:multi_store_ecommerce_app/themes/app_theme.dart';
import 'package:multi_store_ecommerce_app/widgets/components/states/empty_state.dart';
import 'package:multi_store_ecommerce_app/widgets/custom_appbar.dart';
import 'package:multi_store_ecommerce_app/widgets/detail_page_bottom_bar.dart';

import '../controllers/categories_controller.dart';

class CategoriesView extends GetView<CategoriesController> {
  const CategoriesView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ScrollWrapper(
        appBar: CustomAppBar(
          currentPage: Routes.CATEGORIES,
          title: 'Categories',
          showSearchButton: true,
          onSearchButtonPressed: () => Get.toNamed(Routes.SEARCH),
        ),
        bottomNavigationBar: const DetailPageBottomBar(),
        onRefresh: controller.refreshData,
        slivers: [
          SliverVisibility(
            visible: controller.isLoading.value,
            sliver: SliverMaxWidthBox(
              sliver: SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                sliver: ShimmerHelper.buildGridShimmer(
                  sliverItem: true,
                  item_count: 6,
                  item_height: 140,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.1,
                  ),
                ),
              ),
            ),
          ),
          // Filter box - only worth the space once there are enough
          // categories that scanning the grid gets slow.
          SliverVisibility(
            visible: !controller.isLoading.value && controller.categories.length > 6,
            sliver: SliverMaxWidthBox(
              sliver: SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: TextField(
                    onChanged: controller.filter.call,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Filter categories'.tr,
                      prefixIcon: const Icon(Icons.search, size: 20),
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverVisibility(
            visible: !controller.isLoading.value &&
                controller.categories.isNotEmpty &&
                controller.visible.isEmpty,
            sliver: SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 32),
                child: AppEmptyState(
                  icon: Icons.search_off_outlined,
                  title: 'No matching categories',
                  message: 'Try a different word, or search all products instead.',
                  actionLabel: 'Search products',
                  onAction: () => Get.toNamed(Routes.SEARCH),
                ),
              ),
            ),
          ),
          SliverVisibility(
            visible: !controller.isLoading.value && controller.categories.isEmpty,
            sliver: const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: 32),
                child: AppEmptyState(
                  icon: Icons.category_outlined,
                  title: 'No categories found',
                  message: 'Check back later for new categories.',
                ),
              ),
            ),
          ),
          SliverVisibility(
            visible: !controller.isLoading.value && controller.visible.isNotEmpty,
            sliver: SliverMaxWidthBox(
              sliver: SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: Responsive.value(context, mobile: 2, tablet: 3, desktop: 4),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.1,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (BuildContext context, int index) {
                      return _CategoryCard(category: controller.visible[index]);
                    },
                    childCount: controller.visible.length,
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

class _CategoryCard extends StatelessWidget {
  final ShopCategory category;

  const _CategoryCard({required this.category});

  @override
  Widget build(BuildContext context) {
    final String image = category.image_token ?? '';
    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Get.toNamed(
          Routes.PRODUCTS,
          arguments: {'category': category.category_name ?? ''},
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            image.isEmpty
                ? Container(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.storefront_outlined,
                      size: 32,
                      color: Theme.of(context).disabledColor,
                    ),
                  )
                : CachedNetworkImage(
                    imageUrl: image,
                    fit: BoxFit.cover,
                    memCacheWidth: 320,
                    errorWidget: (_, __, ___) => Container(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: Icon(
                        Icons.storefront_outlined,
                        color: Theme.of(context).disabledColor,
                      ),
                    ),
                  ),
            // Bottom scrim so the label reads over any photo, without a
            // heavy gradient overlaying the whole card.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Color(0xB3000000), Color(0x00000000)],
                  stops: [0, 0.65],
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Text(
                category.category_name ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
