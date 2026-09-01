import 'package:get/get.dart';

import '../../../../../../models/AppNotification.dart';
import '../../../../../../services/notification_service.dart';

class NotificationsController extends GetxController {
  final NotificationService _service = NotificationService.to;

  /// `null` filter means "All" - the other three map directly onto
  /// [AppNotificationType].
  final Rx<AppNotificationType?> filter = Rx<AppNotificationType?>(null);

  RxList<AppNotification> get all => _service.notifications;
  RxBool get isLoading => _service.isLoading;

  List<AppNotification> get filtered {
    final AppNotificationType? type = filter.value;
    if (type == null) return all;
    return all.where((AppNotification n) => n.type == type).toList();
  }

  @override
  void onInit() {
    _service.fetchIfNeeded();
    super.onInit();
  }

  Future<void> refreshNotifications() => _service.fetch();

  void setFilter(AppNotificationType? type) => filter(type);
}
