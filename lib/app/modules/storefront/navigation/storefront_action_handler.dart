import 'package:get/get.dart';

import '../../../routes/app_pages.dart';

/// Maps a section's free-text `buttonAction` (Hero/PromotionalBanner/
/// ImageText) to a known, store-scoped route. Never calls `Get.toNamed`
/// with a Firebase-supplied string directly - only a small set of
/// recognized `type:value` prefixes navigate anywhere at all; anything else
/// is a silent no-op, per the "never execute arbitrary route strings"
/// requirement.
///
/// Convention (colon-separated, matching `NavigationItem.type`'s
/// vocabulary since the Admin App doesn't otherwise define one for this
/// plain-text field): `home`, `products`, `category:<id>`, `page:<slug>`,
/// `external:<url>`.
class StorefrontActionHandler {
  StorefrontActionHandler._();

  static void handle(String shopId, String action) {
    if (action.isEmpty) return;
    final int colonIndex = action.indexOf(':');
    final String type = colonIndex == -1 ? action : action.substring(0, colonIndex);
    final String value = colonIndex == -1 ? '' : action.substring(colonIndex + 1);

    switch (type) {
      case 'home':
        Get.toNamed(Routes.STORE_HOME.replaceFirst(':storeCode', shopId));
        return;
      case 'products':
        Get.toNamed(Routes.STORE_PRODUCTS.replaceFirst(':storeCode', shopId));
        return;
      case 'category':
        if (value.isEmpty) return;
        Get.toNamed(
          Routes.STORE_CATEGORY
              .replaceFirst(':storeCode', shopId)
              .replaceFirst(':categoryId', value),
        );
        return;
      case 'page':
        if (value.isEmpty) return;
        Get.toNamed(
          Routes.STORE_PAGE.replaceFirst(':storeCode', shopId).replaceFirst(':slug', value),
        );
        return;
      case 'external':
        if (value.isEmpty) return;
        Get.toNamed(Routes.WEBVIEW, arguments: {'title': '', 'url': value});
        return;
      default:
        // Unrecognized action - ignored rather than guessed at.
        Get.log('StorefrontActionHandler: ignoring unrecognized action "$action"');
        return;
    }
  }
}
