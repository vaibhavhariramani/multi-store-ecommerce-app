import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../../../../themes/app_theme.dart';
import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    // Accessing `controller` here (via GetView) is what lazily instantiates
    // SplashController and runs its onInit() session check exactly once -
    // calling controller.onInit() explicitly (as this used to) re-ran that
    // check, and any redirect it triggers, on every rebuild of this widget.
    controller;
    return Scaffold(
      backgroundColor: AppTheme.brandSeed,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/icons/logo.png',
              width: 96,
              height: 96,
            ),
            const SizedBox(height: 20),
            const Text(
              "Local Bazaar",
              style: TextStyle(
                fontSize: 32,
                color: Colors.white,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
