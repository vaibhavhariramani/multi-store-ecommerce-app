import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';

import '../../../../models/CartItem.dart';
import '../../../../services/user_service.dart';
import '../../../../themes/app_theme.dart';
import '../../../routes/app_pages.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../cart/widgets/delivery_details_card.dart';
import '../../cart/widgets/payment_method_card.dart';
import '../../utils/responsive.dart';
import '../bindings/storefront_binding.dart';
import '../state/store_context.dart';
import '../theme/store_theme_builder.dart';
import 'storefront_unavailable_view.dart';

/// This store's own cart items only - `CartController`'s data is shared
/// across the whole app (marketplace + every storefront), but this view
/// only ever displays/checks out the current store's line items, so a
/// merchant's storefront never shows another merchant's products (see
/// storefront plan's cart-scoping notes).
class StorefrontCartView extends StatelessWidget {
  const StorefrontCartView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final StoreContext storeContext = currentStoreContext();
    final CartController cart = CartController.to;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      if (storeContext.status.value != StoreStatus.active) {
        return Scaffold(body: StorefrontUnavailableView(storeContext: storeContext));
      }
      final String shopId = storeContext.shop.value!.id!;
      final ThemeData theme =
          StoreThemeBuilder.build(storeContext.config.value!.theme, isDark: isDark);

      final List<CartItem> storeItems =
          cart.items.where((CartItem i) => i.shopId == shopId).toList();
      final int otherStoresCount = cart.items.length - storeItems.length;
      final double subtotal =
          storeItems.fold(0.0, (double sum, CartItem i) => sum + i.lineTotal);

      return Theme(
        data: theme,
        // Builder gives a fresh context inside this Theme - the many
        // Theme.of(context) calls below (same parameter name, so they
        // shadow the outer build() context) would otherwise resolve to the
        // app's own ambient theme instead of this merchant's.
        child: Builder(
          builder: (BuildContext context) => Scaffold(
          appBar: AppBar(title: Text('Cart'.tr)),
          body: storeItems.isEmpty
              ? _buildEmptyState(context)
              : MaxWidthBox(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 140),
                  children: [
                    const DeliveryDetailsCard(),
                    const SizedBox(height: 12),
                    if (otherStoresCount > 0)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Text(
                          '${'You also have items from other stores in your cart.'.tr} '
                          '${'View full cart'.tr}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    for (final CartItem item in storeItems)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _StoreCartItemTile(item: item, cart: cart),
                      ),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: Theme.of(context).dividerColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Order Summary'.tr, style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Subtotal'.tr),
                              Text(
                                UserService.to.getCurrency(
                                  currencytype: storeItems.first.currencyType,
                                  value: subtotal,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    PaymentMethodCard(items: storeItems),
                  ],
                ),
              ),
          bottomSheet: storeItems.isEmpty
              ? null
              : MaxWidthBox(
                  child: Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: Theme.of(context).dividerColor),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 16),
                      ],
                    ),
                    child: SafeArea(
                      top: false,
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              UserService.to.getCurrency(
                                currencytype: storeItems.first.currencyType,
                                value: subtotal,
                              ),
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          ElevatedButton(
                            onPressed: cart.isPlacingOrder.value
                                ? null
                                : () async {
                                    final bool confirmed =
                                        await confirmDeliveryAddressForOrder(context);
                                    if (!confirmed) return;
                                    final bool placed =
                                        await cart.placeOrder(shopId: shopId);
                                    // Same as the main cart: show the order,
                                    // not an empty cart.
                                    if (placed) Get.toNamed(Routes.ORDERS);
                                  },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                              child: Text(PaymentMethodCard.buttonLabel(cart)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ),
        ),
      );
    });
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(IconlyLight.bag_2, size: 64, color: Theme.of(context).disabledColor),
          const SizedBox(height: 16),
          Text('Your cart is empty'.tr, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}

class _StoreCartItemTile extends StatelessWidget {
  final CartItem item;
  final CartController cart;
  const _StoreCartItemTile({required this.item, required this.cart});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: SizedBox(
              width: 64,
              height: 64,
              child: (item.image ?? '').isEmpty
                  ? Container(color: Theme.of(context).colorScheme.surfaceContainerHighest)
                  : CachedNetworkImage(imageUrl: item.image!, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(
                  UserService.to.getCurrency(
                    currencytype: item.currencyType,
                    value: item.unitPrice,
                  ),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => cart.removeItem(item.productId),
            icon: Icon(IconlyLight.delete, size: 20, color: Theme.of(context).disabledColor),
          ),
        ],
      ),
    );
  }
}
