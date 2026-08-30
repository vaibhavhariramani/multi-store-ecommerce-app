import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../models/Address.dart';
import 'user_service.dart';

class AddressService extends GetxService {
  static AddressService get to => Get.find<AddressService>();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final UserService _userService = UserService.to;

  final RxList<Address> addresses = RxList<Address>();
  final RxBool isLoading = false.obs;

  CollectionReference<Map<String, dynamic>> _addressesCollection(String uid) =>
      _firestore.collection('Users').doc(uid).collection('Addresses');

  Address? get defaultAddress => addresses.firstWhereOrNull((Address a) => a.isDefault) ??
      (addresses.isEmpty ? null : addresses.first);

  @override
  void onInit() {
    ever(_userService.firebaseUser, (User? user) {
      if (user == null) {
        addresses.clear();
      } else {
        _load(user.uid);
      }
    });
    final User? current = _userService.firebaseUser.value;
    if (current != null) _load(current.uid);
    super.onInit();
  }

  Future<void> _load(String uid) async {
    isLoading(true);
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot =
          await _addressesCollection(uid).get();
      addresses.assignAll(
        snapshot.docs
            .map((doc) => Address.fromJson(doc.data(), id: doc.id))
            .toList(),
      );
    } catch (e) {
      Get.log('AddressService._load error: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<bool> addAddress({
    required String label,
    required String fullAddress,
    required String phone,
    double? latitude,
    double? longitude,
    bool makeDefault = false,
  }) async {
    final String? uid = _userService.amplifyUser.value?.id;
    if (uid == null) return false;

    try {
      final bool shouldBeDefault = makeDefault || addresses.isEmpty;
      final DocumentReference<Map<String, dynamic>> ref =
          _addressesCollection(uid).doc();
      final Address newAddress = Address(
        id: ref.id,
        label: label,
        fullAddress: fullAddress,
        phone: phone,
        latitude: latitude,
        longitude: longitude,
        isDefault: shouldBeDefault,
      );

      if (shouldBeDefault) {
        await _clearExistingDefault(uid);
        addresses.assignAll(addresses.map((a) => a.copyWith(isDefault: false)).toList());
      }
      await ref.set(newAddress.toJson());
      addresses.add(newAddress);
      return true;
    } catch (e) {
      Get.log('AddressService.addAddress error: $e');
      return false;
    }
  }

  Future<bool> updateAddress(
    String addressId, {
    required String label,
    required String fullAddress,
    required String phone,
    double? latitude,
    double? longitude,
  }) async {
    final String? uid = _userService.amplifyUser.value?.id;
    if (uid == null) return false;

    try {
      await _addressesCollection(uid).doc(addressId).update({
        'label': label,
        'fullAddress': fullAddress,
        'phone': phone,
        'latitude': latitude,
        'longitude': longitude,
      });
      final int index = addresses.indexWhere((a) => a.id == addressId);
      if (index >= 0) {
        addresses[index] = addresses[index].copyWith(
          label: label,
          fullAddress: fullAddress,
          phone: phone,
          latitude: latitude,
          longitude: longitude,
        );
        addresses.refresh();
      }
      return true;
    } catch (e) {
      Get.log('AddressService.updateAddress error: $e');
      return false;
    }
  }

  Future<bool> deleteAddress(String addressId) async {
    final String? uid = _userService.amplifyUser.value?.id;
    if (uid == null) return false;

    try {
      await _addressesCollection(uid).doc(addressId).delete();
      final bool wasDefault =
          addresses.firstWhereOrNull((a) => a.id == addressId)?.isDefault ?? false;
      addresses.removeWhere((a) => a.id == addressId);
      if (wasDefault && addresses.isNotEmpty) {
        await setDefault(addresses.first.id);
      }
      return true;
    } catch (e) {
      Get.log('AddressService.deleteAddress error: $e');
      return false;
    }
  }

  Future<bool> setDefault(String addressId) async {
    final String? uid = _userService.amplifyUser.value?.id;
    if (uid == null) return false;

    try {
      await _clearExistingDefault(uid);
      await _addressesCollection(uid).doc(addressId).update({'isDefault': true});
      addresses.assignAll(
        addresses.map((a) => a.copyWith(isDefault: a.id == addressId)).toList(),
      );
      return true;
    } catch (e) {
      Get.log('AddressService.setDefault error: $e');
      return false;
    }
  }

  Future<void> _clearExistingDefault(String uid) async {
    final List<Address> currentDefaults = addresses.where((a) => a.isDefault).toList();
    if (currentDefaults.isEmpty) return;
    final WriteBatch batch = _firestore.batch();
    for (final Address a in currentDefaults) {
      batch.update(_addressesCollection(uid).doc(a.id), {'isDefault': false});
    }
    await batch.commit();
  }
}
