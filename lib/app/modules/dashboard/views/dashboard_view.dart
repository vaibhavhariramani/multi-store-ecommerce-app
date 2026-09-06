import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';
import '../../../../widgets/mini_cart_bar.dart';
import '../../../routes/app_pages.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../utils/navigator/model/nested_nav_model.dart';
import '../../utils/offline/offline.dart';
import '../controllers/dashboard_controller.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => controller.isOnline.isTrue
          ? (controller.isLogoutProcessing.value
              ? Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(
                      color: Theme.of(context).indicatorColor,
                    ),
                  ),
                )
              : WillPopScope(
                  onWillPop: controller.handleDeviceBackButton,
                  child: Scaffold(
                    key: controller.scaffoldKey,
                    // appBar: const CustomAppBar(),
                    drawer: Drawer(
                      child: SafeArea(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 20),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: Text(
                                'Browse'.tr,
                                style: Theme.of(context).textTheme.headlineSmall,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ListTile(
                              leading: const Icon(IconlyLight.home),
                              title: Text('Home'.tr),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                Navigator.of(context).pop();
                                controller.changeTab(0);
                              },
                            ),
                            ListTile(
                              leading: const Icon(IconlyLight.bag_2),
                              title: Text('Products'.tr),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                Navigator.of(context).pop();
                                Get.toNamed(Routes.PRODUCTS);
                              },
                            ),
                            ListTile(
                              leading: const Icon(IconlyLight.category),
                              title: Text('Categories'.tr),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                Navigator.of(context).pop();
                                Get.toNamed(Routes.CATEGORIES);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    body: Navigator(
                      key: controller.menuKey,
                      initialRoute: controller.initialRoute,
                      observers: [
                        GetObserver(controller.processRouting, Get.routing)
                      ],
                      onGenerateRoute: controller.onGenerateRoute,
                    ),
                    bottomNavigationBar: Visibility(
                      visible: MediaQuery.of(context).viewInsets.bottom == 0.0,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Obx(() {
                            final int index = controller.currentNavIndex.value;
                            final bool onCartTab = index >= 0 &&
                                index < controller.navItems.length &&
                                controller.navItems[index].page.name == Routes.CART;
                            if (onCartTab) return const SizedBox.shrink();
                            return MiniCartBar(
                              onViewCart: () {
                                final int cartIndex = controller.navItems
                                    .indexWhere((item) => item.page.name == Routes.CART);
                                if (cartIndex != -1) controller.changeTab(cartIndex);
                              },
                            );
                          }),
                          _DashboardBottomNavBar(controller: controller),
                        ],
                      ),
                    ),
                  ),
                ))
          : const ConnectionLostScreen(),
    );
  }
}

class _DashboardBottomNavBar extends StatelessWidget {
  final DashboardController controller;

  const _DashboardBottomNavBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: SafeArea(
        top: false,
        child: Obx(
          () => Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(controller.navItems.length, (int index) {
              final NestedNavModel navItem = controller.navItems[index];
              final bool selected = controller.currentNavIndex.value == index;
              final bool isCartTab = navItem.page.name == Routes.CART;
              return InkWell(
                onTap: () => controller.changeTab(index),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(
                            navItem.icon,
                            size: 22,
                            color: selected
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).disabledColor,
                          ),
                          if (isCartTab)
                            Positioned(
                              right: -6,
                              top: -4,
                              child: Obx(() {
                                final int count = CartController.to.itemCount;
                                if (count == 0) return const SizedBox.shrink();
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.error,
                                    borderRadius: BorderRadius.circular(999),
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
                      const SizedBox(height: 4),
                      Text(
                        (navItem.page.title ?? '').tr,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: selected
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).disabledColor,
                              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
