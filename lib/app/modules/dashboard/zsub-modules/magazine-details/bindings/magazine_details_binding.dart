import 'package:get/get.dart';

import '../controllers/magazine_details_controller.dart';

class MagazineDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MagazineDetailsController>(
      () => MagazineDetailsController(),
    );
  }
}
