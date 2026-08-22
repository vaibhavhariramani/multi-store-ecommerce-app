import 'package:get/get.dart';

import '../../../../../../models/Product.dart';
import '../../../../../../services/user_service.dart';
import '../../../../cart/controllers/cart_controller.dart';

class ProductDetailsController extends GetxController {
  final Rx<Product?> selectedProduct = Rx<Product?>(null);
  final RxInt quantity = 1.obs;

  final CartController _cartController = CartController.to;

  bool get onSale => selectedProduct.value?.discount != null;

  String get formattedPrice => UserService.to.getCurrency(
        currencytype: selectedProduct.value?.currency_type ?? "",
        value: selectedProduct.value?.price ?? 0.0,
      );

  String get formattedDiscount => UserService.to.getCurrency(
        currencytype: selectedProduct.value?.currency_type ?? "",
        value: selectedProduct.value?.discount ?? 0.0,
      );

  String get formattedSaved => UserService.to.getCurrency(
        currencytype: selectedProduct.value?.currency_type ?? "",
        value: (selectedProduct.value?.price ?? 0.0) -
            (selectedProduct.value?.discount ?? selectedProduct.value?.price ?? 0.0),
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
