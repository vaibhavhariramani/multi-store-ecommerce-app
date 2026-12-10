import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../models/Product.dart';
import '../../../../themes/app_theme.dart';
import '../../../routes/app_pages.dart';
import '../../../../widgets/components/cards/product_card.dart';
import '../../utils/responsive.dart';
import '../bindings/storefront_binding.dart';
import '../state/store_context.dart';
import '../theme/store_theme_builder.dart';
import 'storefront_unavailable_view.dart';

/// One category's products within this store only - scoped by both
/// `shopId` and `category` in a single Firestore query, never an unscoped
/// read filtered client-side.
class StorefrontCategoryView extends StatefulWidget {
  const StorefrontCategoryView({Key? key}) : super(key: key);

  @override
  State<StorefrontCategoryView> createState() => _StorefrontCategoryViewState();
}

class _StorefrontCategoryViewState extends State<StorefrontCategoryView> {
  List<Product> _products = [];
  bool _loading = true;

  StoreContext get _storeContext => currentStoreContext();
  String get _categoryId => Get.parameters['categoryId'] ?? '';

  @override
  void initState() {
    super.initState();
    ever(_storeContext.status, (StoreStatus status) {
      if (status == StoreStatus.active) _fetch();
    });
    if (_storeContext.status.value == StoreStatus.active) _fetch();
  }

  Future<void> _fetch() async {
    final String shopId = _storeContext.shop.value!.id!;
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await FirebaseFirestore.instance
          .collection('Products')
          .where('shopId', isEqualTo: shopId)
          .where('category', isEqualTo: _categoryId)
          .get();
      final List<Product> products = [];
      for (final doc in snapshot.docs) {
        try {
          final Product product = Product.fromJson(doc.data());
          if (product.isPublished) products.add(product);
        } catch (_) {}
      }
      if (!mounted) return;
      setState(() {
        _products = products;
        _loading = false;
      });
    } catch (e) {
      Get.log('StorefrontCategoryView: fetch failed: $e');
      if (mounted) setState(() => _loading = false);
    }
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
          appBar: AppBar(title: Text(_categoryId.tr)),
          body: _loading
              ? const Center(child: CircularProgressIndicator())
              : _products.isEmpty
                  ? Center(
                      child: Text(
                        'No products found'.tr,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    )
                  : MaxWidthBox(
                      child: GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                        itemCount: _products.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: Responsive.value(context, mobile: 2, tablet: 3, desktop: 4),
                          crossAxisSpacing: AppSpacing.sm,
                          mainAxisSpacing: AppSpacing.sm,
                          childAspectRatio: Responsive.isMobile(context) ? 0.68 : 0.74,
                        ),
                        itemBuilder: (BuildContext context, int index) {
                          return ProductCard(
                            productItem: _products[index],
                            onPressed: (Product product) => Get.toNamed(
                              Routes.STORE_PRODUCT_DETAILS
                                  .replaceFirst(':storeCode', _storeContext.storeCode)
                                  .replaceFirst(
                                      ':productId', product.id ?? product.barcode ?? ''),
                            ),
                          );
                        },
                      ),
                    ),
          ),
        ),
      );
    });
  }
}
