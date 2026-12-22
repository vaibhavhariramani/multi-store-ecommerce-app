import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';

import '../../../../models/CartItem.dart';
import '../../../../models/Shop.dart';
import '../../../../services/data_service.dart';
import '../../../../services/user_service.dart';
import '../../../../themes/app_theme.dart';
import '../../../modules/utils/responsive.dart';
import '../../../modules/utils/wrapper_files/scroll_wrapper.dart';
import '../../../routes/app_pages.dart';
import '../../../../widgets/custom_appbar.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../controllers/cart_controller.dart';
import '../widgets/delivery_details_card.dart';
import '../widgets/payment_method_card.dart';

class CartView extends GetView<CartController> {
  const CartView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ScrollWrapper(
        appBar: const CustomAppBar(currentPage: Routes.CART, title: 'Cart'),
        bottomSheet: controller.items.isEmpty ? null : _buildCheckoutBar(context),
        slivers: [
          SliverMaxWidthBox(
            sliver: controller.items.isEmpty
                ? _buildEmptyState(context)
                : SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 140),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        const DeliveryDetailsCard(),
                        const SizedBox(height: 12),
                        ..._buildGroupedItems(),
                        const SizedBox(height: 4),
                        const _OrderSummaryCard(),
                        const SizedBox(height: 12),
                        const PaymentMethodCard(),
                      ]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  /// Groups items by shopId so a cart spanning multiple merchants clearly
  /// shows which store each product belongs to (matches CartController's
  /// own per-shop split at order-placement time - see placeOrder()).
  List<Widget> _buildGroupedItems() {
    final Map<String, List<CartItem>> byShop = <String, List<CartItem>>{};
    for (final CartItem item in controller.items) {
      byShop.putIfAbsent(item.shopId ?? '', () => <CartItem>[]).add(item);
    }
    final List<Widget> widgets = <Widget>[];
    for (final MapEntry<String, List<CartItem>> entry in byShop.entries) {
      if (entry.key.isNotEmpty) {
        widgets.add(_StoreGroupHeader(shopId: entry.key));
        widgets.add(const SizedBox(height: 8));
      }
      widgets.addAll(
        entry.value.map(
          (CartItem item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _CartItemTile(item: item),
          ),
        ),
      );
    }
    return widgets;
  }

  Widget _buildEmptyState(BuildContext context) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              IconlyLight.bag_2,
              size: 72,
              color: Theme.of(context).disabledColor,
            ),
            const SizedBox(height: 16),
            Text(
              'Your cart is empty'.tr,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Browse shops and add items to get started'.tr,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // Cart is a tab inside the already-mounted Dashboard, not a
                // pushed route - Get.offNamed(DASHBOARD) here would stack a
                // second Dashboard on top of the current one and crash with
                // a duplicate GlobalKey. Just switch the existing tab.
                if (Get.isRegistered<DashboardController>()) {
                  Get.find<DashboardController>().changeTab(0);
                } else {
                  Get.offNamed(Routes.DASHBOARD);
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text('Start Shopping'.tr),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckoutBar(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Theme.of(context).dividerColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        bottom: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Total · Cash on delivery'.tr,
                    style: Theme.of(context).textTheme.bodySmall),
                  Text(
                    UserService.to.getCurrency(
                      currencytype: controller.currencyType,
                      value: controller.subtotal,
                    ),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            ElevatedButton(
              onPressed: controller.isPlacingOrder.value
                  ? null
                  : () async {
                      final bool confirmed = await confirmDeliveryAddressForOrder(context);
                      if (!confirmed) return;
                      final bool placed = await controller.placeOrder();
                      // Land on My Orders so the customer sees the order
                      // (and its live status) instead of an empty cart.
                      if (placed) Get.toNamed(Routes.ORDERS);
                    },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: controller.isPlacingOrder.value
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        controller.itemCount == 1
                            ? 'Place Order · 1 item'.tr
                            : 'Place Order · @count items'
                                .trParams({'count': '${controller.itemCount}'}),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Labels which merchant the items below it belong to - resolved from the
/// same session-cached lookup product details/orders already use.
class _StoreGroupHeader extends StatelessWidget {
  final String shopId;
  const _StoreGroupHeader({required this.shopId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Shop?>(
      future: DataService.to.getShopById(shopId),
      builder: (BuildContext context, AsyncSnapshot<Shop?> snapshot) {
        final String name = snapshot.data?.name ?? '';
        if (name.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: [
              Icon(
                Icons.storefront_outlined,
                size: 15,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                name,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  const _OrderSummaryCard();

  @override
  Widget build(BuildContext context) {
    final CartController controller = CartController.to;
    return Obx(() {
      final String subtotal = UserService.to.getCurrency(
        currencytype: controller.currencyType,
        value: controller.subtotal,
      );
      return Container(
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
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Subtotal'.tr, style: Theme.of(context).textTheme.bodyMedium),
                Text(
                  subtotal,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Delivery Fee'.tr, style: Theme.of(context).textTheme.bodyMedium),
                Text(
                  'FREE'.tr,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(color: Theme.of(context).dividerColor),
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total'.tr, style: Theme.of(context).textTheme.titleMedium),
                Text(subtotal, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 12),
            _SummaryNote(
              icon: Icons.payments_outlined,
              text: 'Pay in cash when your order arrives.'.tr,
            ),
            if (controller.shopCount > 1) ...[
              const SizedBox(height: 8),
              _SummaryNote(
                icon: Icons.storefront_outlined,
                text: 'Items from @count stores are sent as @count separate orders and may arrive separately.'
                    .trParams({'count': '${controller.shopCount}'}),
              ),
            ],
          ],
        ),
      );
    });
  }
}

class _SummaryNote extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SummaryNote({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = Theme.of(context).textTheme.bodySmall;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: style?.color),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}

class _CartItemTile extends StatelessWidget {
  final CartItem item;

  const _CartItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final CartController controller = CartController.to;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: SizedBox(
              width: 72,
              height: 72,
              child: (item.image ?? '').isEmpty
                  ? Container(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: Icon(Icons.image_not_supported_outlined,
                          color: Theme.of(context).disabledColor),
                    )
                  : CachedNetworkImage(
                      imageUrl: item.image!,
                      fit: BoxFit.cover,
                      memCacheWidth: 144,
                      errorWidget: (_, __, ___) => Icon(
                        Icons.error_outline,
                        color: Theme.of(context).disabledColor,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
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
                const SizedBox(height: 8),
                Row(
                  children: [
                    _QtyButton(
                      icon: Icons.remove,
                      onTap: () => controller.decrementQuantity(item.productId),
                    ),
                    SizedBox(
                      width: 32,
                      child: Text(
                        '${item.quantity}',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    _QtyButton(
                      icon: Icons.add,
                      onTap: () => controller.incrementQuantity(item.productId),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => controller.removeItem(item.productId),
            icon: Icon(
              IconlyLight.delete,
              color: Theme.of(context).disabledColor,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        ),
        child: Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
      ),
    );
  }
}
