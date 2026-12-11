import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/responsive.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/shimmer_files/shimmer_helper.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/wrapper_files/scroll_wrapper.dart';
import 'package:multi_store_ecommerce_app/app/routes/app_pages.dart';
import 'package:multi_store_ecommerce_app/models/Shop.dart';
import 'package:multi_store_ecommerce_app/services/user_service.dart';
import 'package:multi_store_ecommerce_app/widgets/custom_appbar.dart';
import 'package:multi_store_ecommerce_app/widgets/components/cards/favorite_card.dart';
import 'package:multi_store_ecommerce_app/widgets/components/states/empty_state.dart';

import '../controllers/favorites_controller.dart';

class FavoritesView extends GetView<FavoritesController> {
  const FavoritesView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ScrollWrapper(
        appBar: const CustomAppBar(currentPage: Routes.FAVORITES, title: 'Favorites'),
        onRefresh: controller.refreshData,
        slivers: [
          if (!UserService.to.isLoggedIn)
            _buildSignInPrompt(context)
          else if (controller.isLoading.value)
            SliverMaxWidthBox(
              sliver: SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                sliver: ShimmerHelper.buildListShimmer(
                  sliverItem: true,
                  item_count: 5,
                  item_height: 84,
                ),
              ),
            )
          else if (controller.favoriteShops.isEmpty)
            _buildEmptyState(context)
          else
            SliverMaxWidthBox(
              sliver: SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                sliver: SliverList.separated(
                  itemCount: controller.favoriteShops.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (BuildContext context, int index) {
                    final Shop shop = controller.favoriteShops[index];
                    return FavoriteCard(shopItem: shop);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: AppEmptyState(
        icon: IconlyLight.heart,
        title: 'Nothing saved yet',
        message: 'Tap the heart icon on a shop to save it here.',
        actionLabel: 'Browse Products',
        onAction: () => Get.toNamed(Routes.PRODUCTS),
      ),
    );
  }

  Widget _buildSignInPrompt(BuildContext context) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: AppEmptyState(
        icon: IconlyLight.heart,
        title: 'Sign in to see your favorites',
        actionLabel: 'Login / Register',
        onAction: () => Get.toNamed(Routes.AUTH_THEN(Get.currentRoute)),
      ),
    );
  }
}
