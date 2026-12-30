import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../services/user_service.dart';
import '../../../../../themes/app_theme.dart';
import '../../../../routes/app_pages.dart';
import '../../../dashboard/controllers/dashboard_controller.dart';
import '../../controllers/authentication_controller.dart';

class AuthSocialMediaButtons extends GetWidget<UserService> {
  final ValueChanged<bool> isProcessing;
  final AuthenticationController authController =
      Get.put(AuthenticationController());

  AuthSocialMediaButtons({
    Key? key,
    required this.isProcessing,
  }) : super(key: key);

  void _navigateScreen() async {
    String? _afterLoginRoute;

    if (Get.parameters.containsKey('then')) {
      _afterLoginRoute = Get.parameters['then'];
    }
    if (openDashboardTab(_afterLoginRoute)) return;
    if (_afterLoginRoute != null) {
      // "1"/"2" are DashboardController tab indices (Favorites/Cart) that
      // redirect here when a signed-out user taps a gated tab - not a real
      // route name. Anything else is a real route path.
      if (_afterLoginRoute == "1" || _afterLoginRoute == "2") {
        Get.find<DashboardController>()
            .changeTab(int.tryParse(_afterLoginRoute)!);
        Get.back();
      } else {
        Get.back();
      }
    } else {
      Get.offNamed(Routes.DASHBOARD);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Required by App Store Guideline 4.8: any app offering third-party
        // social login (Google/Facebook below) must offer Sign in with
        // Apple as an equally prominent option - listed first per Apple's
        // own HIG guidance for that reason.
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: _buildButton(
            context,
            onPressed: () async {
              isProcessing(true);
              await controller.globalLogin(loginby: "apple").then(
                (_response) {
                  isProcessing(_response);
                  if (_response) {
                    _navigateScreen();
                  }
                },
              );
            },
            icon: 'assets/icons/apple.png',
            label: 'Continue with Apple'.tr,
            apple: true,
          ),
        ),
        Visibility(
          // Facebook login isn't configured in this project yet - hidden so
          // there's no dead tap target. Re-enable once Facebook app
          // credentials are set up in the Firebase console.
          visible: false,
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _buildButton(
              context,
              onPressed: () async {
                isProcessing(true);
                await controller.globalLogin(loginby: "facebook").then(
                  (_response) {
                    isProcessing(_response);
                    if (_response) {
                      _navigateScreen();
                    }
                  },
                );
              },
              icon: 'assets/icons/facebook.png',
              label: 'Continue with Facebook'.tr,
            ),
          ),
        ),
        _buildButton(
          context,
          onPressed: () async {
            isProcessing(true);
            await controller.globalLogin(loginby: "google").then(
              (_response) {
                isProcessing(_response);
                if (_response) {
                  _navigateScreen();
                }
              },
            );
          },
          icon: 'assets/icons/google.png',
          label: 'Continue with Google'.tr,
        ),
      ],
    );
  }
}

Widget _buildButton(
  BuildContext context, {
  required VoidCallback onPressed,
  required String icon,
  required String label,
  bool apple = false,
}) {
  return SizedBox(
    width: double.infinity,
    child: OutlinedButton.icon(
      onPressed: onPressed,
      // Apple's white button style: black text on white, black outline.
      style: apple
          ? OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              side: const BorderSide(color: Colors.black),
            )
          : null,
      icon: Image.asset(icon, scale: 1, width: 20, height: 20),
      label: Text(label),
    ),
  );
}
