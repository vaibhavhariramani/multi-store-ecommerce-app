import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Persists the user's Light/Dark/System choice and applies it via GetX's
/// built-in `Get.changeThemeMode` (which `GetMaterialApp` already listens
/// to, so no extra Obx wrapping is needed around the app root).
class AppThemeMode {
  AppThemeMode._();
  static const String _key = 'themeMode';

  static ThemeMode load() {
    switch (GetStorage().read<String>(_key)) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static void set(ThemeMode mode) {
    GetStorage().write(_key, mode.name);
    Get.changeThemeMode(mode);
  }
}
