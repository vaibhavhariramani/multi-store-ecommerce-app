import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../services/user_service.dart';
import '../../../routes/app_pages.dart';
import '../../utils/navigator/helpers/nested_nav_shortcuts.dart';
import '../../utils/navigator/helpers/predict_page.dart';
import '../../utils/navigator/model/nested_nav_model.dart';
import '../zsub-modules/magazine-details/controllers/magazine_details_controller.dart';

class DashboardController extends GetxController {
  final RxInt currentNavIndex = 0.obs;
  final RxString currentNavTitle = ''.obs;

  final List<NestedNavModel> navItems = NestedNavPages.routes;

  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  final GlobalKey<NavigatorState> menuKey = Get.nestedKey(1)!;

  String initialRoute = Routes.HOME;

  final RxBool isLogoutProcessing = false.obs;

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  final RxBool isOnline = true.obs;

  @override
  void onInit() {
    startMonitoring();
    currentNavTitle(navItems[currentNavIndex.value].page.title);
    ever(currentNavIndex, (int _currentPageIndex) {
      currentNavTitle(navItems[_currentPageIndex].page.title);
    });
    final dynamic requestedTab =
        Get.arguments is Map ? Get.arguments['tab'] : null;
    if (requestedTab is int &&
        requestedTab >= 0 &&
        requestedTab < navItems.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        changeTab(requestedTab);
      });
    }
    super.onInit();
  }

  void startMonitoring() async {
    await initConnectivity();
    // Guard against a second call stacking a second listener on the same
    // stream, and keep the subscription so onClose can cancel it.
    _connectivitySubscription ??= _connectivity.onConnectivityChanged.listen(
      (List<ConnectivityResult> results) {
        final bool connected = isConnected(results);
        isOnline(connected);
        if (connected) {
          currentNavIndex.value = 0;
        }
      },
    );
  }

  @override
  void onClose() {
    _connectivitySubscription?.cancel();
    super.onClose();
  }

  Future<void> initConnectivity() async {
    try {
      final List<ConnectivityResult> status = await _connectivity.checkConnectivity();
      isOnline(isConnected(status));
    } on Exception catch (e) {
      // Fail open rather than stranding the user on the offline screen just
      // because the connectivity check itself errored out.
      isOnline(true);
      print("PlatformException: " + e.toString());
    }
  }

  // @override
  // void onReady() {
  //   WidgetsBinding.instance?.addPostFrameCallback((_) {
  //     NestedNav.offNamed(
  //       routeName: navItems[0].page.name,
  //       title: (navItems[0].page.title ?? '').split('/').last.capitalizeFirst!,
  //     );
  //   });
  //   super.onReady();
  // }

  GetPageRoute onGenerateRoute(RouteSettings settings) {
    return PredictPage(
      routes: NestedNavModel.routes,
      settings: settings,
    ).getPage();
  }

  void processRouting(Routing? route) {
    final Map<String, GetPage> _dict = NestedNavModel.routes;
    var url = route!.route?.settings.name;

    if (_dict.containsKey(url)) {
      Get.routing.current = url!;
      Get.log("Cerrent menu : $url");
    } else {
      if (PredictPage.routeTree.containsKey(url)) {
        Get.routing.current = url!;
      }
    }
  }

  void changeTab(int index) {
    if (index != currentNavIndex.value) {
      if (index == 1 || index == 2) {
        if (UserService.to.isLoggedIn) {
          print("Is user logged in: ${UserService.to.isLoggedIn}");
          currentNavIndex(index);

          NestedNav.offAndToNamed(
            routeName: navItems[currentNavIndex.value].page.name,
            title: (navItems[currentNavIndex.value].page.title ?? '')
                .split('/')
                .last
                .capitalizeFirst!,
          );
        } else {
          Get.toNamed(Routes.AUTH_THEN(index.toString()));
        }
      } else {
        currentNavIndex(index);
        NestedNav.offAndToNamed(
          routeName: navItems[currentNavIndex.value].page.name,
          title: (navItems[currentNavIndex.value].page.title ?? '')
              .split('/')
              .last
              .capitalizeFirst!,
        );
      }
    }
  }

  void _handleDashboardNavProps(int index) {
    if (index == 0) {
      currentNavTitle(navItems[0].page.title);
    }
    if (index == 1) {
      currentNavTitle(navItems[1].page.title);
    }
    if (index == 2) {
      currentNavTitle(navItems[2].page.title);
    }
    if (index == 3) {
      currentNavTitle(navItems[3].page.title);
    }
  }

  void _handleNestedBack() {
    print(Get.previousRoute);
    print(Get.currentRoute);
    print(Get.parameters);

    print(Get.currentRoute.contains(Routes.SUB_MENU));
  }

  void handleBackPress() {
    if (Get.currentRoute == Routes.MAGAZINE_DETAILS) {
      Get.find<MagazineDetailsController>()
          .handleMagazineViewBack()
          .then((bool value) {
        if (value) {
          _handleNestedBack();
          NestedNav.back();
        }
      });
    } else {
      if ((Get.previousRoute == Routes.HOME ||
          Get.previousRoute == Routes.DISCOUNT ||
          Get.previousRoute == Routes.FAVORITES ||
          Get.previousRoute == Routes.PROFILE)) {
        _handleDashboardNavProps(currentNavIndex.value);
        NestedNav.back();
      } else {
        _handleNestedBack();
        NestedNav.back();
      }
    }
  }

  Future<bool> handleDeviceBackButton() async {
    bool sholdBack = false;
    if (currentNavTitle.value == "Home") {
      if (Get.currentRoute != Routes.HOME) {
        handleBackPress();
      } else {
        sholdBack = true;
      }
    } else {
      if (currentNavTitle.value == "Home" ||
          currentNavTitle.value == "Discount" ||
          currentNavTitle.value == "Favorites" ||
          currentNavTitle.value == "Profile") {
        changeTab(0);
      } else {
        handleBackPress();
      }
    }

    return sholdBack;
  }
}

/// True when at least one network interface is up.
bool isConnected(List<ConnectivityResult> results) =>
    results.any((ConnectivityResult r) => r != ConnectivityResult.none);
