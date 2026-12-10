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
    // Cap the splash at 2s - resolveCurrentUser() waits on Firebase Auth's
    // restore stream, which can stall on a slow/flaky connection. Fall back
    // to the synchronously-cached currentUser (already restored from disk by
    // the time Flutter's first frame renders) rather than leave the user
    // stuck on the splash screen.
    // A cached session resolves near-instantly, which used to skip straight
    // past this branded frame (logo + "Local Bazaar") before it ever had a
    // chance to render - the native launch image (no text) is all that was
    // actually seen. Holding for this floor guarantees the branded frame is
    // visible at least once, while the 2s cap above still bounds the worst
    // case.
    final List<Object?> results = await Future.wait<Object?>([
      _userService
          .resolveCurrentUser()
          .timeout(const Duration(seconds: 2), onTimeout: () => _userService.currentUser),
      Future<void>.delayed(const Duration(milliseconds: 700)),
    ]);
    final User? user = results[0] as User?;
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
