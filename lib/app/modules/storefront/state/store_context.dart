import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../models/Shop.dart';
import '../../../../models/storefront/storefront_config.dart';
import '../services/store_resolver.dart';
import '../services/storefront_repository.dart';
import '../theme/store_theme_builder.dart';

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
  final Rx<ThemeData?> lightTheme = Rx<ThemeData?>(null);
  final Rx<ThemeData?> darkTheme = Rx<ThemeData?>(null);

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

    final Shop? loadedShop = await _repository.loadShop(shopId);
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
        await _repository.loadPublishedConfig(shopId) ?? _repository.buildDefaultConfig();
    config(loadedConfig);

    lightTheme(StoreThemeBuilder.build(loadedConfig.theme, brightness: Brightness.light));
    darkTheme(StoreThemeBuilder.build(loadedConfig.theme, brightness: Brightness.dark));

    status(StoreStatus.active);
  }

  Future<void> retry() => _load();
}
