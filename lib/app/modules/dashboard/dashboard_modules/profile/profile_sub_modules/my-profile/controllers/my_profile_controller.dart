import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:multi_store_ecommerce_app/models/Users.dart';
import 'package:multi_store_ecommerce_app/services/data_service.dart';
import 'package:multi_store_ecommerce_app/services/user_service.dart';

class MyProfileController extends GetxController {
  final UserService _userService = UserService.to;
  final DataService _dataService = DataService.to;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final RxBool isSaving = false.obs;
  final RxBool isUploadingPhoto = false.obs;
  final RxString photoUrl = ''.obs;

  Users? get user => _userService.amplifyUser.value;

  @override
  void onInit() {
    nameController.text = user?.fullName ?? '';
    phoneController.text = user?.phone ?? '';
    addressController.text = user?.address ?? '';
    photoUrl.value = user?.photoUrl ?? '';
    super.onInit();
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.onClose();
  }

  Future<void> changePhoto() async {
    if (user == null) return;
    isUploadingPhoto(true);
    try {
      final String url = await _dataService.uploadImage(user!.id);
      if (url.isNotEmpty) {
        photoUrl.value = url;
      }
    } finally {
      isUploadingPhoto(false);
    }
  }

  Future<bool> save() async {
    if (user == null) return false;
    final String name = nameController.text.trim();
    if (name.isEmpty) return false;
    isSaving(true);
    try {
      return await _userService.updateData(
        id: user!.id,
        fullName: name,
        photoUrl: photoUrl.value.isEmpty ? null : photoUrl.value,
        phone: phoneController.text.trim(),
        address: addressController.text.trim(),
      );
    } finally {
      isSaving(false);
    }
  }
}
