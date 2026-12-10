import 'package:bot_toast/bot_toast.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChangePasswordController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final TextEditingController currentPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  final RxBool isSaving = false.obs;
  final RxBool isCurrentPassVisible = false.obs;
  final RxBool isNewPassVisible = false.obs;

  @override
  void onClose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  Future<bool> changePassword() async {
    final User? user = _auth.currentUser;
    final String email = user?.email ?? '';
    if (user == null || email.isEmpty) {
      BotToast.showText(text: 'This account has no password to change.'.tr);
      return false;
    }
    if (newPasswordController.text.length < 6) {
      BotToast.showText(text: 'New password must be at least 6 characters.'.tr);
      return false;
    }
    if (newPasswordController.text != confirmPasswordController.text) {
      BotToast.showText(text: 'New passwords do not match.'.tr);
      return false;
    }

    isSaving(true);
    try {
      final AuthCredential credential = EmailAuthProvider.credential(
        email: email,
        password: currentPasswordController.text,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPasswordController.text);
      BotToast.showText(text: 'Password updated successfully'.tr);
      return true;
    } on FirebaseAuthException catch (e) {
      final String message = switch (e.code) {
        'wrong-password' || 'invalid-credential' => 'Current password is incorrect.'.tr,
        'weak-password' => 'That new password is too weak.'.tr,
        _ => e.message ?? 'Could not update password.'.tr,
      };
      BotToast.showText(text: message);
      return false;
    } catch (e) {
      BotToast.showText(text: 'Could not update password.'.tr);
      return false;
    } finally {
      isSaving(false);
    }
  }
}
