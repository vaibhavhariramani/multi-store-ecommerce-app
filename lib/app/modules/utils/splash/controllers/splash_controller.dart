import 'package:get/get.dart';

import '../../../../../models/Users.dart';
import '../../../../../services/user_service.dart';
import '../../../../routes/app_pages.dart';

class SplashController extends GetxController {
  // final AmplifyServices _amplifyServices = AmplifyServices.to;
  final UserService _userService = UserService.to;

  Future<void> _checkMockSession() async {
    await Future.delayed(3000.milliseconds, () async {
      // await _amplifyServices.dataStore.start();

      if (_userService.isLoggedIn) {
        await _userService.getLogedInUserDetails().then((Users? _user) {
          if (_user != null) {
            Get.offNamed(Routes.DASHBOARD);
          } else {
            _userService.removeToken();
            Get.offNamed(Routes.AUTHENTICATION);
          }
        });
      } else {
        Get.offNamed(Routes.AUTHENTICATION);
      }
    });
  }

  @override
  Future<void> onInit() async {
    // ever(
    // _amplifyServices.isAmlifyConfigured,
    // (bool _amplifyConfigured) async {
    // if ((_amplifyServices.dataStore.isBlank ?? false)) {
    //   await _amplifyServices.dataStore.clear();
    //   await _amplifyServices.dataStore.start();
    // }
    await _checkMockSession();
    // },
    // );
    super.onInit();
  }
}
