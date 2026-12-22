import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../models/Users.dart';
import '../../../../../../services/user_service.dart';
import '../../../../../routes/app_pages.dart';

class ProfileController extends GetxController {
  final UserService _userService = UserService.to;

  final RxBool isDeleting = false.obs;

  Users? get user => _userService.amplifyUser.value;

  bool get isLoggedIn => _userService.isLoggedIn;

  Future<void> logout() => _userService.logout();

  /// Asks for confirmation, then deletes the account.
  Future<void> confirmDeleteAccount(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('Delete account?'.tr),
        content: Text(
          'This permanently deletes your profile, saved addresses and favourite '
                  'shops, and your sign-in. Orders you already placed stay with the '
                  'shops that fulfilled them. This cannot be undone.'
              .tr,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancel'.tr),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text('Delete'.tr),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    isDeleting(true);
    try {
      final bool deleted = await _userService.deleteAccount();
      if (deleted) {
        BotToast.showText(text: 'Your account has been deleted.'.tr);
      } else {
        BotToast.showText(
          text: 'For your security, please sign in again, then delete your account.'.tr,
          duration: const Duration(seconds: 4),
        );
        await _userService.logout(redirectTo: Routes.AUTH_THEN(Routes.PROFILE));
      }
    } catch (e) {
      Get.log('Account deletion failed: $e');
      BotToast.showText(text: 'Could not delete your account. Please try again.'.tr);
    } finally {
      isDeleting(false);
    }
  }
}
