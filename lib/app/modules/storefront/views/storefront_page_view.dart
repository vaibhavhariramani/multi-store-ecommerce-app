import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../models/storefront/storefront_config.dart';
import '../bindings/storefront_binding.dart';
import '../state/store_context.dart';
import '../theme/store_theme_builder.dart';
import 'storefront_unavailable_view.dart';

/// Renders one `CustomPage`'s content - a fixed set of 3 block types
/// (heading/paragraph/image), never arbitrary HTML/markup.
class StorefrontPageView extends StatelessWidget {
  const StorefrontPageView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final StoreContext storeContext = currentStoreContext();
    final String slug = Get.parameters['slug'] ?? '';
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      if (storeContext.status.value != StoreStatus.active) {
        return Scaffold(body: StorefrontUnavailableView(storeContext: storeContext));
      }
      final ThemeData theme =
          StoreThemeBuilder.build(storeContext.config.value!.theme, isDark: isDark);

      final CustomPage? page = storeContext.config.value!.pages
          .cast<CustomPage?>()
          .firstWhere((CustomPage? p) => p?.slug == slug, orElse: () => null);

      return Theme(
        data: theme,
        // Builder gives a fresh context inside this Theme - _buildBlock's
        // Theme.of(context) calls otherwise resolve to the app's own
        // ambient theme instead of this merchant's.
        child: Builder(
          builder: (BuildContext context) => Scaffold(
            appBar: AppBar(title: Text(page?.title ?? '')),
            body: page == null
                ? Center(child: Text('Page not found'.tr))
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children:
                        page.content.map((PageBlock block) => _buildBlock(context, block)).toList(),
                  ),
          ),
        ),
      );
    });
  }

  Widget _buildBlock(BuildContext context, PageBlock block) {
    switch (block.type) {
      case 'heading':
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(block.value, style: Theme.of(context).textTheme.headlineSmall),
        );
      case 'image':
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CachedNetworkImage(imageUrl: block.value, fit: BoxFit.cover),
          ),
        );
      case 'paragraph':
      default:
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(block.value, style: Theme.of(context).textTheme.bodyMedium),
        );
    }
  }
}
