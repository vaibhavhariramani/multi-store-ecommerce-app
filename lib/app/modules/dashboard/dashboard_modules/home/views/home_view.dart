import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vds_ecom/app/modules/utils/content_title.dart';
import 'package:vds_ecom/app/modules/utils/horizontal_list.dart';
import 'package:vds_ecom/app/modules/utils/sliver_bottom_spacer.dart';
import 'package:vds_ecom/app/modules/utils/wrapper_files/carousel_wrapper.dart';
import 'package:vds_ecom/app/modules/utils/wrapper_files/padding_wrapper.dart';
import 'package:vds_ecom/app/modules/utils/wrapper_files/scroll_wrapper.dart';
import 'package:vds_ecom/app/routes/app_pages.dart';
import 'package:vds_ecom/models/ProductDealType.dart';
import 'package:vds_ecom/models/list_type.dart';
import 'package:vds_ecom/models/shimmer_shape_type.dart';
import 'package:vds_ecom/widgets/components/loaders/horizontal_list_loader.dart';
import 'package:vds_ecom/widgets/custom_appbar.dart';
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
          title: (controller.user?.fullname ?? '').split(' ').first,
        ),
        slivers: [
          CarouselWrapper(
            items: controller.carouselBanners,
            showLoadingIcon: true,
          ),
          ..._buildCatgoriesRow(),
          ..._buildNerbyShopsRow(),
          ..._buildMagazinesRow(),
          ..._buildTodaysOfferProductsRow(),
          const SliverBottomSpacer(),
        ],
      ),
    );
  }

  List<Widget> _buildCatgoriesRow() {
    return [
      SliverVisibility(
        visible: controller.shopCategories.isNotEmpty,
        sliver: ContentTitle(
          title: 'Categories'.tr,
          topSpacing: Get.height * 0.03,
          bottomSpacing: Get.height * 0.02,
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

  List<Widget> _buildNerbyShopsRow() {
    return [
      SliverVisibility(
        visible: controller.nerbyShops.isNotEmpty,
        sliver: ContentTitle(
          title: 'Supermarkets near me'.tr,
          topSpacing: Get.height * 0.03,
          bottomSpacing: Get.height * 0.005,
          onPressed: () {
            Get.toNamed(
              Routes.SUB_MENU,
              arguments: {
                'title': 'Supermarkets',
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
      SliverVisibility(
        visible: controller.nerbyShops.isNotEmpty,
        sliver: HorizontalList(
          listType: ListType.ShopList,
          shopItems: controller.nerbyShops,
          onPressed: (_shop) {
            Get.toNamed(
              Routes.SHOP_DETAILS,
              arguments: {
                'shop': _shop,
                "deal_type": ProductDealType.GREENDEALS
              },
            );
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
          topSpacing: Get.height * 0.03,
          bottomSpacing: Get.height * 0.005,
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
          title: "Today's Hot Deals".tr,
          topSpacing: Get.height * 0.03,
          bottomSpacing: Get.height * 0.005,
          onPressed: () {
            Get.toNamed(
              Routes.SUB_MENU,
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
