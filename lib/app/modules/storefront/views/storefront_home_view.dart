import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../models/storefront/storefront_config.dart';
import '../../../routes/app_pages.dart';
import '../../utils/responsive.dart';
import '../../utils/share_util.dart';
import '../bindings/storefront_binding.dart';
import '../navigation/storefront_action_handler.dart';
import '../renderer/storefront_renderer.dart';
import '../state/store_context.dart';
import '../theme/store_theme_builder.dart';
import 'storefront_unavailable_view.dart';

class StorefrontHomeView extends StatelessWidget {
  const StorefrontHomeView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final StoreContext storeContext = currentStoreContext();
    // Read from the OUTER ambient theme (the app's own light/dark setting)
    // before the merchant's Theme override below replaces it for this
    // subtree - and calling Theme.of(context) here registers a real
    // dependency, so a dark-mode toggle (Get.changeThemeMode) reliably
    // rebuilds this whole view instead of leaving a stale palette applied.
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      if (storeContext.status.value != StoreStatus.active) {
        return Scaffold(body: StorefrontUnavailableView(storeContext: storeContext));
      }

      final StorefrontConfig config = storeContext.config.value!;
      final ThemeData theme = StoreThemeBuilder.build(config.theme, isDark: isDark);

      return Theme(
        data: theme,
        child: Builder(
          builder: (BuildContext context) => Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (config.branding.logoUrl.isNotEmpty) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: CachedNetworkImage(
                      imageUrl: config.branding.logoUrl,
                      width: 28,
                      height: 28,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => const SizedBox(width: 28, height: 28),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Flexible(
                  child: Text(
                    config.branding.storeName.isNotEmpty
                        ? config.branding.storeName
                        : (storeContext.shop.value?.name ?? '').tr,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: [
              ShareIconButton(
                url: ShareUtil.storeLink(storeContext.shop.value!.id!),
                text: config.branding.storeName.isNotEmpty
                    ? config.branding.storeName
                    : storeContext.shop.value?.name,
              ),
              IconButton(
                tooltip: 'Account'.tr,
                icon: const Icon(Icons.person_outline),
                // Account management/order history is unified under the
                // marketplace's own My Profile page - EnsureAuthenticated
                // middleware handles the login redirect if signed out.
                onPressed: () => Get.toNamed(Routes.MY_PROFILE),
              ),
              IconButton(
                icon: const Icon(Icons.shopping_bag_outlined),
                onPressed: () => Get.toNamed(
                  Routes.STORE_CART.replaceFirst(':storeCode', storeContext.storeCode),
                ),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: storeContext.retry,
            child: MaxWidthBox(
              child: ListView(
                children: [
                  if (config.navigation.isNotEmpty) _buildNavRow(context, storeContext, config),
                  if (config.branding.tagline.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Text(
                        config.branding.tagline,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  for (final section in config.visibleHomepage)
                    StorefrontRenderer.buildSection(
                      storeContext.shop.value!.id!,
                      storeContext.shop.value!,
                      section,
                    ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          ),
        ),
      );
    });
  }

  Widget _buildNavRow(BuildContext context, StoreContext storeContext, StorefrontConfig config) {
    final List<NavigationItem> items = List<NavigationItem>.of(config.navigation)
      ..sort((NavigationItem a, NavigationItem b) => a.order.compareTo(b.order));
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final NavigationItem item = items[index];
          return TextButton(
            onPressed: () => StorefrontActionHandler.handle(
              storeContext.shop.value!.id!,
              '${item.type}:${item.referenceId}',
            ),
            child: Text(item.label),
          );
        },
      ),
    );
  }
}
