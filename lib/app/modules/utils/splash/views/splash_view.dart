import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    controller.onInit();
    return Scaffold(
      body: Center(
        child: Image.asset(
          "assets/icons/logo.png",
          scale: 3,
          fit: BoxFit.none,
        ),
      ),
    );
  }
}
