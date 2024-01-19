import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vds_ecom/app/modules/utils/input_fields/search_input_field.dart';

import '../../../../../../models/ProductDealType.dart';
import '../../../../../../models/list_type.dart';
import '../../../../../../widgets/components/gridview/grid_list.dart';
import '../../../../../../widgets/custom_appbar.dart';
import '../../../../../routes/app_pages.dart';
import '../../../../utils/shimmer_files/shimmer_helper.dart';
import '../../../../utils/wrapper_files/padding_wrapper.dart';
import '../../../../utils/wrapper_files/scroll_wrapper.dart';
import '../controllers/sub_menu_controller.dart';

class SubMenuView extends GetView<SubMenuController> {
  const SubMenuView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (Get.previousRoute == Get.currentRoute) {
      Get.routing.current = Routes.SUB_MENU;
    }
    // if ((!controller.subMenuLoading.value &&
    //         controller.allNerbyShops.isEmpty) ||
    //     (!controller.subMenuLoading.value &&
    //         controller.allOfferMagazines.isEmpty) ||
    //     (!controller.subMenuLoading.value &&
    //         controller.allHotDealProducts.isEmpty) ||
    //     (!controller.subMenuLoading.value &&
    //         controller.allShopsByCategory.isEmpty)) {
    //   return Scaffold(
    //     appBar: CustomAppBar(
    //       title: controller.title.value + " near me".tr,
    //       currentPage: Routes.SUB_MENU,
    //       showSearchButton: !controller.isSearchVisible.value,
    //       onSearchButtonPressed: () {
    //         controller.isSearchVisible.toggle();
    //       },
    //     ),
    //     body: Center(
    //       child: Text("No Deals Found"),
    //     ),
    //   );
    // }
    // if (!controller.subMenuLoading.value &&
    //     controller.allNerbyShops.isEmpty &&
    //     controller.allOfferMagazines.isEmpty &&
    //     controller.allHotDealProducts.isEmpty &&
    //     controller.allShopsByCategory.isEmpty) {
    //   return Scaffold(
    //     appBar: CustomAppBar(
    //       title: controller.title.value + " near me".tr,
    //       currentPage: Routes.SUB_MENU,
    //       showSearchButton: !controller.isSearchVisible.value,
    //       onSearchButtonPressed: () {
    //         controller.isSearchVisible.toggle();
    //       },
    //     ),
    //     body: Center(
    //       child: Text("No Deals Found"),
    //     ),
    //   );
    // }
    return Obx(
      () => RefreshIndicator(
        onRefresh: controller.refreshData,
        child: ScrollWrapper(
          appBar: CustomAppBar(
            titleColor: Colors.green,
            title: controller.title.value + " near me".tr,
            currentPage: Routes.SUB_MENU,
            showSearchButton: !controller.isSearchVisible.value,
            onSearchButtonPressed: () {
              controller.isSearchVisible.toggle();
            },
          ),
          slivers: [
            PaddingWrapper(
              isSliverItem: true,
              horizontalPadding: 0,
              bottomPadding: Get.height * 0.02,
              child: SearchBar2(
                searchFrom: controller.title.value,
                isSliverItem: true,
                form: () => controller.searchForm,
                onSubmit: () {
                  controller.searchForm.unfocus();
                },
                showSearchField: controller.isSearchVisible.value,
                onSearchVisibility: (bool _isSearchVisible) =>
                    controller.isSearchVisible(_isSearchVisible),
              ),
            ),
            SliverVisibility(
              visible: controller.subMenuLoading.value,
              sliver: PaddingWrapper(
                isSliverItem: true,
                child: ShimmerHelper.buildGridShimmer(
                  sliverItem: true,
                  showIcon: true,
                ),
              ),
            ),
            SliverVisibility(
              visible: !controller.subMenuLoading.value
                  ? controller.listType.value == ListType.ShopList
                  : false,
              sliver: PaddingWrapper(
                isSliverItem: true,
                child: GridList(
                  shopItems: controller.searchQuery.isEmpty
                      ? controller.allNerbyShops
                      : controller.allNerbyShops
                          .where((p0) =>
                              p0.name?.toLowerCase().contains(
                                  controller.searchQuery.toLowerCase()) ??
                              false)
                          .toList(),
                  listType: ListType.ShopList,
                  onPressed: (_shop) {
                    Get.toNamed(
                      Routes.SHOP_DETAILS,
                      arguments: {
                        'shop': _shop,
                        "deal_type": controller.deal_type.value
                      },
                    );
                  },
                ),
              ),
            ),
            // SliverVisibility(
            //   visible: controller.subMenuLoading.value ? true : false,
            //   sliver: PaddingWrapper(
            //     isSliverItem: true,
            //     child: Center(
            //       child: Text("No Deals Found"),
            //     ),
            //   ),
            // ),
            SliverVisibility(
              visible: !controller.subMenuLoading.value
                  ? controller.listType.value == ListType.ShopList &&
                      controller.allNerbyShops.isEmpty
                  : false,
              sliver: PaddingWrapper(
                isSliverItem: true,
                child: controller.allShopsByCategory.isEmpty
                    ? SliverToBoxAdapter(
                        child: Center(
                          child: GestureDetector(
                            child: Text("Coming soon".tr),
                            onTap: () {},
                          ),
                        ),
                      )
                    : GridList(
                        shopItems: controller.searchQuery.isEmpty
                            ? controller.allShopsByCategory
                            : controller.allShopsByCategory
                                .where((p0) =>
                                    p0.name?.toLowerCase().contains(
                                        controller.searchQuery.toLowerCase()) ??
                                    false)
                                .toList(),
                        listType: ListType.ShopList,
                        onPressed: (_shop) {
                          Get.toNamed(
                            Routes.SHOP_DETAILS,
                            arguments: {
                              'shop': _shop,
                              'deal_type': ProductDealType.GREENDEALS,
                            },
                          );
                        },
                      ),
              ),
            ),
            SliverVisibility(
              visible: !controller.subMenuLoading.value
                  ? controller.listType.value == ListType.MagazineList
                  : false,
              sliver: PaddingWrapper(
                isSliverItem: true,
                child: GridList(
                  magazineItems: controller.searchQuery.isEmpty
                      ? controller.allOfferMagazines
                      : controller.allOfferMagazines
                          .where((p0) =>
                              p0.title?.toLowerCase().contains(
                                  controller.searchQuery.toLowerCase()) ??
                              false)
                          .toList(),
                  listType: ListType.MagazineList,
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
            ),
            SliverVisibility(
              visible: !controller.subMenuLoading.value
                  ? controller.listType.value == ListType.ProductList
                  : false,
              sliver: PaddingWrapper(
                isSliverItem: true,
                child: GridList(
                  productItems: controller.searchQuery.isEmpty
                      ? controller.allHotDealProducts
                      : controller.allHotDealProducts
                          .where((p0) =>
                              p0.name?.toLowerCase().contains(
                                  controller.searchQuery.toLowerCase()) ??
                              false)
                          .toList(),
                  listType: ListType.ProductList,
                  onPressed: (_product) {
                    Get.toNamed(
                      Routes.PRODUCT_DETAILS,
                      arguments: {
                        'product': _product,
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
