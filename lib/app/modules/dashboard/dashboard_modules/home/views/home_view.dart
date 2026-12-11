import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/content_title.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/horizontal_list.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/responsive.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/sliver_bottom_spacer.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/wrapper_files/carousel_wrapper.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/wrapper_files/padding_wrapper.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/wrapper_files/scroll_wrapper.dart';
import 'package:multi_store_ecommerce_app/app/routes/app_pages.dart';
import 'package:multi_store_ecommerce_app/models/ProductDealType.dart';
import 'package:multi_store_ecommerce_app/models/list_type.dart';
import 'package:multi_store_ecommerce_app/models/shimmer_shape_type.dart';
import 'package:multi_store_ecommerce_app/services/data_service.dart';
import 'package:multi_store_ecommerce_app/themes/app_theme.dart';
import 'package:multi_store_ecommerce_app/widgets/components/loaders/horizontal_list_loader.dart';
import 'package:multi_store_ecommerce_app/widgets/custom_appbar.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ScrollWrapper(
        onRefresh: controller.refreshData,
        appBar: CustomAppBar(
          currentPage: Routes.HOME,
          showNotificationButton: true,
          title: (controller.user?.fullName ?? '').split(' ').first,
        ),
        slivers: [
          _buildSearchBar(context),
          CarouselWrapper(
            items: controller.carouselBanners,
            showLoadingIcon: true,
          ),
          ..._buildCatgoriesRow(),
          ..._buildNerbyShopsRow(context),
          // ..._buildMagazinesRow(),
          ..._buildTodaysOfferProductsRow(),
          const SliverBottomSpacer(),
        ].map((Widget sliver) => SliverMaxWidthBox(sliver: sliver)).toList(),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return PaddingWrapper(
      isSliverItem: true,
      topPadding: 6,
      bottomPadding: 6,
      child: SliverToBoxAdapter(
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () => Get.toNamed(Routes.SEARCH),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Theme.of(context).dividerColor),
              // A soft lift, not a hairline border alone, is what reads as
              // "tappable surface floating above the page" rather than just
              // an outlined box - the primary entry point on Home is worth
              // the one deliberate exception to the app's flat-card norm.
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  IconlyLight.search,
                  size: 18,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
                const SizedBox(width: 10),
                Text(
                  'Search products, shops...'.tr,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildCatgoriesRow() {
    return [
      SliverVisibility(
        visible: controller.shopCategories.isNotEmpty,
        sliver: ContentTitle(
          title: 'Categories'.tr,
          // Fixed spacing tokens, not screen-height percentages - the old
          // Get.height * 0.03 rhythm compressed noticeably on shorter
          // devices and ballooned on tablets instead of staying consistent.
          topSpacing: AppSpacing.lg,
          bottomSpacing: AppSpacing.md,
        ),
      ),
      SliverVisibility(
        visible: controller.shopCategories.isEmpty,
        sliver: const HorizontalListLoader(
          shape: ShimmerShapeType.Circle,
          showIcon: true,
        ),
      ),
      SliverVisibility(
        visible: controller.shopCategories.isNotEmpty,
        sliver: PaddingWrapper(
          isSliverItem: true,
          child: HorizontalList(
            listType: ListType.CategoryList,
            categoryItems: controller.shopCategories.reversed.toList(),
            onPressed: (_category) {
              Get.toNamed(
                Routes.SUB_MENU,
                arguments: {
                  'title': '${_category.category_name}',
                  'list-type': ListType.ShopList,
                  'category': _category,
                },
              );
            },
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildNerbyShopsRow(BuildContext context) {
    return [
      SliverVisibility(
        visible: controller.nerbyShops.isNotEmpty,
        sliver: ContentTitle(
          title: 'Shops near me'.tr,
          topSpacing: AppSpacing.lg,
          bottomSpacing: AppSpacing.xs,
          onPressed: () {
            Get.toNamed(
              Routes.SUB_MENU,
              arguments: {
                'title': 'Shops',
                'list-type': ListType.ShopList,
                "deal_type": ProductDealType.GREENDEALS,
              },
            );
          },
        ),
      ),
      SliverVisibility(
        visible: controller.nerbyShops.isEmpty,
        sliver: const HorizontalListLoader(
          showIcon: true,
        ),
      ),
      // Read directly, not through a nested Obx - this whole view is
      // already inside HomeView's own top-level Obx, which picks up this
      // reactive read the same way.
      SliverVisibility(
        visible: controller.nerbyShops.isNotEmpty &&
            DataService.to.isShowingFallbackRegionShops.value,
        sliver: PaddingWrapper(
          isSliverItem: true,
          topPadding: 0,
          bottomPadding: 8,
          child: SliverToBoxAdapter(
            child: Text(
              'No stores near your location yet - showing stores from Jaipur.'
                  .tr,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ),
        ),
      ),
      SliverVisibility(
        visible: controller.nerbyShops.isNotEmpty,
        sliver: HorizontalList(
          listType: ListType.ShopList,
          shopItems: controller.nerbyShops,
          onPressed: (_shop) {
            Get.toNamed(Routes.SHOP_DETAILS.replaceFirst(':shopId', _shop.id ?? ''));
          },
        ),
      ),
    ];
  }

  List<Widget> _buildMagazinesRow() {
    return [
      SliverVisibility(
        visible: controller.offerMagazines.isNotEmpty,
        sliver: ContentTitle(
          title: 'Offer Magazine'.tr,
          topSpacing: AppSpacing.lg,
          bottomSpacing: AppSpacing.xs,
          onPressed: () {
            Get.toNamed(
              Routes.SUB_MENU,
              arguments: {
                'title': 'Offer Magazine'.tr,
                'list-type': ListType.MagazineList,
              },
            );
          },
        ),
      ),
      SliverVisibility(
        visible: controller.offerMagazines.isEmpty,
        sliver: const HorizontalListLoader(
          showIcon: true,
        ),
      ),
      SliverVisibility(
        visible: controller.offerMagazines.isNotEmpty,
        sliver: HorizontalList(
          listType: ListType.MagazineList,
          magazineItems: controller.offerMagazines,
          onPressed: (_magazine) {
            Get.toNamed(
              Routes.MAGAZINE_DETAILS,
              arguments: {
                'magazine': _magazine,
                'hasUrl': _magazine.website_url != null,
              },
            );
          },
        ),
      ),
    ];
  }

  List<Widget> _buildTodaysOfferProductsRow() {
    return [
      SliverVisibility(
        visible: controller.todaysHotDealProducts.isNotEmpty,
        sliver: ContentTitle(
          title: "Hot Deals".tr,
          topSpacing: AppSpacing.lg,
          bottomSpacing: AppSpacing.xs,
          onPressed: () {
            Get.toNamed(
              Routes.HOT_DEALS,
              arguments: {
                'title': "Today's Hot Deals".tr,
                'list-type': ListType.ProductList,
                "deal_type": ProductDealType.HOTDEALS,
              },
            );
          },
        ),
      ),
      SliverVisibility(
        visible: controller.todaysHotDealProducts.isEmpty,
        sliver: const HorizontalListLoader(
          showIcon: true,
        ),
      ),
      //old products list
      // SliverVisibility(
      //   visible: controller.todaysHotDealProducts.isNotEmpty,
      //   sliver: HorizontalList(
      //     listType: ListType.ProductList,
      //     productItems: controller.todaysHotDealProducts,
      //     onPressed: (_product) {
      //       Get.log(_product.toString());
      //       Get.toNamed(
      //         Routes.PRODUCT_DETAILS,
      //         arguments: {
      //           'product': _product,
      //         },
      //       );
      //     },
      //   ),
      // ),
      SliverVisibility(
        visible: controller.todaysHotDealProducts.isNotEmpty,
        sliver: HorizontalList(
          listType: ListType.ProductList,
          productItems: controller.todaysHotDealProducts.reversed.toList(),
          onPressed: (_product) {
            Get.toNamed(
              Routes.PRODUCT_DETAILS,
              arguments: {
                'product': _product,
                // 'deal_type': ProductDealType.HOTDEALS
              },
            );
          },
        ),
      ),
    ];
  }
}
