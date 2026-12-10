import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../models/AppNotification.dart';

/// Shared icon/color/label mapping for [AppNotificationType], used by both
/// the bell popover and the full Notifications & Offers page so the two
/// surfaces stay visually consistent.
class NotificationStyle {
  NotificationStyle._();

  static IconData iconFor(AppNotificationType type) {
    switch (type) {
      case AppNotificationType.offer:
        return Icons.local_offer_rounded;
      case AppNotificationType.deal:
        return Icons.sell_rounded;
      case AppNotificationType.order:
        return Icons.local_shipping_rounded;
      case AppNotificationType.system:
        return Icons.campaign_rounded;
    }
  }

  static Color colorFor(AppNotificationType type) {
    switch (type) {
      case AppNotificationType.offer:
        return const Color(0xFFF5A623);
      case AppNotificationType.deal:
        return const Color(0xFF0F9D6C);
      case AppNotificationType.order:
        return const Color(0xFF7C5CFC);
      case AppNotificationType.system:
        return const Color(0xFF2F80ED);
    }
  }

  static String labelFor(AppNotificationType type) {
    switch (type) {
      case AppNotificationType.offer:
        return 'Offers'.tr;
      case AppNotificationType.deal:
        return 'Deals'.tr;
      case AppNotificationType.order:
        return 'Orders'.tr;
      case AppNotificationType.system:
        return 'Updates'.tr;
    }
  }
}
