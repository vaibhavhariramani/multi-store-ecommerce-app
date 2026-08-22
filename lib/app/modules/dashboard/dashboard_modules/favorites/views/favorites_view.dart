import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';
import 'package:vds_ecom/app/modules/utils/responsive.dart';
import 'package:vds_ecom/app/modules/utils/wrapper_files/scroll_wrapper.dart';
import 'package:vds_ecom/app/routes/app_pages.dart';
import 'package:vds_ecom/models/Shop.dart';
import 'package:vds_ecom/services/user_service.dart';
import 'package:vds_ecom/widgets/custom_appbar.dart';
import 'package:vds_ecom/widgets/components/cards/favorite_card.dart';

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
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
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
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              IconlyLight.heart,
              size: 72,
              color: Theme.of(context).disabledColor,
            ),
            const SizedBox(height: 16),
            Text(
              'No shops or products in your favorites'.tr,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'Tap the heart icon on a shop to save it here'.tr,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Get.toNamed(Routes.PRODUCTS),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text('Browse Products'.tr),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignInPrompt(BuildContext context) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              IconlyLight.heart,
              size: 72,
              color: Theme.of(context).disabledColor,
            ),
            const SizedBox(height: 16),
            Text(
              'Sign in to see your favorites'.tr,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Get.toNamed(Routes.AUTH_THEN(Get.currentRoute)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text('Login / Register'.tr),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
