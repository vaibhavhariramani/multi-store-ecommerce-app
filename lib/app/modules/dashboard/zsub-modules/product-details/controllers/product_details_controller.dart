import 'package:get/get.dart';

import '../../../../../../models/Product.dart';
import '../../../../../../services/user_service.dart';

class ProductDetailsController extends GetxController {
  final Rx<Product?> selectedProduct = Rx<Product?>(null);
  final RxDouble savings = 0.0.obs;
  // final RxString currencySymbol = "".obs;
  final RxString formattedprice = "".obs;
  final RxString formatteddiscount = "".obs;
  final RxString formattedsaved = "".obs;
  @override
  void onInit() {
    if (Get.arguments != null) {
      selectedProduct(Get.arguments['product']);
      double? x = selectedProduct.value?.price;
      double? y = 100;
      savings(x! - y);
      formattedprice(UserService.to.getCurrency(
          currencytype: selectedProduct.value?.currency_type ?? "",
          value: selectedProduct.value?.price ?? 0.0));
      formatteddiscount(UserService.to.getCurrency(
          currencytype: selectedProduct.value?.currency_type ?? "",
          value: selectedProduct.value?.discount ?? 0.0));
      formattedsaved(UserService.to.getCurrency(
          currencytype: selectedProduct.value?.currency_type ?? "",
          value: ((selectedProduct.value!.price ?? 0.0) -
              (selectedProduct.value!.discount ??
                      selectedProduct.value!.price ??
                      0.0)
                  .toDouble())));
    }
    super.onInit();
  }
}
