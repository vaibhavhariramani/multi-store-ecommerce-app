import 'package:get/get.dart';

import '../../../../../models/Users.dart';
import '../../../../../services/user_service.dart';
import '../../../../routes/app_pages.dart';

class SplashController extends GetxController {
  final UserService _userService = UserService.to;

  Future<void> _checkSession() async {
    final Users? user = await _userService.getLogedInUserDetails();
    if (user != null) {
      Get.offNamed(Routes.DASHBOARD);
    } else if (_userService.isLoggedIn) {
      // Firebase session exists but the Firestore profile is missing/
      // unreadable - don't strand the user on a half-signed-in state.
      await _userService.logout();
    } else {
      Get.offNamed(Routes.AUTHENTICATION);
    }
  }

  @override
  void onInit() {
    _checkSession();
    super.onInit();
  }
}
