import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../../../services/user_service.dart';

/// Sort comparator for `OnlineOrders` data: newest `dateOfOrder` first.
/// An order whose server timestamp hasn't resolved yet (null, right after
/// checkout) is the newest of all, so it sorts to the top.
int compareOrdersNewestFirst(Map<String, dynamic> a, Map<String, dynamic> b) {
  int millis(Map<String, dynamic> o) {
    final Object? date = o['dateOfOrder'];
    return date is Timestamp ? date.millisecondsSinceEpoch : 1 << 53;
  }

  return millis(b).compareTo(millis(a));
}

/// Every order this customer has placed, across every shop - marketplace
/// and storefront orders both write to the same `OnlineOrders` collection
/// (see CartController.placeOrder), so this list is naturally cross-store.
/// Realtime (`.snapshots()`) so a status change while the screen is open
/// (e.g. an admin marking it delivered) shows up without a manual refresh -
/// same choice already made for this exact query in My Profile.
class OrdersController extends GetxController {
  final RxList<QueryDocumentSnapshot<Map<String, dynamic>>> orders =
      RxList<QueryDocumentSnapshot<Map<String, dynamic>>>();
  final RxBool isLoading = true.obs;

  // Held so the listener is cancelled when this screen closes - otherwise
  // it keeps firing into a dead controller for the rest of the session.
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _ordersSubscription;

  @override
  void onInit() {
    final String uid = UserService.to.firebaseUser.value?.uid ?? '';
    if (uid.isNotEmpty) {
      _ordersSubscription = FirebaseFirestore.instance
          .collection('OnlineOrders')
          .where('customerUid', isEqualTo: uid)
          .snapshots()
          .listen((QuerySnapshot<Map<String, dynamic>> snapshot) {
        final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs =
            List<QueryDocumentSnapshot<Map<String, dynamic>>>.of(snapshot.docs)
              ..sort((a, b) => compareOrdersNewestFirst(a.data(), b.data()));
        orders.assignAll(docs);
        isLoading(false);
      });
    } else {
      isLoading(false);
    }
    super.onInit();
  }

  @override
  void onClose() {
    _ordersSubscription?.cancel();
    super.onClose();
  }
}
