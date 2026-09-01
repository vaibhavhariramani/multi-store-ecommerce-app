import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../../../../models/Users.dart';
import '../../../../../services/user_service.dart';
import '../../../../routes/app_pages.dart';

class SplashController extends GetxController {
  final UserService _userService = UserService.to;

  Future<void> _checkSession() async {
    // Firebase Auth's own restored session is fast and local (especially on
    // web, IndexedDB-backed) - gate navigation on just that, instead of also
    // waiting on a Firestore round trip for the profile doc. That fetch used
    // to block the splash screen on every single restart even though
    // Dashboard doesn't need the profile to render its first frame.
    final User? user = await _userService.resolveCurrentUser();
    if (user == null) {
      Get.offNamed(Routes.AUTHENTICATION);
      return;
    }
    Get.offNamed(Routes.DASHBOARD);
    final Users? profile = await _userService.refreshUserDetails(user: user);
    if (profile == null) {
      // Firestore profile missing/unreadable - don't strand the user on a
      // half-signed-in state.
      await _userService.logout();
    }
  }

  @override
  void onInit() {
    _checkSession();
    super.onInit();
  }
}
