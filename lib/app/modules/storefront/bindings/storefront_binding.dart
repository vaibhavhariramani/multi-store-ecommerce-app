import 'package:get/get.dart';

import '../state/store_context.dart';

/// Shared by every `/store/:storeCode/...` route AND `/shop-details/:shopId`
/// (the marketplace's deep link into the same storefront experience) - ties
/// one `StoreContext` to whichever path segment resolved (tagged singleton)
/// so a visitor moving between a store's own sub-pages reuses the same
/// resolved shop/config - one storefront config load per visit, not one per
/// page.
class StorefrontBinding extends Bindings {
  @override
  void dependencies() {
    final String code = _resolveCode();
    if (!Get.isRegistered<StoreContext>(tag: code)) {
      Get.lazyPut<StoreContext>(() => StoreContext(code), tag: code);
    }
  }
}

String _resolveCode() => Get.parameters['storeCode'] ?? Get.parameters['shopId'] ?? '';

/// Convenience accessor used by every storefront screen/controller.
StoreContext currentStoreContext() {
  return Get.find<StoreContext>(tag: _resolveCode());
}
