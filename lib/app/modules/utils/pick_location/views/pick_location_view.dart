import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/pick_location_controller.dart';

class PickLocationView extends GetView<PickLocationController> {
  const PickLocationView({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PickLocationView'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          'PickLocationView is working',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
