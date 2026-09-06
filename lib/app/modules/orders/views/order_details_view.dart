import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../constants/order_status.dart';
import '../../../../services/user_service.dart';
import '../../../routes/app_pages.dart';
import '../../utils/responsive.dart';
import '../../utils/wrapper_files/scroll_wrapper.dart';
import '../../../../widgets/custom_appbar.dart';

/// One order's full detail - reachable from My Profile's order history,
/// regardless of whether the order was placed via the marketplace or a
/// merchant's own storefront (both write to the same `OnlineOrders`
/// collection). Not store-scoped/store-themed - this is a general
/// customer-account page.
class OrderDetailsView extends StatelessWidget {
  const OrderDetailsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String orderId = Get.parameters['orderId'] ?? '';
    return ScrollWrapper(
      appBar: const CustomAppBar(currentPage: Routes.ORDER_DETAILS, title: 'Order details'),
      slivers: [
        SliverMaxWidthBox(
          maxWidth: 720,
          sliver: SliverToBoxAdapter(
            child: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              future: FirebaseFirestore.instance.collection('OnlineOrders').doc(orderId).get(),
              builder: (BuildContext context, AsyncSnapshot<DocumentSnapshot<Map<String, dynamic>>> snapshot) {
                if (!snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.all(48),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final DocumentSnapshot<Map<String, dynamic>> doc = snapshot.data!;
                final String uid = UserService.to.firebaseUser.value?.uid ?? '';
                if (!doc.exists || uid.isEmpty || doc.data()?['customerUid'] != uid) {
                  return Padding(
                    padding: const EdgeInsets.all(48),
                    child: Center(child: Text('Order not found'.tr)),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: _OrderDetails(orderId: doc.id, order: doc.data()!),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _OrderDetails extends StatelessWidget {
  final String orderId;
  final Map<String, dynamic> order;
  const _OrderDetails({required this.orderId, required this.order});

  @override
  Widget build(BuildContext context) {
    final double total = (order['total'] as num?)?.toDouble() ?? 0;
    final Timestamp? placed = order['dateOfOrder'] as Timestamp?;
    final Timestamp? delivered = order['DateOfDelivery'] as Timestamp?;
    final String status = (order['status'] ?? OrderStatus.placed).toString();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Order #$orderId', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          '${'Amount paid'.tr}: ${total.toStringAsFixed(2)} ${order['currencyType'] ?? ''}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text('${order['paymentMethod'] ?? 'COD'} • ${_titleCase(order['paymentStatus'] ?? 'pending')}'),
        const SizedBox(height: 24),
        Text('Delivery timeline'.tr, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        _Timeline(status: status, placed: placed, delivered: delivered),
        const SizedBox(height: 24),
        Text('Items'.tr, style: Theme.of(context).textTheme.titleLarge),
        FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
          future: FirebaseFirestore.instance
              .collection('Items')
              .where('orderID', isEqualTo: orderId)
              .get(),
          builder: (BuildContext context, AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot) {
            if (!snapshot.hasData) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final List<QueryDocumentSnapshot<Map<String, dynamic>>> items = snapshot.data!.docs;
            if (items.isEmpty) {
              return Padding(padding: const EdgeInsets.only(top: 12), child: Text('No items found'.tr));
            }
            return Column(
              children: items.map((QueryDocumentSnapshot<Map<String, dynamic>> item) {
                final Map<String, dynamic> data = item.data();
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(data['name']?.toString() ?? ''),
                  subtitle: Text('${'Qty'.tr}: ${data['pieces'] ?? 0}'),
                  trailing: Text('${((data['total'] as num?) ?? 0).toStringAsFixed(2)}'),
                );
              }).toList(),
            );
          },
        ),
        const SizedBox(height: 20),
        _StoreButton(shopId: order['shopId']?.toString() ?? ''),
      ],
    );
  }
}

class _Timeline extends StatelessWidget {
  final String status;
  final Timestamp? placed;
  final Timestamp? delivered;
  const _Timeline({required this.status, this.placed, this.delivered});

  @override
  Widget build(BuildContext context) {
    // Kept in sync with OrderStatus in lib/constants/order_status.dart —
    // this is the customer-facing subset (rider_assigned/picked_up collapse
    // into the same "out for delivery" step; a customer doesn't need to
    // see the handoff, just that a rider now has their order).
    const List<String> stages = [
      OrderStatus.placed,
      OrderStatus.confirmed,
      OrderStatus.preparing,
      OrderStatus.outForDelivery,
      OrderStatus.delivered,
    ];
    const Map<String, String> collapse = {
      OrderStatus.readyForPickup: OrderStatus.preparing,
      OrderStatus.riderAssigned: OrderStatus.outForDelivery,
      OrderStatus.pickedUp: OrderStatus.outForDelivery,
    };
    final String normal = status.toLowerCase().replaceAll(' ', '_');
    final String mapped = collapse[normal] ?? normal;
    int current = stages.indexOf(mapped);
    if (current < 0) {
      current = normal == OrderStatus.cancelled
          ? 0
          : (normal.contains('deliver') ? 3 : 0);
    }
    return Column(
      children: List.generate(stages.length, (int index) {
        final bool done = index <= current;
        final String label = _titleCase(stages[index]);
        final Timestamp? date = index == 0 ? placed : (index == 3 ? delivered : null);
        return ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            done ? Icons.check_circle : Icons.radio_button_unchecked,
            color: done ? Theme.of(context).colorScheme.primary : Theme.of(context).disabledColor,
          ),
          title: Text(label),
          subtitle: date == null ? null : Text(DateFormat.yMMMd().add_jm().format(date.toDate())),
        );
      }),
    );
  }
}

class _StoreButton extends StatelessWidget {
  final String shopId;
  const _StoreButton({required this.shopId});

  @override
  Widget build(BuildContext context) {
    if (shopId.isEmpty) return const SizedBox.shrink();
    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: FirebaseFirestore.instance.collection('Shops').doc(shopId).get(),
      builder: (BuildContext context, AsyncSnapshot<DocumentSnapshot<Map<String, dynamic>>> snapshot) {
        if (!snapshot.hasData || !snapshot.data!.exists) return const SizedBox.shrink();
        final Map<String, dynamic> shop = snapshot.data!.data()!;
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => Get.toNamed(Routes.SHOP_DETAILS.replaceFirst(':shopId', shopId)),
            icon: const Icon(Icons.storefront_outlined),
            label: Text('${'Visit'.tr} ${shop['name'] ?? 'store'.tr}'),
          ),
        );
      },
    );
  }
}

String _titleCase(dynamic value) {
  final String text = (value ?? 'placed').toString().replaceAll('_', ' ');
  return text.isEmpty ? 'Placed' : '${text[0].toUpperCase()}${text.substring(1)}';
}
