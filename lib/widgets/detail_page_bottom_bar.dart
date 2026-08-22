import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';

import '../app/modules/cart/controllers/cart_controller.dart';
import '../app/modules/dashboard/controllers/dashboard_controller.dart';
import '../app/routes/app_pages.dart';
import '../themes/app_theme.dart';

/// Standalone pages like Shop Details / Product Details are pushed on the
/// root navigator (outside the Dashboard's own Scaffold+bottom-nav), so they
/// lose the normal way to jump back to Home/Cart/etc. This gives them a
/// lightweight equivalent instead of stranding the user with only the back
/// button.
class DetailPageBottomBar extends StatelessWidget {
  const DetailPageBottomBar({Key? key}) : super(key: key);

  void _goToTab(int index) {
    // Shop/Product Details are pushed on the root navigator on top of
    // Dashboard - Dashboard never actually left the stack. Pushing another
    // Dashboard route on top (via offNamed) would create a second Scaffold
    // reusing the same (singleton) DashboardController's GlobalKey and crash
    // with "Duplicate GlobalKey detected in widget tree". Instead, pop back
    // to the existing Dashboard instance and just switch its tab.
    if (Get.isRegistered<DashboardController>()) {
      Get.until((route) => route.settings.name == Routes.DASHBOARD);
      Get.find<DashboardController>().changeTab(index);
    } else {
      Get.offNamed(Routes.DASHBOARD, arguments: {'tab': index});
    }
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _NavIcon(icon: IconlyLight.home, label: 'Home'.tr, onTap: () => _goToTab(0)),
              _NavIcon(
                icon: IconlyLight.heart,
                label: 'Favorites'.tr,
                onTap: () => _goToTab(1),
              ),
              _CartNavIcon(onTap: () => _goToTab(2)),
              _NavIcon(
                icon: IconlyLight.profile,
                label: 'Profile'.tr,
                onTap: () => _goToTab(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _NavIcon({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Theme.of(context).iconTheme.color, size: 22),
            const SizedBox(height: 2),
            Text(label, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}

class _CartNavIcon extends StatelessWidget {
  final VoidCallback onTap;

  const _CartNavIcon({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(IconlyLight.bag_2, color: Theme.of(context).iconTheme.color, size: 22),
                Positioned(
                  right: -6,
                  top: -4,
                  child: Obx(() {
                    final int count = CartController.to.itemCount;
                    if (count == 0) return const SizedBox.shrink();
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.error,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        '$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text('Cart'.tr, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}
