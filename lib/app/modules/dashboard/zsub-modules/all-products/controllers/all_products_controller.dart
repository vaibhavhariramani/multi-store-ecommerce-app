import 'package:get/get.dart';
import 'package:vds_ecom/models/Product.dart';
import 'package:vds_ecom/models/ShopCategory.dart';
import 'package:vds_ecom/services/data_service.dart';

enum ProductSortOption { recent, priceLowToHigh, priceHighToLow }

class AllProductsController extends GetxController {
  final DataService _dataService = DataService.to;

  final RxList<Product> allProducts = RxList<Product>();
  final RxList<ShopCategory> categories = RxList<ShopCategory>();
  final RxBool isLoading = true.obs;

  final RxString searchQuery = ''.obs;
  final RxString selectedCategory = ''.obs; // '' means "All"
  final Rx<ProductSortOption> sortOption = ProductSortOption.recent.obs;

  List<Product> get filteredProducts {
    Iterable<Product> result = allProducts;

    if (selectedCategory.value.isNotEmpty) {
      result = result.where(
        (Product p) => (p.category ?? '') == selectedCategory.value,
      );
    }

    final String query = searchQuery.value.trim().toLowerCase();
    if (query.isNotEmpty) {
      result = result.where(
        (Product p) => (p.name ?? '').toLowerCase().contains(query),
      );
    }

    final List<Product> list = result.toList();
    switch (sortOption.value) {
      case ProductSortOption.priceLowToHigh:
        list.sort((a, b) =>
            (a.discount ?? a.price ?? 0).compareTo(b.discount ?? b.price ?? 0));
        break;
      case ProductSortOption.priceHighToLow:
        list.sort((a, b) =>
            (b.discount ?? b.price ?? 0).compareTo(a.discount ?? a.price ?? 0));
        break;
      case ProductSortOption.recent:
        list.sort((a, b) {
          final DateTime? aDate = a.created_on;
          final DateTime? bDate = b.created_on;
          if (aDate == null && bDate == null) return 0;
          if (aDate == null) return 1;
          if (bDate == null) return -1;
          return bDate.compareTo(aDate);
        });
        break;
    }
    return list;
  }

  @override
  void onInit() {
    final dynamic args = Get.arguments;
    if (args is Map && args['category'] is String) {
      selectedCategory.value = args['category'] as String;
    }
    _fetchAll();
    super.onInit();
  }

  Future<void> _fetchAll({bool forceRefresh = false}) async {
    isLoading(true);
    final List<dynamic> results = await Future.wait([
      _dataService.getAllProducts(forceRefresh: forceRefresh),
      _dataService.getAllShopCategories(forceRefresh: forceRefresh),
    ]);
    allProducts.assignAll(
      (results[0] as List<Product?>).whereType<Product>(),
    );
    categories.assignAll(
      (results[1] as List<ShopCategory?>).whereType<ShopCategory>(),
    );
    isLoading(false);
  }

  Future<void> refreshData() => _fetchAll(forceRefresh: true);

  void setCategory(String category) => selectedCategory.value = category;

  void setSearch(String query) => searchQuery.value = query;

  void setSort(ProductSortOption option) => sortOption.value = option;
}
