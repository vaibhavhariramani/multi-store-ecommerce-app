import 'package:get/get.dart';

import '../../../../../../models/Product.dart';
import '../../../../../../models/Shop.dart';
import '../../../../../../services/data_service.dart';
import '../../../../../../services/user_service.dart';
import '../../../../cart/controllers/cart_controller.dart';

class ProductDetailsController extends GetxController {
  final Rx<Product?> selectedProduct = Rx<Product?>(null);
  final Rx<Shop?> productShop = Rx<Shop?>(null);
  final RxInt quantity = 1.obs;

  final CartController _cartController = CartController.to;

  /// Strikethrough reference price - the merchant's `mrp`, only when it's
  /// actually higher than what's charged (`price`).
  double? get _strikePrice {
    final double? mrp = selectedProduct.value?.mrp;
    final double price = selectedProduct.value?.price ?? 0.0;
    if (mrp == null || mrp <= price) return null;
    return mrp;
  }

  bool get onSale => _strikePrice != null;

  /// The struck-through MRP - used by the view as the "before" price.
  String get formattedPrice => UserService.to.getCurrency(
        currencytype: selectedProduct.value?.currency_type ?? "",
        value: _strikePrice ?? selectedProduct.value?.price ?? 0.0,
      );

  /// The real, currently-charged price - bold/highlighted in the view.
  String get formattedDiscount => UserService.to.getCurrency(
        currencytype: selectedProduct.value?.currency_type ?? "",
        value: selectedProduct.value?.price ?? 0.0,
      );

  String get formattedSaved => UserService.to.getCurrency(
        currencytype: selectedProduct.value?.currency_type ?? "",
        value: (_strikePrice ?? 0.0) - (selectedProduct.value?.price ?? 0.0),
      );

  int get quantityInCart {
    final String? id = selectedProduct.value?.id ?? selectedProduct.value?.barcode;
    if (id == null) return 0;
    return _cartController.quantityInCart(id);
  }

  @override
  void onInit() {
    if (Get.arguments != null) {
      selectedProduct(Get.arguments['product']);
    }
    final String? shopId = selectedProduct.value?.shop_id;
    if (shopId != null && shopId.isNotEmpty) {
      DataService.to.getShopById(shopId).then(productShop.call);
    }
    super.onInit();
  }

  void increment() => quantity.value++;

  void decrement() {
    if (quantity.value > 1) quantity.value--;
  }

  void addToCart() {
    if (selectedProduct.value == null) return;
    _cartController.addToCart(selectedProduct.value!, quantity: quantity.value);
    quantity.value = 1;
  }
}
