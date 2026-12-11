import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/responsive.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/shimmer_files/shimmer_helper.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/wrapper_files/scroll_wrapper.dart';
import 'package:multi_store_ecommerce_app/app/routes/app_pages.dart';
import 'package:multi_store_ecommerce_app/models/ShopCategory.dart';
import 'package:multi_store_ecommerce_app/models/list_type.dart';
import 'package:multi_store_ecommerce_app/themes/app_theme.dart';
import 'package:multi_store_ecommerce_app/widgets/components/gridview/grid_list.dart';
import 'package:multi_store_ecommerce_app/widgets/components/states/empty_state.dart';
import 'package:multi_store_ecommerce_app/widgets/custom_appbar.dart';
import 'package:multi_store_ecommerce_app/widgets/detail_page_bottom_bar.dart';

import '../controllers/all_products_controller.dart';

class AllProductsView extends GetView<AllProductsController> {
  const AllProductsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ScrollWrapper(
        appBar: const CustomAppBar(currentPage: Routes.PRODUCTS, title: 'Products'),
        bottomNavigationBar: const DetailPageBottomBar(),
        onRefresh: controller.refreshData,
        slivers: [
          SliverMaxWidthBox(
            sliver: SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSearchField(context),
                    const SizedBox(height: 14),
                    _buildCategoryChips(context),
                    const SizedBox(height: 10),
                    _buildSortRow(context),
                  ],
                ),
              ),
            ),
          ),
          SliverVisibility(
            visible: controller.isLoading.value,
            sliver: SliverMaxWidthBox(
              sliver: SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                sliver: ShimmerHelper.buildGridShimmer(
                  sliverItem: true,
                  item_count: Responsive.gridColumns(context) * 3,
                  item_height: 220,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: Responsive.gridColumns(context),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.62,
                  ),
                ),
              ),
            ),
          ),
          SliverVisibility(
            visible: !controller.isLoading.value && controller.filteredProducts.isEmpty,
            sliver: SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 32),
                child: AppEmptyState(
                  icon: IconlyLight.bag_2,
                  title: 'No products found',
                  message: controller.searchQuery.value.isEmpty
                      ? 'Try a different category or check back later.'
                      : 'Try a different search term or category.',
                ),
              ),
            ),
          ),
          SliverVisibility(
            visible: !controller.isLoading.value && controller.filteredProducts.isNotEmpty,
            sliver: SliverMaxWidthBox(
              sliver: SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                sliver: GridList(
                  listType: ListType.ProductList,
                  productItems: controller.filteredProducts,
                  onPressed: (product) {
                    Get.toNamed(
                      Routes.PRODUCT_DETAILS,
                      arguments: {'title': '${product.name}', 'product': product},
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return TextField(
      onChanged: controller.setSearch,
      decoration: InputDecoration(
        hintText: 'Search products...'.tr,
        prefixIcon: Icon(IconlyLight.search, color: Theme.of(context).iconTheme.color),
      ),
    );
  }

  Widget _buildCategoryChips(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _CategoryChip(
            label: 'All'.tr,
            selected: controller.selectedCategory.value.isEmpty,
            onTap: () => controller.setCategory(''),
          ),
          ...controller.categories.map(
            (ShopCategory c) => Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _CategoryChip(
                label: c.category_name ?? '',
                selected: controller.selectedCategory.value == (c.category_name ?? ''),
                onTap: () => controller.setCategory(c.category_name ?? ''),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildFilterButton(context),
        Row(
          children: [
            Text('Sort by'.tr, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(width: 8),
            _buildSortDropdown(context),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterButton(BuildContext context) {
    final bool active = controller.hasActiveFilter;
    return OutlinedButton.icon(
      onPressed: () => _showFilterSheet(context),
      style: OutlinedButton.styleFrom(
        foregroundColor: active ? Theme.of(context).colorScheme.primary : null,
        side: BorderSide(
          color: active ? Theme.of(context).colorScheme.primary : Theme.of(context).dividerColor,
        ),
      ),
      icon: const Icon(Icons.tune, size: 16),
      label: Text(active ? 'Filters (1)'.tr : 'Filters'.tr),
    );
  }

  void _showFilterSheet(BuildContext context) {
    RangeValues draft = controller.priceRange.value ??
        RangeValues(0, controller.maxAvailablePrice == 0 ? 1 : controller.maxAvailablePrice);
    final double max = controller.maxAvailablePrice == 0 ? 1 : controller.maxAvailablePrice;

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Filter'.tr, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 20),
                    Text('Price'.tr, style: Theme.of(context).textTheme.titleMedium),
                    Text(
                      '${draft.start.round()} - ${draft.end.round()}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                    RangeSlider(
                      values: draft,
                      min: 0,
                      max: max,
                      divisions: 20,
                      labels: RangeLabels('${draft.start.round()}', '${draft.end.round()}'),
                      onChanged: (RangeValues values) => setState(() => draft = values),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              controller.clearFilters();
                              Navigator.of(sheetContext).pop();
                            },
                            child: Text('Reset'.tr),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              controller.setPriceRange(draft);
                              Navigator.of(sheetContext).pop();
                            },
                            child: Text('Apply'.tr),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSortDropdown(BuildContext context) {
    return DropdownButton<ProductSortOption>(
          value: controller.sortOption.value,
          underline: const SizedBox.shrink(),
          borderRadius: BorderRadius.circular(AppRadius.md),
          style: Theme.of(context).textTheme.bodyMedium,
          items: [
            DropdownMenuItem(
              value: ProductSortOption.recent,
              child: Text('Recent'.tr),
            ),
            DropdownMenuItem(
              value: ProductSortOption.priceLowToHigh,
              child: Text('Price: Low to High'.tr),
            ),
            DropdownMenuItem(
              value: ProductSortOption.priceHighToLow,
              child: Text('Price: High to Low'.tr),
            ),
          ],
          onChanged: (ProductSortOption? option) {
            if (option != null) controller.setSort(option);
          },
        );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: selected ? scheme.primary : Theme.of(context).dividerColor,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: selected ? Colors.white : null,
              ),
        ),
      ),
    );
  }
}
