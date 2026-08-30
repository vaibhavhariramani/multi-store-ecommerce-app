import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../models/Address.dart';
import '../../../../services/address_service.dart';
import '../../../../services/location_service.dart';
import '../../../routes/app_pages.dart';
import '../pick_location/controllers/pick_location_controller.dart';

/// Add/edit dialog for one saved delivery address - full address text plus
/// an optional map-picked lat/lng (via the existing PickLocationView in its
/// `Map` mode). Returns true if the address was saved.
Future<bool> showAddressFormDialog(
  BuildContext context, {
  Address? existing,
  double? prefillLatitude,
  double? prefillLongitude,
  String? prefillAddress,
  bool makeDefault = false,
}) async {
  final TextEditingController labelController =
      TextEditingController(text: existing?.label ?? 'Home');
  final TextEditingController addressController =
      TextEditingController(text: existing?.fullAddress ?? prefillAddress ?? '');
  final TextEditingController phoneController =
      TextEditingController(text: existing?.phone ?? '');
  double? latitude = existing?.latitude ?? prefillLatitude;
  double? longitude = existing?.longitude ?? prefillLongitude;

  final bool? saved = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return AlertDialog(
            title: Text(existing == null ? 'Add address'.tr : 'Edit address'.tr),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: labelController,
                    decoration: InputDecoration(hintText: 'Label (Home, Work...)'.tr),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(hintText: 'Phone number'.tr),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: addressController,
                    maxLines: 3,
                    decoration: InputDecoration(hintText: 'Full address'.tr),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      icon: const Icon(Icons.map_outlined),
                      label: Text(
                        latitude != null
                            ? 'Location pinned on map ✓'.tr
                            : 'Pick location on map'.tr,
                      ),
                      onPressed: () async {
                        await Get.toNamed(
                          Routes.PICK_LOCATION,
                          arguments: {'mode': LocationPickerType.Map},
                        );
                        final loc = LocationService.to.currentLocation.value;
                        if (loc?.latitude != null && loc?.longitude != null) {
                          setState(() {
                            latitude = loc!.latitude;
                            longitude = loc.longitude;
                            if (addressController.text.trim().isEmpty &&
                                LocationService.to.selectedAddress.value.isNotEmpty) {
                              addressController.text =
                                  LocationService.to.selectedAddress.value;
                            }
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text('Cancel'.tr),
              ),
              ElevatedButton(
                onPressed: () async {
                  final String label =
                      labelController.text.trim().isEmpty ? 'Home' : labelController.text.trim();
                  final String fullAddress = addressController.text.trim();
                  final String phone = phoneController.text.trim();
                  if (fullAddress.isEmpty || phone.isEmpty) return;

                  bool ok;
                  if (existing == null) {
                    ok = await AddressService.to.addAddress(
                      label: label,
                      fullAddress: fullAddress,
                      phone: phone,
                      latitude: latitude,
                      longitude: longitude,
                      makeDefault: makeDefault,
                    );
                  } else {
                    ok = await AddressService.to.updateAddress(
                      existing.id,
                      label: label,
                      fullAddress: fullAddress,
                      phone: phone,
                      latitude: latitude,
                      longitude: longitude,
                    );
                    if (ok && makeDefault) {
                      await AddressService.to.setDefault(existing.id);
                    }
                  }
                  if (!dialogContext.mounted) return;
                  Navigator.of(dialogContext).pop(ok);
                },
                child: Text('Save'.tr),
              ),
            ],
          );
        },
      );
    },
  );

  labelController.dispose();
  addressController.dispose();
  phoneController.dispose();
  return saved ?? false;
}
