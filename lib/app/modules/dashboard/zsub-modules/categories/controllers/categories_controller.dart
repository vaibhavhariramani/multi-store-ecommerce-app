import 'package:get/get.dart';
import 'package:multi_store_ecommerce_app/models/ShopCategory.dart';
import 'package:multi_store_ecommerce_app/services/data_service.dart';

class CategoriesController extends GetxController {
  final DataService _dataService = DataService.to;

  final RxList<ShopCategory> categories = RxList<ShopCategory>();
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    _fetchCategories();
    super.onInit();
  }

  Future<void> _fetchCategories({bool forceRefresh = false}) async {
    isLoading(true);
    final List<ShopCategory?> result =
        await _dataService.getAllShopCategories(forceRefresh: forceRefresh);
    categories.assignAll(result.whereType<ShopCategory>());
    isLoading(false);
  }

  Future<void> refreshData() => _fetchCategories(forceRefresh: true);
}
