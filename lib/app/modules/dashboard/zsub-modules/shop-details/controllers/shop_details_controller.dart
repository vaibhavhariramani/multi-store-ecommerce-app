import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../../../models/Product.dart';
import '../../../../../../models/ProductDealType.dart';
import '../../../../../../models/Shop.dart';
import '../../../../../../services/data_service.dart';
import '../../../../../../services/user_service.dart';

class ShopDetailsController extends GetxController {
  final UserService _userService = UserService.to;

  final Rx<Shop?> selectedShop = Rx<Shop?>(null);

  final Rx<ProductDealType?> deal_type = ProductDealType.GREENDEALS.obs;

  final RxList<Product> shopProducts = RxList<Product>();

  final RxBool isProductsLoading = false.obs;

  static final DataService _dataService = DataService.to;

  RxBool get isFavoriteShop =>
      _dataService.isShopFavorite(shopId: selectedShop.value!.id!);

  @override
  void onInit() {
    isProductsLoading(true);
    print("Shop Details Info Page trigrred");
    print(Get.arguments['shop']);
    if (Get.arguments != null) {
      selectedShop(Get.arguments['shop']);
      deal_type(Get.arguments['deal_type']);
      Get.log(selectedShop.value!.url.toString());
      WidgetsBinding.instance?.addPostFrameCallback((_) async {
        if (selectedShop.value != null) {
          await _getShopProducts();
        }
      });
    }
    super.onInit();
  }

  Future<void> _getShopProducts() async {
    print(1313);
    await _dataService
        .getProductsByShopID(
      shopId: selectedShop.value!.id!,
    )
        .then((List<Product> _response) {
      shopProducts.clear();
      shopProducts.addAll(_response);
      isProductsLoading(false);
    });
  }
}
