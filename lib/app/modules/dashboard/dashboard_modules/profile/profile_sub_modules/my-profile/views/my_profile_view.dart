import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/address/address_form_dialog.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/responsive.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/wrapper_files/scroll_wrapper.dart';
import 'package:multi_store_ecommerce_app/app/routes/app_pages.dart';
import 'package:multi_store_ecommerce_app/models/Address.dart';
import 'package:multi_store_ecommerce_app/services/address_service.dart';
import 'package:multi_store_ecommerce_app/services/user_service.dart';
import 'package:multi_store_ecommerce_app/themes/app_theme.dart';
import 'package:multi_store_ecommerce_app/widgets/components/cards/order_card.dart';
import 'package:multi_store_ecommerce_app/widgets/custom_appbar.dart';
import 'package:multi_store_ecommerce_app/widgets/detail_page_bottom_bar.dart';
import 'package:multi_store_ecommerce_app/widgets/profile_image.dart';

import '../controllers/my_profile_controller.dart';

class MyProfileView extends GetView<MyProfileController> {
  const MyProfileView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ScrollWrapper(
        appBar: const CustomAppBar(
          currentPage: Routes.MY_PROFILE,
          title: 'Edit Profile',
        ),
        bottomNavigationBar: const DetailPageBottomBar(),
        slivers: [
          SliverMaxWidthBox(
            maxWidth: 560,
            sliver: SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Stack(
                        children: [
                          ProfileImage(image: controller.photoUrl.value, radius: 48),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Material(
                              color: Theme.of(context).colorScheme.primary,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: controller.isUploadingPhoto.value
                                    ? null
                                    : controller.changePhoto,
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: controller.isUploadingPhoto.value
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.camera_alt,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text('Full Name'.tr, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    TextField(
                      controller: controller.nameController,
                      decoration: InputDecoration(hintText: 'Your name'.tr),
                    ),
                    const SizedBox(height: 16),
                    if ((controller.user?.email ?? '').isNotEmpty) ...[
                      Text('Email'.tr, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(
                        controller.user!.email!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                    ],
                    Text('Phone'.tr, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    TextField(
                      controller: controller.phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(hintText: 'Phone number'.tr),
                    ),
                    const SizedBox(height: 16),
                    Text('Delivery address'.tr, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    TextField(
                      controller: controller.addressController,
                      maxLines: 3,
                      decoration: InputDecoration(hintText: 'Address'.tr),
                    ),
                    const SizedBox(height: 28),
                    ElevatedButton(
                      onPressed: controller.isSaving.value
                          ? null
                          : () async {
                              final bool success = await controller.save();
                              if (success) Get.back();
                            },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: controller.isSaving.value
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text('Save Changes'.tr),
                      ),
                    ),
                    const SizedBox(height: 36),
                    const Divider(),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Delivery addresses'.tr, style: Theme.of(context).textTheme.titleLarge),
                        TextButton.icon(
                          icon: const Icon(Icons.add),
                          label: Text('Add'.tr),
                          onPressed: () => showAddressFormDialog(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const _AddressBook(),
                    const SizedBox(height: 36),
                    const Divider(),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Recent orders'.tr, style: Theme.of(context).textTheme.titleLarge),
                        TextButton(
                          onPressed: () => Get.toNamed(Routes.ORDERS),
                          child: Text('View all'.tr),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const _RecentOrders(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// This customer's saved delivery addresses (Users/{uid}/Addresses) - add,
/// edit, delete and set-default, reused as-is by the cart's address picker.
class _AddressBook extends StatelessWidget {
  const _AddressBook();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final List<Address> addresses = AddressService.to.addresses;
      if (addresses.isEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text('No saved addresses yet.'.tr),
        );
      }
      return Column(
        children: addresses.map((Address a) => _AddressTile(address: a)).toList(),
      );
    });
  }
}

class _AddressTile extends StatelessWidget {
  final Address address;
  const _AddressTile({required this.address});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: address.isDefault
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).dividerColor,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(address.label, style: Theme.of(context).textTheme.titleMedium),
                    if (address.isDefault) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Text(
                          'Default'.tr,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(address.fullAddress, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 2),
                Text(address.phone, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (String action) async {
              switch (action) {
                case 'default':
                  await AddressService.to.setDefault(address.id);
                  break;
                case 'edit':
                  await showAddressFormDialog(context, existing: address);
                  break;
                case 'delete':
                  await AddressService.to.deleteAddress(address.id);
                  break;
              }
            },
            itemBuilder: (BuildContext context) => [
              if (!address.isDefault)
                PopupMenuItem(value: 'default', child: Text('Set as default'.tr)),
              PopupMenuItem(value: 'edit', child: Text('Edit'.tr)),
              PopupMenuItem(value: 'delete', child: Text('Delete'.tr)),
            ],
          ),
        ],
      ),
    );
  }
}

/// The 3 most recent orders (across every shop - marketplace and any
/// merchant's storefront both write to the same `OnlineOrders` collection),
/// with a "View all" link to the dedicated Orders screen for the rest -
/// keeps this already-long profile page from growing without bound as a
/// customer places more orders.
class _RecentOrders extends StatefulWidget {
  const _RecentOrders();

  @override
  State<_RecentOrders> createState() => _RecentOrdersState();
}

class _RecentOrdersState extends State<_RecentOrders> {
  static const int _limit = 3;

  // Created once per State. Building a fresh `.snapshots()` inside build()
  // hands StreamBuilder a new stream on every rebuild, which tears down and
  // re-opens the Firestore listener and re-reads the whole order history.
  Stream<QuerySnapshot<Map<String, dynamic>>>? _ordersStream;

  @override
  void initState() {
    super.initState();
    final String uid = UserService.to.firebaseUser.value?.uid ?? '';
    if (uid.isNotEmpty) {
      _ordersStream = FirebaseFirestore.instance
          .collection('OnlineOrders')
          .where('customerUid', isEqualTo: uid)
          .snapshots();
    }
  }

  @override
  Widget build(BuildContext context) {
    final Stream<QuerySnapshot<Map<String, dynamic>>>? stream = _ordersStream;
    if (stream == null) return const SizedBox.shrink();
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: stream,
      builder: (BuildContext context, AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot) {
        if (snapshot.hasError) {
          return Text('Unable to load order history. Please try again.'.tr);
        }
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final List<QueryDocumentSnapshot<Map<String, dynamic>>> orders =
            List<QueryDocumentSnapshot<Map<String, dynamic>>>.of(snapshot.data!.docs)
              ..sort((QueryDocumentSnapshot<Map<String, dynamic>> a,
                  QueryDocumentSnapshot<Map<String, dynamic>> b) {
                final Timestamp? aDate = a.data()['dateOfOrder'] as Timestamp?;
                final Timestamp? bDate = b.data()['dateOfOrder'] as Timestamp?;
                return (bDate?.millisecondsSinceEpoch ?? 0)
                    .compareTo(aDate?.millisecondsSinceEpoch ?? 0);
              });
        if (orders.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text('You have not placed any orders yet.'.tr),
          );
        }
        return Column(
          children: orders.take(_limit).map((QueryDocumentSnapshot<Map<String, dynamic>> order) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OrderCard(
                orderId: order.id,
                data: order.data(),
                onTap: () => Get.toNamed(Routes.ORDER_DETAILS.replaceFirst(':orderId', order.id)),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
