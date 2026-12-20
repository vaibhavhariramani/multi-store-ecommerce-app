import 'package:get/get.dart';

import '../../../../../../models/Users.dart';
import '../../../../../../services/user_service.dart';

class ProfileController extends GetxController {
  final UserService _userService = UserService.to;

  Users? get user => _userService.amplifyUser.value;

  bool get isLoggedIn => _userService.isLoggedIn;

  Future<void> logout() => _userService.logout();
  Future<String?> deleteAccount() => _userService.deleteAccount();
}
