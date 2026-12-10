import 'package:get/get.dart';

import '../../../dashboard/controllers/dashboard_controller.dart';

class NestedNav {
  static const int _nestedNavKey = 1;

  static final DashboardController _dashboardController =
      Get.find<DashboardController>();

  static toNamed({
    required String routeName,
    required String title,
    dynamic arguments,
    Map<String, String>? parameters,
  }) {
    _dashboardController.currentNavTitle(title);
    return Get.toNamed(
      routeName,
      id: _nestedNavKey,
      arguments: arguments,
      parameters: parameters,
    );
  }

  static offNamed({
    required String routeName,
    required String title,
    dynamic arguments,
    Map<String, String>? parameters,
  }) {
    _dashboardController.currentNavTitle(title);
    return Get.offNamed(
      routeName,
      id: _nestedNavKey,
      arguments: arguments,
      parameters: parameters,
    );
  }

  static offAndToNamed({
    required String routeName,
    required String title,
    dynamic arguments,
    Map<String, String>? parameters,
  }) {
    _dashboardController.currentNavTitle(title);
    return Get.offAndToNamed(
      routeName,
      id: _nestedNavKey,
      arguments: arguments,
      parameters: parameters,
    );
  }

  static back() {
    Get.back(
      id: _nestedNavKey,
    );
  }
}
