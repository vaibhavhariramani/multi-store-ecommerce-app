import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';

import '../../../../models/Product.dart';
import '../../../../themes/app_theme.dart';
import '../../../routes/app_pages.dart';
import '../bindings/storefront_binding.dart';
import '../services/storefront_products_service.dart';
import '../state/store_context.dart';
import '../theme/store_theme_builder.dart';
import '../../../../widgets/components/cards/product_card.dart';
import '../../utils/responsive.dart';
import 'storefront_unavailable_view.dart';

enum _SortOption { recent, priceLowToHigh, priceHighToLow }

/// This store's own product catalog, filterable/sortable client-side over
/// a single shop-scoped fetch (never the platform-wide `Products`
/// collection the marketplace's AllProductsView reads).
class StorefrontProductsView extends StatefulWidget {
  const StorefrontProductsView({Key? key}) : super(key: key);

  @override
  State<StorefrontProductsView> createState() => _StorefrontProductsViewState();
}

class _StorefrontProductsViewState extends State<StorefrontProductsView> {
  final StorefrontProductsService _service = StorefrontProductsService();
  List<Product> _allProducts = [];
  bool _loading = true;
  String _search = '';
  _SortOption _sort = _SortOption.recent;

  StoreContext get _storeContext => currentStoreContext();

  @override
  void initState() {
    super.initState();
    ever(_storeContext.status, (StoreStatus status) {
      if (status == StoreStatus.active) _fetchProducts();
    });
    if (_storeContext.status.value == StoreStatus.active) _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    final String shopId = _storeContext.shop.value!.id!;
    final List<Product> products = await _service.getByShopId(shopId);
    if (!mounted) return;
    setState(() {
      _allProducts = products;
      _loading = false;
    });
  }

  List<Product> get _filtered {
    List<Product> result = _allProducts;
    if (_search.isNotEmpty) {
      final String query = _search.toLowerCase();
      result = result.where((Product p) => (p.name ?? '').toLowerCase().contains(query)).toList();
    }
    result = List<Product>.of(result);
    switch (_sort) {
      case _SortOption.priceLowToHigh:
        result.sort((a, b) => (a.price ?? 0).compareTo(b.price ?? 0));
        break;
      case _SortOption.priceHighToLow:
        result.sort((a, b) => (b.price ?? 0).compareTo(a.price ?? 0));
        break;
      case _SortOption.recent:
        break;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Obx(() {
      if (_storeContext.status.value != StoreStatus.active) {
        return Scaffold(body: StorefrontUnavailableView(storeContext: _storeContext));
      }
      final ThemeData theme =
          StoreThemeBuilder.build(_storeContext.config.value!.theme, isDark: isDark);

      return Theme(
        data: theme,
        child: Builder(
          builder: (BuildContext context) => Scaffold(
          appBar: AppBar(title: Text('Products'.tr)),
          body: _loading
              ? const Center(child: CircularProgressIndicator())
              : MaxWidthBox(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: TextField(
                        onChanged: (String value) => setState(() => _search = value),
                        decoration: InputDecoration(
                          hintText: 'Search products...'.tr,
                          prefixIcon: const Icon(IconlyLight.search),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text('Sort by'.tr, style: Theme.of(context).textTheme.bodySmall),
                          const SizedBox(width: 8),
                          DropdownButton<_SortOption>(
                            value: _sort,
                            underline: const SizedBox.shrink(),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            items: [
                              DropdownMenuItem(
                                value: _SortOption.recent,
                                child: Text('Recent'.tr),
                              ),
                              DropdownMenuItem(
                                value: _SortOption.priceLowToHigh,
                                child: Text('Price: Low to High'.tr),
                              ),
                              DropdownMenuItem(
                                value: _SortOption.priceHighToLow,
                                child: Text('Price: High to Low'.tr),
                              ),
                            ],
                            onChanged: (_SortOption? option) {
                              if (option != null) setState(() => _sort = option);
                            },
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _filtered.isEmpty
                          ? Center(
                              child: Text(
                                'No products found'.tr,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                              itemCount: _filtered.length,
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: Responsive.value(context, mobile: 2, tablet: 3, desktop: 4),
                                crossAxisSpacing: AppSpacing.sm,
                                mainAxisSpacing: AppSpacing.sm,
                                childAspectRatio: Responsive.isMobile(context) ? 0.68 : 0.74,
                              ),
                              itemBuilder: (BuildContext context, int index) {
                                return ProductCard(
                                  productItem: _filtered[index],
                                  onPressed: (Product product) => Get.toNamed(
                                    Routes.STORE_PRODUCT_DETAILS
                                        .replaceFirst(':storeCode', _storeContext.storeCode)
                                        .replaceFirst(':productId', product.id ?? product.barcode ?? ''),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
          ),
        ),
      );
    });
  }
}
