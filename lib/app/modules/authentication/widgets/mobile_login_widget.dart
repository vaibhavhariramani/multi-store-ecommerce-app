import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/authentication_controller.dart';

class MobileLoginWidget extends GetWidget<AuthenticationController> {
  const MobileLoginWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter();
  }
}
