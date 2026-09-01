import 'package:cloud_firestore/cloud_firestore.dart';

/// `offer`/`deal` are merchant-driven promotions, `system` is a platform
/// announcement, `order` is order/delivery status - kept as a closed set so
/// the UI can filter/color-code without guessing at free-text categories.
enum AppNotificationType { offer, deal, system, order }

AppNotificationType _typeFromName(String? name) {
  for (final AppNotificationType type in AppNotificationType.values) {
    if (type.name == name) return type;
  }
  return AppNotificationType.system;
}

class AppNotification {
  final String id;
  final String title;
  final String message;
  final AppNotificationType type;
  final String? imageUrl;

  /// Optional deep link - a route path (e.g. `/store/:storeCode`) this
  /// notification's "view" action should open. Never executed as anything
  /// but a `Get.toNamed` argument.
  final String? actionRoute;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    this.imageUrl,
    this.actionRoute,
    required this.createdAt,
  });

  factory AppNotification.fromJson(String id, Map<String, dynamic> data) {
    return AppNotification(
      id: id,
      title: (data['title'] ?? '').toString(),
      message: (data['message'] ?? '').toString(),
      type: _typeFromName(data['type'] as String?),
      imageUrl: (data['imageUrl'] as String?)?.trim().isEmpty ?? true
          ? null
          : data['imageUrl'] as String?,
      actionRoute: (data['actionRoute'] as String?)?.trim().isEmpty ?? true
          ? null
          : data['actionRoute'] as String?,
      createdAt: (data['createdOn'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
