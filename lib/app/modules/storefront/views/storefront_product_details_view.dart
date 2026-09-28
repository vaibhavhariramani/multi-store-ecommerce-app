import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../models/Product.dart';
import '../../../../services/user_service.dart';
import '../../../../themes/app_theme.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../utils/responsive.dart';
import '../../utils/share_util.dart';
import '../bindings/storefront_binding.dart';
import '../state/store_context.dart';
import '../theme/store_theme_builder.dart';
import 'storefront_unavailable_view.dart';

/// One product within this store, reached by URL
/// (`/store/:storeCode/product/:productId`) rather than an in-memory
/// object - fetches the doc itself, then re-verifies it belongs to this
/// shop before rendering.
class StorefrontProductDetailsView extends StatefulWidget {
  const StorefrontProductDetailsView({Key? key}) : super(key: key);

  @override
  State<StorefrontProductDetailsView> createState() => _StorefrontProductDetailsViewState();
}

class _StorefrontProductDetailsViewState extends State<StorefrontProductDetailsView> {
  Product? _product;
  bool _loading = true;
  bool _notFound = false;
  int _quantity = 1;

  StoreContext get _storeContext => currentStoreContext();
  String get _productId => Get.parameters['productId'] ?? '';

  @override
  void initState() {
    super.initState();
    ever(_storeContext.status, (StoreStatus status) {
      if (status == StoreStatus.active) _fetch();
    });
    if (_storeContext.status.value == StoreStatus.active) _fetch();
  }

  Future<void> _fetch() async {
    try {
      final DocumentSnapshot<Map<String, dynamic>> doc =
          await FirebaseFirestore.instance.collection('Products').doc(_productId).get();
      final Product? product = doc.exists ? Product.fromJson(doc.data()!) : null;
      final String shopId = _storeContext.shop.value!.id!;
      if (!mounted) return;
      if (product == null || product.shop_id != shopId) {
        setState(() {
          _notFound = true;
          _loading = false;
        });
        return;
      }
      setState(() {
        _product = product;
        _loading = false;
      });
    } catch (e) {
      Get.log('StorefrontProductDetailsView: fetch failed: $e');
      if (mounted) {
        setState(() {
          _notFound = true;
          _loading = false;
        });
      }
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
        // `Builder` gives a fresh BuildContext positioned inside this
        // `Theme` - `_buildBody`/`_buildStickyBar` call `Theme.of(context)`
        // themselves, and doing that with the outer `build()` context (above
        // this Theme in the tree) would resolve to the app's own ambient
        // system-brightness-driven theme instead of this merchant's.
        child: Builder(
          builder: (BuildContext context) => Scaffold(
            appBar: AppBar(
              title: Text(_product?.name ?? ''),
              actions: _product == null
                  ? null
                  : [
                      ShareIconButton(
                        url: ShareUtil.productLink(
                          _storeContext.shop.value!.id!,
                          _productId,
                        ),
                        text: _product!.name,
                        imageUrl: _product!.image,
                      ),
                    ],
            ),
            body: _loading
                ? const Center(child: CircularProgressIndicator())
                : _notFound || _product == null
                    ? Center(child: Text('Product not found'.tr))
                    : _buildBody(context, _product!),
            bottomNavigationBar: _loading || _notFound || _product == null
                ? null
                : _buildStickyBar(context, _product!),
          ),
        ),
      );
    });
  }

  Widget _buildBody(BuildContext context, Product product) {
    return MaxWidthBox(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Responsive.isDesktop(context)
              ? IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildImage(context, product)),
                      const SizedBox(width: 32),
                      Expanded(child: _buildDetails(context, product)),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildImage(context, product),
                    const SizedBox(height: 16),
                    _buildDetails(context, product),
                  ],
                ),
        ],
      ),
    );
  }

  /// Strikethrough reference price - the merchant's `mrp`, only when it's
  /// actually higher than what's charged (`price`).
  double? _strikePrice(Product product) {
    final double? mrp = product.mrp;
    final double price = product.price ?? 0.0;
    if (mrp == null || mrp <= price) return null;
    return mrp;
  }

  Widget _buildImage(BuildContext context, Product product) {
    final bool onSale = _strikePrice(product) != null;
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: AspectRatio(
            aspectRatio: 1,
            child: (product.image ?? '').toString().isEmpty
                ? Container(color: Theme.of(context).colorScheme.surfaceContainerHighest)
                : CachedNetworkImage(
                    imageUrl: (product.image ?? '').toString(),
                    fit: BoxFit.cover,
                  ),
          ),
        ),
        if (onSale)
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.error,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                'SALE'.tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDetails(BuildContext context, Product product) {
    final double? strikePrice = _strikePrice(product);
    final bool onSale = strikePrice != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text((product.name ?? '').tr, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 10),
        Row(
          children: [
            Text(
              UserService.to.getCurrency(
                currencytype: product.currency_type ?? '',
                value: product.price ?? 0.0,
              ),
              style: Theme.of(context)
                  .textTheme
                  .displaySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.primary),
            ),
            if (onSale) ...[
              const SizedBox(width: 10),
              Text(
                UserService.to.getCurrency(
                  currencytype: product.currency_type ?? '',
                  value: strikePrice,
                ),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).disabledColor,
                      decoration: TextDecoration.lineThrough,
                    ),
              ),
            ],
          ],
        ),
        if ((product.productDescription ?? '').isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('Description'.tr, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(product.productDescription!, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ],
    );
  }

  Widget _buildStickyBar(BuildContext context, Product product) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: SafeArea(
        top: false,
        child: MaxWidthBox(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => setState(() {
                          if (_quantity > 1) _quantity--;
                        }),
                        icon: const Icon(Icons.remove, size: 16),
                      ),
                      SizedBox(
                        width: 22,
                        child: Text('$_quantity', textAlign: TextAlign.center),
                      ),
                      IconButton(
                        onPressed: () => setState(() => _quantity++),
                        icon: const Icon(Icons.add, size: 16),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      CartController.to.addToCart(product, quantity: _quantity);
                      setState(() => _quantity = 1);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text('Add to Cart'.tr, style: const TextStyle(color: Colors.white)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
