import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/sub_menu_controller.dart';

class SubMenuView extends GetView<SubMenuController> {
  const SubMenuView({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SubMenuView'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          'SubMenuView is working',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
