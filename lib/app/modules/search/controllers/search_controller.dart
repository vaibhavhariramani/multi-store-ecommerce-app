import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../../models/Product.dart';
import '../../../../models/Shop.dart';
import '../../../../services/data_service.dart';
import '../search_matcher.dart';

/// Combined store + product search - both come from the same lists Home
/// and All-Products already fetch (via DataService's session cache, see
/// getAllProducts/getAllNerbyShops), filtered client-side by name. There is
/// no dedicated search backend/index, so this deliberately doesn't pretend
/// to be anything more than "search over what's already loaded" - the same
/// honesty constraint the rest of this app follows (no fabricated
/// trending/popularity signals).
class AppSearchController extends GetxController {
  final DataService _dataService = DataService.to;
  final TextEditingController textController = TextEditingController();

  final RxString query = ''.obs;
  final RxBool isSearching = false.obs;
  final RxList<Shop> shopResults = RxList<Shop>();
  final RxList<Product> productResults = RxList<Product>();
  final RxList<String> recentSearches = RxList<String>();

  static const String _recentKey = 'recent_searches';
  static const int _maxRecent = 8;

  Timer? _debounce;

  @override
  void onInit() {
    final List<dynamic>? stored = GetStorage().read<List>(_recentKey);
    if (stored != null) recentSearches.assignAll(stored.cast<String>());
    super.onInit();
  }

  void onQueryChanged(String value) {
    query.value = value;
    _debounce?.cancel();
    if (value.trim().isEmpty) {
      shopResults.clear();
      productResults.clear();
      isSearching(false);
      return;
    }
    isSearching(true);
    _debounce = Timer(const Duration(milliseconds: 350), () => _runSearch(value.trim()));
  }

  Future<void> _runSearch(String term) async {
    final List<dynamic> results = await Future.wait([
      _dataService.getAllProducts(),
      _dataService.getAllNerbyShops(),
    ]);
    // The query may have changed again while these awaited - drop a stale
    // response rather than flashing outdated results.
    if (query.value.trim() != term) return;

    productResults.assignAll(
      SearchMatcher.rank<Product>(
        (results[0] as List<Product?>).whereType<Product>(),
        term,
        name: (Product p) => p.name,
        extra: (Product p) => <String?>[p.category, p.productDescription],
      ),
    );
    shopResults.assignAll(
      SearchMatcher.rank<Shop>(
        (results[1] as List<Shop?>).whereType<Shop>(),
        term,
        name: (Shop s) => s.name,
        extra: (Shop s) => <String?>[s.about, s.city, s.phy_address],
      ),
    );
    isSearching(false);
    _rememberSearch(term);
  }

  void _rememberSearch(String term) {
    recentSearches.remove(term);
    recentSearches.insert(0, term);
    if (recentSearches.length > _maxRecent) {
      recentSearches.removeRange(_maxRecent, recentSearches.length);
    }
    GetStorage().write(_recentKey, recentSearches.toList());
  }

  void selectRecent(String term) {
    textController.text = term;
    textController.selection = TextSelection.collapsed(offset: term.length);
    onQueryChanged(term);
  }

  void clearQuery() {
    textController.clear();
    onQueryChanged('');
  }

  void clearRecentSearches() {
    recentSearches.clear();
    GetStorage().remove(_recentKey);
  }

  @override
  void onClose() {
    _debounce?.cancel();
    textController.dispose();
    super.onClose();
  }
}
