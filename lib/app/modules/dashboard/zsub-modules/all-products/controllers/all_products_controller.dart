import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:multi_store_ecommerce_app/models/Product.dart';
import 'package:multi_store_ecommerce_app/models/ShopCategory.dart';
import 'package:multi_store_ecommerce_app/services/data_service.dart';

enum ProductSortOption { recent, priceLowToHigh, priceHighToLow }

class AllProductsController extends GetxController {
  final DataService _dataService = DataService.to;

  final RxList<Product> allProducts = RxList<Product>();
  final RxList<ShopCategory> categories = RxList<ShopCategory>();
  final RxBool isLoading = true.obs;

  final RxString searchQuery = ''.obs;
  final RxString selectedCategory = ''.obs; // '' means "All"
  final Rx<ProductSortOption> sortOption = ProductSortOption.recent.obs;

  /// null = no price filter applied. Only price is offered as a filter
  /// dimension beyond category - the Product model has no brand/rating/size
  /// fields to filter on honestly.
  final Rx<RangeValues?> priceRange = Rx<RangeValues?>(null);

  bool get hasActiveFilter => priceRange.value != null;

  /// Upper bound for the price filter slider - the highest effective price
  /// (discount price if on sale, else list price) across all loaded
  /// products, so the slider always spans the real data.
  double get maxAvailablePrice {
    if (allProducts.isEmpty) return 0;
    return allProducts
        .map((Product p) => p.discount ?? p.price ?? 0)
        .reduce((double a, double b) => a > b ? a : b);
  }

  List<Product> get filteredProducts {
    Iterable<Product> result = allProducts;

    if (selectedCategory.value.isNotEmpty) {
      result = result.where(
        (Product p) => (p.category ?? '') == selectedCategory.value,
      );
    }

    final RangeValues? range = priceRange.value;
    if (range != null) {
      result = result.where((Product p) {
        final double price = p.discount ?? p.price ?? 0;
        return price >= range.start && price <= range.end;
      });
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

  void setPriceRange(RangeValues? range) => priceRange.value = range;

  void clearFilters() => priceRange.value = null;
}
