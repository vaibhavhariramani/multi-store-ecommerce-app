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
    Get.log("2" + _afterLoginRoute.toString());
    if (_afterLoginRoute != null) {
      if (_afterLoginRoute == "2" || _afterLoginRoute == "3") {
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
  return GestureDetector(
    onTap: onPressed,
    child: Material(
      shape: const CircleBorder(),
      color: Theme.of(context).brightness == Brightness.dark
          ? CardTheme.of(context).color
          : Colors.transparent,
      elevation: 2,
      type: Get.isDarkMode ? MaterialType.card : MaterialType.canvas,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: Get.isDarkMode
              ? null
              : const LinearGradient(
                  colors: [LightColors.ice_blue_two, LightColors.ice_blue_two],
                  stops: [0, 1],
                  begin: Alignment(-0.67, -0.74),
                  end: Alignment(0.67, 0.74),
                ),
          boxShadow: Get.isDarkMode
              ? null
              : const [
                  BoxShadow(
                    color: LightColors.white_57,
                    offset: Offset(0, -19),
                    blurRadius: 72,
                    spreadRadius: 0,
                  ),
                  BoxShadow(
                    color: LightColors.white_15,
                    offset: Offset(4, 4),
                    blurRadius: 4,
                    spreadRadius: 0,
                  )
                ],
        ),
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(Get.width * 0.02),
            child: ColorFiltered(
              // The call/email icon assets are plain black glyphs with no
              // theme-aware tint of their own, so they disappear against a
              // dark card background unless recolored here. Brand logos
              // (Google) must stay untouched, hence tintForDarkMode.
              colorFilter: tintForDarkMode && Get.isDarkMode
                  ? const ColorFilter.mode(Colors.white, BlendMode.srcIn)
                  : const ColorFilter.mode(Colors.transparent, BlendMode.dst),
              child: Image.asset(
                icon,
                scale: 1,
                width: 30,
                height: 30,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
