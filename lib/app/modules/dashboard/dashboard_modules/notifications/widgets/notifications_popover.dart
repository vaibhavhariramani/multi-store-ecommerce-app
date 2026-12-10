import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../constants/constants.dart';
import '../../../../../../models/AppNotification.dart';
import '../../../../../../services/notification_service.dart';
import '../../../../../../themes/app_theme.dart';
import '../../../../../routes/app_pages.dart';
import 'notification_style.dart';

/// Anchored dropdown shown from the Home app bar's bell icon - the latest 3
/// notifications in a glossy Aero-styled card, with a "Show all" footer
/// into the full Notifications & Offers page. Uses `showMenu` (rather than
/// a hand-rolled Overlay) so it anchors and dismisses like any other
/// Material popup menu.
class NotificationsPopover {
  NotificationsPopover._();

  static Future<void> show(BuildContext buttonContext) async {
    final RenderBox button = buttonContext.findRenderObject() as RenderBox;
    final NavigatorState navigator = Navigator.of(buttonContext);
    final RenderBox overlay = navigator.overlay!.context.findRenderObject() as RenderBox;
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset(0, button.size.height), ancestor: overlay),
        button.localToGlobal(button.size.bottomRight(Offset.zero), ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );

    await showMenu<void>(
      context: buttonContext,
      position: position,
      color: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shadowColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 340, minWidth: 320),
      items: const [
        PopupMenuItem<void>(
          enabled: false,
          padding: EdgeInsets.zero,
          child: _PopoverBody(),
        ),
      ],
    );
  }
}

class _PopoverBody extends StatelessWidget {
  const _PopoverBody();

  @override
  Widget build(BuildContext context) {
    final NotificationService service = NotificationService.to;
    service.fetchIfNeeded();

    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.18),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _GlossyHeader(),
            Obx(() {
              if (service.isLoading.value && service.notifications.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              }
              if (service.notifications.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    children: [
                      Icon(Icons.notifications_off_outlined,
                          size: 28, color: Theme.of(context).disabledColor),
                      const SizedBox(height: 8),
                      Text(
                        "You're all caught up".tr,
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }
              final List<AppNotification> latest = service.notifications.take(3).toList();
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < latest.length; i++) ...[
                    _PopoverTile(notification: latest[i]),
                    if (i != latest.length - 1)
                      Divider(height: 1, color: Theme.of(context).dividerColor),
                  ],
                ],
              );
            }),
            InkWell(
              onTap: () {
                Navigator.of(context).pop();
                Get.toNamed(Routes.NOTIFICATIONS);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.06),
                  border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Show all'.tr,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward_rounded,
                        size: 16, color: Theme.of(context).colorScheme.primary),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A soft Aero-glass sheen: a brand-gradient strip with a lighter
/// highlight band across its top half, evoking the glossy title bars this
/// feature was asked to nod to, without a literal skeuomorphic recreation.
class _GlossyHeader extends StatelessWidget {
  const _GlossyHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 14, AppSpacing.md, 14),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3FC694), AppTheme.brandSeed],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: -20,
            right: -20,
            top: -30,
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(40),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white.withOpacity(0.35), Colors.white.withOpacity(0.0)],
                ),
              ),
            ),
          ),
          Row(
            children: [
              const Icon(Icons.notifications_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                'Notifications'.tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PopoverTile extends StatelessWidget {
  final AppNotification notification;
  const _PopoverTile({required this.notification});

  @override
  Widget build(BuildContext context) {
    final Color typeColor = NotificationStyle.colorFor(notification.type);
    return InkWell(
      onTap: () {
        Navigator.of(context).pop();
        if ((notification.actionRoute ?? '').isNotEmpty) {
          Get.toNamed(notification.actionRoute!);
        } else {
          Get.toNamed(Routes.NOTIFICATIONS);
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: typeColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(NotificationStyle.iconFor(notification.type), size: 16, color: typeColor),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    notification.message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    timeAgo(notification.createdAt),
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: Theme.of(context).disabledColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
