import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';
import 'package:location/location.dart';

import '../../../../../../models/Address.dart';
import '../../../../../../services/address_service.dart';
import '../../../../../../services/location_service.dart';
import '../../../../../../themes/app_theme.dart';
import '../../../../../routes/app_pages.dart';
import '../../../address/address_form_dialog.dart';
import '../../controllers/pick_location_controller.dart';

/// Opened from Home's location pin / "Pick address" row. Previously offered
/// only Auto/Manual/Map - a customer's own saved addresses (the same ones
/// used for cart delivery) never showed up here at all, so switching to a
/// saved address meant re-picking it from scratch every time. Now leads
/// with that list, same as the cart's own address picker.
class SelectLocationDialog extends StatelessWidget {
  const SelectLocationDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Select location'.tr, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Choose a saved address, or pick a new one.'.tr,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                if (AddressService.to.addresses.isNotEmpty) ...[
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: Get.height * 0.32),
                    child: SingleChildScrollView(
                      child: Column(
                        children: AddressService.to.addresses
                            .map((Address a) => _AddressTile(address: a))
                            .toList(),
                      ),
                    ),
                  ),
                  const Divider(height: AppSpacing.lg),
                ],
                _ActionRow(
                  icon: IconlyLight.location,
                  label: 'Use my current location'.tr,
                  onTap: () => _pickLocation(mode: LocationPickerType.Auto),
                ),
                _ActionRow(
                  icon: Icons.edit_location_alt_outlined,
                  label: 'Enter location manually'.tr,
                  onTap: () => _pickLocation(mode: LocationPickerType.Manual),
                ),
                _ActionRow(
                  icon: Icons.map_outlined,
                  label: 'Pick on map'.tr,
                  onTap: () => _pickLocation(mode: LocationPickerType.Map),
                ),
                _ActionRow(
                  icon: Icons.add_location_alt_outlined,
                  label: 'Add new address'.tr,
                  onTap: () async {
                    Get.back();
                    await showAddressFormDialog(context, makeDefault: true);
                    final Address? added = AddressService.to.addresses.lastOrNull;
                    if (added != null) _applyAddress(added);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void _pickLocation({required LocationPickerType mode}) {
    if (Get.isDialogOpen ?? false) Get.back();
    Get.toNamed(Routes.PICK_LOCATION, arguments: {'mode': mode});
  }

  /// Same effect as picking this address in the map picker or cart's own
  /// address dialog - updates the live location (so nearby-shop distance
  /// queries re-run against it) and makes it the default going forward.
  static Future<void> _applyAddress(Address address) async {
    // setDefault must land BEFORE currentLocation changes - the latter
    // fires HomeController's location listener synchronously, which reads
    // AddressService.defaultAddress to decide what's "nearby". Do it the
    // other way around and that read races the (async) default-address
    // write and picks up the address being switched away FROM, so nothing
    // on Home visibly updates even though the pick "succeeded".
    await AddressService.to.setDefault(address.id);
    if (address.latitude != null && address.longitude != null) {
      LocationService.to.currentLocation(
        LocationData.fromMap(<String, dynamic>{
          'latitude': address.latitude,
          'longitude': address.longitude,
        }),
      );
    }
    LocationService.to.selectedAddress(address.fullAddress);
  }
}

class _AddressTile extends StatelessWidget {
  final Address address;
  const _AddressTile({required this.address});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: () {
        Get.back();
        SelectLocationDialog._applyAddress(address);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              address.isDefault ? IconlyBold.location : IconlyLight.location,
              size: 18,
              color: address.isDefault
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).disabledColor,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(address.label, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    address.fullAddress,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ActionRow({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 10),
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
