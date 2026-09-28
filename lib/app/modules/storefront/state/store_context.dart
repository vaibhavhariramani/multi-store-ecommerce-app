import 'package:get/get.dart';

import '../../../../models/Shop.dart';
import '../../../../models/storefront/storefront_config.dart';
import '../services/store_resolver.dart';
import '../services/storefront_repository.dart';

enum StoreStatus { loading, active, suspended, notFound }

/// One `StoreContext` per storeCode (see StorefrontBinding), reused by every
/// screen under `/store/:storeCode/...` so resolving the store and loading
/// its published config happens exactly once per visit, not once per
/// section/widget.
class StoreContext extends GetxController {
  StoreContext(this.storeCode);

  final String storeCode;

  final Rx<StoreStatus> status = StoreStatus.loading.obs;
  final Rx<Shop?> shop = Rx<Shop?>(null);
  final Rx<StorefrontConfig?> config = Rx<StorefrontConfig?>(null);

  final StoreResolver _resolver = StoreResolver();
  final StorefrontRepository _repository = StorefrontRepository();

  @override
  void onInit() {
    _load();
    super.onInit();
  }

  Future<void> _load() async {
    status(StoreStatus.loading);

    final String? shopId = await _resolver.resolveStoreCode(storeCode);
    if (shopId == null) {
      status(StoreStatus.notFound);
      return;
    }

    // Both only depend on shopId, not on each other's result, so fetching
    // them one after the other was paying for two sequential Firestore
    // round trips where one round trip's worth of latency would do -
    // exactly the kind of wait a visitor notices as "the store is slow".
    final List<dynamic> results = await Future.wait([
      _repository.loadShop(shopId),
      _repository.loadPublishedConfig(shopId),
    ]);
    final Shop? loadedShop = results[0] as Shop?;
    if (loadedShop == null) {
      status(StoreStatus.notFound);
      return;
    }
    shop(loadedShop);

    if (!loadedShop.isActive) {
      status(StoreStatus.suspended);
      return;
    }

    final StorefrontConfig loadedConfig =
        (results[1] as StorefrontConfig?) ?? _repository.buildDefaultConfig();
    config(loadedConfig);

    status(StoreStatus.active);
  }

  Future<void> retry() => _load();
}
