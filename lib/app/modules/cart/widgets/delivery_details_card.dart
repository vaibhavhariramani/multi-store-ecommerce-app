import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';

import '../../../../models/Address.dart';
import '../../../../services/address_service.dart';
import '../../../../services/location_service.dart';
import '../../../../themes/app_theme.dart';
import '../../../routes/app_pages.dart';
import '../../utils/address/address_form_dialog.dart';
import '../../utils/pick_location/controllers/pick_location_controller.dart';
import '../controllers/cart_controller.dart';

/// Delivery address + phone selector - shared by the marketplace cart
/// (CartView) and every storefront's own cart view (StorefrontCartView).
/// Both read/write the same CartController.deliveryAddress/deliveryPhone
/// (see CartController.placeOrder), so one widget keeps both in sync
/// instead of maintaining two copies of this dialog.
class DeliveryDetailsCard extends StatelessWidget {
  const DeliveryDetailsCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final CartController controller = CartController.to;
    return Obx(() {
      final bool hasDetails = controller.hasDeliveryDetails;
      return InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: () => showDeliveryDetailsDialog(context),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Row(
            children: [
              Icon(
                IconlyLight.location,
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Delivery details'.tr,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasDetails
                          ? '${controller.deliveryAddress.value} · ${controller.deliveryPhone.value}'
                          : 'Add delivery address & phone'.tr,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: hasDetails
                                ? null
                                : Theme.of(context).colorScheme.primary,
                          ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Theme.of(context).disabledColor,
                size: 20,
              ),
            ],
          ),
        ),
      );
    });
  }
}

Future<bool?> showDeliveryDetailsDialog(BuildContext context) {
  final CartController controller = CartController.to;

  return showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text('Delivery details'.tr),
        content: SizedBox(
          width: double.maxFinite,
          child: Obx(() {
            final List<Address> addresses = AddressService.to.addresses;
            if (addresses.isEmpty) {
              return _ManualAddressForm(
                onSaved: () => Navigator.of(dialogContext).pop(true),
              );
            }
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...addresses.map(
                    (Address a) => RadioListTile<String>(
                      value: a.id,
                      groupValue: controller.selectedAddressId.value,
                      title: Text(a.label),
                      subtitle: Text(
                        '${a.fullAddress}\n${a.phone}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      isThreeLine: true,
                      onChanged: (String? id) {
                        controller.selectAddress(a);
                        // Whichever address the customer picks here becomes
                        // their new default, so it's pre-selected next time
                        // too (across every store's cart, and My Profile).
                        AddressService.to.setDefault(a.id);
                        Navigator.of(dialogContext).pop(true);
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    icon: const Icon(Icons.map_outlined),
                    label: Text('Pick location on map'.tr),
                    onPressed: () => _pickOnMapThenAdd(context, controller),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.add),
                    label: Text('Add new address'.tr),
                    onPressed: () async {
                      final bool added =
                          await showAddressFormDialog(context, makeDefault: true);
                      if (added && AddressService.to.addresses.isNotEmpty) {
                        controller.selectAddress(AddressService.to.addresses.last);
                      }
                    },
                  ),
                ],
              ),
            );
          }),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text('Cancel'.tr),
          ),
        ],
      );
    },
  );
}

/// Called right before placing an order. If the customer already has a
/// default delivery address selected, confirms they still want it shipped
/// there - with one tap each to switch to a different saved address or add
/// a brand new one - instead of silently reusing whatever was picked last.
/// If nothing is selected yet, falls straight through to the picker.
Future<bool> confirmDeliveryAddressForOrder(BuildContext context) async {
  final CartController controller = CartController.to;
  if (!controller.hasDeliveryDetails) {
    final bool? picked = await showDeliveryDetailsDialog(context);
    return picked == true;
  }

  final String? choice = await showDialog<String>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text('Confirm delivery address'.tr),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ship this order to your default address:'.tr,
                style: Theme.of(dialogContext).textTheme.bodySmall),
            const SizedBox(height: 8),
            Text(
              controller.deliveryAddress.value,
              style: Theme.of(dialogContext).textTheme.bodyMedium,
            ),
            const SizedBox(height: 2),
            Text(
              controller.deliveryPhone.value,
              style: Theme.of(dialogContext).textTheme.bodyMedium,
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop('cancel'),
            child: Text('Cancel'.tr),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop('change'),
            child: Text('Change address'.tr),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop('ship'),
            child: Text('Ship here'.tr),
          ),
        ],
      );
    },
  );

  if (choice == 'ship') return true;
  if (choice == 'change') {
    if (!context.mounted) return false;
    // Same picker as above - select an existing saved address, pick a new
    // one on the map, or add one manually; each path already sets the
    // resulting address as default.
    final bool? picked = await showDeliveryDetailsDialog(context);
    return picked == true;
  }
  return false;
}

/// One-tap shortcut: open the map picker directly, then hand the picked
/// lat/lng/address straight into the add-address form pre-filled, instead
/// of requiring "Add new address" -> "Pick location on map" as two steps.
Future<void> _pickOnMapThenAdd(BuildContext context, CartController controller) async {
  await Get.toNamed(
    Routes.PICK_LOCATION,
    arguments: {'mode': LocationPickerType.Map},
  );
  final loc = LocationService.to.currentLocation.value;
  if (loc?.latitude == null || loc?.longitude == null) return;
  if (!context.mounted) return;

  final bool added = await showAddressFormDialog(
    context,
    prefillLatitude: loc!.latitude,
    prefillLongitude: loc.longitude,
    prefillAddress: LocationService.to.selectedAddress.value,
    makeDefault: true,
  );
  if (added && AddressService.to.addresses.isNotEmpty) {
    controller.selectAddress(AddressService.to.addresses.last);
  }
}

class _ManualAddressForm extends StatelessWidget {
  final VoidCallback onSaved;
  const _ManualAddressForm({required this.onSaved});

  @override
  Widget build(BuildContext context) {
    final CartController controller = CartController.to;
    final TextEditingController addressController =
        TextEditingController(text: controller.deliveryAddress.value);
    final TextEditingController phoneController =
        TextEditingController(text: controller.deliveryPhone.value);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'No saved addresses yet - pick one on the map, or enter one below just for this order.'
              .tr,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          icon: const Icon(Icons.map_outlined),
          label: Text('Pick location on map'.tr),
          onPressed: () => _pickOnMapThenAdd(context, controller),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: addressController,
          maxLines: 3,
          decoration: InputDecoration(hintText: 'Delivery address'.tr),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(hintText: 'Phone number'.tr),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () async {
            final String address = addressController.text.trim();
            final String phone = phoneController.text.trim();
            if (address.isEmpty || phone.isEmpty) return;

            // Saved (not just applied to this order) so it becomes the
            // customer's default going forward, same as every other path
            // into this dialog.
            final bool ok = await AddressService.to.addAddress(
              label: 'Home',
              fullAddress: address,
              phone: phone,
              makeDefault: true,
            );
            if (ok && AddressService.to.addresses.isNotEmpty) {
              controller.selectAddress(AddressService.to.addresses.last);
            }
            onSaved();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text('Use this address'.tr),
          ),
        ),
      ],
    );
  }
}
