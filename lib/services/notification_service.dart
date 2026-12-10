import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../models/AppNotification.dart';

/// Backs both the Home app-bar's notification popover (latest 3) and the
/// full Notifications & Offers page - one Firestore read feeds both
/// surfaces instead of each fetching independently.
class NotificationService extends GetxService {
  static NotificationService get to => Get.find<NotificationService>();

  final RxList<AppNotification> notifications = RxList<AppNotification>();
  final RxBool isLoading = false.obs;
  bool _fetchedOnce = false;

  /// Used by the popover, which shouldn't re-fetch every time the bell is
  /// tapped in the same session - the full page's pull-to-refresh (or a
  /// cold app restart) is what actually refreshes this.
  Future<void> fetchIfNeeded() {
    if (_fetchedOnce) return Future<void>.value();
    return fetch();
  }

  Future<void> fetch() async {
    isLoading(true);
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await FirebaseFirestore.instance
          .collection('Notifications')
          // Only customer-facing announcements are readable by customers
          // (firestore.rules); the filter has to be in the query itself.
          .where('targetType', whereIn: ['all', 'shop'])
          .orderBy('createdOn', descending: true)
          .limit(30)
          .get();
      notifications.assignAll(
        snapshot.docs.map((doc) => AppNotification.fromJson(doc.id, doc.data())),
      );
      _fetchedOnce = true;
    } catch (e) {
      Get.log('NotificationService.fetch error: $e');
    } finally {
      isLoading(false);
    }
  }
}
