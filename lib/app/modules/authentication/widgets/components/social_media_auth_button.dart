import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../services/user_service.dart';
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Visibility(
          // visible: Platform.isIOS,
          visible: false,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildButton(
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
              ),
              SizedBox(
                width: Get.width * 0.15,
              ),
            ],
          ),
        ),
        Visibility(
          // Facebook login isn't configured in this project yet - hidden so
          // there's no dead tap target. Re-enable once Facebook app
          // credentials are set up in the Firebase console.
          visible: false,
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
          ),
        ),
        Visibility(
          visible: true,
          child: _buildButton(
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
          ),
        ),
        Visibility(
          visible: true,
          child: _buildButton(
            context,
            icon: !authController.mobileloginbool.value
                ? 'assets/icons/ic_call.png'
                : 'assets/icons/ic_email.png',
            tintForDarkMode: true,
            onPressed: () async {
              print("mobile login button is pressed");
              // isProcessing(true);
              // await controller.globalLogin(loginby: "facebook").then(
              //   (_response) {
              //     isProcessing(_response);
              //     if (_response) {
              //       _navigateScreen();
              //     }
              //   },
              // );

              // Toggle the mobileloginbool variable
              authController.mobileloginbool.toggle().obs;
              print(
                  "authController.mobileloginbool value now is ${authController.mobileloginbool.value}");
            },
          ),
        ),
      ],
    );
  }
}

Widget _buildButton(
  BuildContext context, {
  required VoidCallback onPressed,
  required String icon,
  bool tintForDarkMode = false,
}) {
  return Material(
    shape: CircleBorder(side: BorderSide(color: Theme.of(context).dividerColor)),
    color: Theme.of(context).cardColor,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onPressed,
      customBorder: const CircleBorder(),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: ColorFiltered(
          // The call/email icon assets are plain black glyphs with no
          // theme-aware tint of their own, so they disappear against a
          // dark card background unless recolored here. Brand logos
          // (Google) must stay untouched, hence tintForDarkMode.
          colorFilter: tintForDarkMode && Get.isDarkMode
              ? const ColorFilter.mode(Colors.white, BlendMode.srcIn)
              : const ColorFilter.mode(Colors.transparent, BlendMode.dst),
          child: Image.asset(icon, scale: 1, width: 24, height: 24),
        ),
      ),
    ),
  );
}
