import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/modules/cart/controllers/cart_controller.dart';
import '../services/user_service.dart';
import '../themes/app_theme.dart';

/// The floating "N items · total → View cart" bar that quick-commerce apps
/// keep on screen the moment a cart has something in it, so checking out
/// never requires hunting for the cart tab first. Sits just above the
/// bottom nav bar on Home/Categories/Search - not shown while already on
/// the Cart tab itself, where it would just duplicate what's on screen.
class MiniCartBar extends StatelessWidget {
  final VoidCallback onViewCart;

  const MiniCartBar({super.key, required this.onViewCart});

  @override
  Widget build(BuildContext context) {
    final CartController cart = CartController.to;
    return Obx(() {
      final int count = cart.itemCount;
      if (count == 0) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        child: Material(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          elevation: 6,
          shadowColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.35),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            onTap: onViewCart,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$count',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      count == 1 ? '1 item added'.tr : '$count items added'.tr,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    UserService.to.getCurrency(currencytype: cart.currencyType, value: cart.subtotal),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('View cart'.tr,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                      const Icon(Icons.chevron_right, color: Colors.white, size: 18),
                    ],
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
