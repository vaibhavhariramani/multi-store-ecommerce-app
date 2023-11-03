import 'package:floating_bottom_nav/floating_bottom_nav.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
                      child: Column(
                        children: const [
                          SizedBox(
                            height: 50,
                          ),
                          ListTile(
                            title: Text(
                              'Green Deals',
                              style: TextStyle(color: Colors.green),
                            ),
                            trailing: Icon(Icons.forward_rounded),
                          ),
                          ListTile(
                            title: Text(
                              "Red Deals",
                              style: TextStyle(color: Colors.red),
                            ),
                            trailing: Icon(Icons.forward_rounded),
                          ),
                          ListTile(
                            title: Text(
                              "Blue Deals",
                              style: TextStyle(color: Colors.blue),
                            ),
                            trailing: Icon(Icons.forward_rounded),
                          ),
                          ListTile(
                            title: Text(
                              "Golden Deals",
                              style: TextStyle(color: Colors.amber),
                            ),
                            trailing: Icon(Icons.forward_rounded),
                          ),
                        ],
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
                    floatingActionButtonLocation:
                        FloatingActionButtonLocation.centerDocked,
                    floatingActionButton: Visibility(
                      visible: MediaQuery.of(context).viewInsets.bottom == 0.0,
                      child: FloatingBottomNavBar(
                        width: Get.width * 0.9,
                        backgroundColor:
                            Theme.of(context).scaffoldBackgroundColor,
                        selectedItemColor: Colors.green,
                        unselectedItemColor: Theme.of(context).disabledColor,
                        currentIndex: controller.currentNavIndex.value,
                        onTap: controller.changeTab,
                        items: controller.navItems
                            .map((NestedNavModel _navItem) => _navItem.icon!)
                            .toList(),
                      ),
                    ),
                  ),
                ))
          : const ConnectionLostScreen(),
    );
  }
}
