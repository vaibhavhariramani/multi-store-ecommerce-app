import 'package:get/get.dart';
import 'package:multi_store_ecommerce_app/app/modules/search/search_matcher.dart';
import 'package:multi_store_ecommerce_app/models/ShopCategory.dart';
import 'package:multi_store_ecommerce_app/services/data_service.dart';

/// Categories sorted A-Z, with blank names dropped, then narrowed by
/// [query] (word-by-word, best match first). Pure so it can be unit tested.
List<ShopCategory> visibleCategories(Iterable<ShopCategory> all, String query) {
  final List<ShopCategory> named = all
      .where((ShopCategory c) => (c.category_name ?? '').trim().isNotEmpty)
      .toList()
    ..sort((ShopCategory a, ShopCategory b) =>
        a.category_name!.toLowerCase().compareTo(b.category_name!.toLowerCase()));
  if (query.trim().isEmpty) return named;
  return SearchMatcher.rank<ShopCategory>(
    named,
    query,
    name: (ShopCategory c) => c.category_name,
  );
}

class CategoriesController extends GetxController {
  final DataService _dataService = DataService.to;

  final RxList<ShopCategory> categories = RxList<ShopCategory>();
  final RxString filter = ''.obs;
  final RxBool isLoading = true.obs;

  /// What the grid shows: [categories] after sorting and the filter box.
  List<ShopCategory> get visible => visibleCategories(categories, filter.value);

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
