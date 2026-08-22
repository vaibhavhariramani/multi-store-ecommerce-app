import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vds_ecom/app/modules/utils/responsive.dart';
import 'package:vds_ecom/app/modules/utils/wrapper_files/scroll_wrapper.dart';
import 'package:vds_ecom/app/routes/app_pages.dart';
import 'package:vds_ecom/services/user_service.dart';
import 'package:vds_ecom/themes/app_theme.dart';
import 'package:vds_ecom/widgets/custom_appbar.dart';
import 'package:vds_ecom/widgets/detail_page_bottom_bar.dart';
import 'package:vds_ecom/widgets/profile_image.dart';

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
                    Text('Order history'.tr, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    const _OrderHistory(),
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

/// Every order this customer has ever placed, across every shop - the
/// marketplace and any merchant's storefront both write to the same
/// `OnlineOrders` collection (see CartController.placeOrder), so this list
/// is naturally cross-store already.
class _OrderHistory extends StatelessWidget {
  const _OrderHistory();

  @override
  Widget build(BuildContext context) {
    final String uid = UserService.to.firebaseUser.value?.uid ?? '';
    if (uid.isEmpty) return const SizedBox.shrink();
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('OnlineOrders')
          .where('customerUid', isEqualTo: uid)
          .snapshots(),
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
          children: orders.map((QueryDocumentSnapshot<Map<String, dynamic>> order) {
            return _OrderTile(order: order);
          }).toList(),
        );
      },
    );
  }
}

class _OrderTile extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> order;
  const _OrderTile({required this.order});

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> data = order.data();
    final Timestamp? date = data['dateOfOrder'] as Timestamp?;
    final double total = (data['total'] as num?)?.toDouble() ?? 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: ListTile(
        title: Text('Order #${order.id.substring(0, order.id.length > 8 ? 8 : order.id.length)}'),
        subtitle: Text(
          '${_titleCase(data['status'])} - ${date == null ? 'Processing'.tr : DateFormat.yMMMd().format(date.toDate())}',
        ),
        trailing: Text('${total.toStringAsFixed(2)} ${data['currencyType'] ?? ''}'),
        onTap: () =>
            Get.toNamed(Routes.ORDER_DETAILS.replaceFirst(':orderId', order.id)),
      ),
    );
  }
}

String _titleCase(dynamic value) {
  final String text = (value ?? 'placed').toString().replaceAll('_', ' ');
  return text.isEmpty ? 'Placed' : '${text[0].toUpperCase()}${text.substring(1)}';
}
