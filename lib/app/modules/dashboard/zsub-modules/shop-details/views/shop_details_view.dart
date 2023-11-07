import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/shop_details_controller.dart';

class ShopDetailsView extends GetView<ShopDetailsController> {
  const ShopDetailsView({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ShopDetailsView'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          'ShopDetailsView is working',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
