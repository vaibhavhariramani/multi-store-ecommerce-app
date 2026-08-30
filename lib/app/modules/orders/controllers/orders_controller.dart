import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../../../services/user_service.dart';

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

  @override
  void onInit() {
    final String uid = UserService.to.firebaseUser.value?.uid ?? '';
    if (uid.isNotEmpty) {
      FirebaseFirestore.instance
          .collection('OnlineOrders')
          .where('customerUid', isEqualTo: uid)
          .snapshots()
          .listen((QuerySnapshot<Map<String, dynamic>> snapshot) {
        final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs =
            List<QueryDocumentSnapshot<Map<String, dynamic>>>.of(snapshot.docs)
              ..sort((a, b) {
                final Timestamp? aDate = a.data()['dateOfOrder'] as Timestamp?;
                final Timestamp? bDate = b.data()['dateOfOrder'] as Timestamp?;
                return (bDate?.millisecondsSinceEpoch ?? 0)
                    .compareTo(aDate?.millisecondsSinceEpoch ?? 0);
              });
        orders.assignAll(docs);
        isLoading(false);
      });
    } else {
      isLoading(false);
    }
    super.onInit();
  }
}
