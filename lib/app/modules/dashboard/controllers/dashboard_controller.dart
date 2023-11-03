import 'dart:io';
import 'package:connectivity/connectivity.dart';
import 'package:ecom_customer/app/modules/dashboard/sub-modules/magazine-details/controllers/magazine_details_controller.dart';
import 'package:ecom_customer/app/routes/app_pages.dart';
import 'package:ecom_customer/nav/helpers/nested_nav_shortcuts.dart';
import 'package:ecom_customer/nav/helpers/predict_page.dart';
import 'package:ecom_customer/nav/model/nested_nav_model.dart';
import 'package:ecom_customer/services/user_service.dart';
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

  final RxBool isOnline = true.obs;

  @override
  void onInit() {
    startMonitoring();
    currentNavTitle(navItems[currentNavIndex.value].page.title);
    ever(currentNavIndex, (int _currentPageIndex) {
      currentNavTitle(navItems[_currentPageIndex].page.title);
    });
    super.onInit();
  }

  void startMonitoring() async {
    await initConnectivity();
    _connectivity.reactive;
    _connectivity.onConnectivityChanged.listen((
      ConnectivityResult result,
    ) async {
      if (result == ConnectivityResult.none) {
        isOnline(false);
      } else {
        await updateConnectionStatus().then((bool isConnected) {
          isOnline(isConnected);
          if (isConnected) {
            currentNavIndex.value = 0;
          }
        });
      }
    });
  }

  Future<void> initConnectivity() async {
    try {
      var status = await _connectivity.checkConnectivity();
      // print("Status: $status");
      if (status == ConnectivityResult.none) {
        isOnline(false);
      } else {
        await updateConnectionStatus().then((bool isConnected) {
          isOnline(isConnected);
        });
      }
    } on Exception catch (e) {
      print("PlatformException: " + e.toString());
    }
  }

  Future<bool> updateConnectionStatus() async {
    bool isConnected = false;
    try {
      final List<InternetAddress> result =
          await InternetAddress.lookup('google.com');
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        isConnected = true;
      }
    } on SocketException catch (_) {
      isConnected = false;
      //return false;
    }
    return isConnected;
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
