import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SliverBottomSpacer extends StatelessWidget {
  const SliverBottomSpacer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Get.mediaQuery.viewInsets.bottom == 0.0
          ? SizedBox(
              height: kBottomNavigationBarHeight + Get.height * 0.03,
            )
          : SizedBox(
              height: Get.height * 0.03,
            ),
    );
  }
}
