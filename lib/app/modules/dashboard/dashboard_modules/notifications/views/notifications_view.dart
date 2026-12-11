import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:multi_store_ecommerce_app/constants/constants.dart';
import 'package:multi_store_ecommerce_app/models/AppNotification.dart';
import 'package:multi_store_ecommerce_app/themes/app_theme.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/responsive.dart';

import '../controllers/notifications_controller.dart';
import '../widgets/notification_style.dart';

/// The full "Notifications & Offers" page reached from the bell popover's
/// "Show all" - a glossy Aero-toned hero banner, filter chips per
/// [AppNotificationType], and the full notification list.
class NotificationsView extends GetView<NotificationsController> {
  const NotificationsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: controller.refreshNotifications,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 150,
              backgroundColor: AppTheme.brandSeed,
              foregroundColor: Colors.white,
              flexibleSpace: const FlexibleSpaceBar(
                background: _GlossyHero(),
              ),
            ),
            SliverMaxWidthBox(
              sliver: SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                sliver: SliverToBoxAdapter(child: _FilterRow()),
              ),
            ),
            SliverMaxWidthBox(
              sliver: SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                sliver: Obx(() {
                  if (controller.isLoading.value && controller.all.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.only(top: 60),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    );
                  }
                  final List<AppNotification> items = controller.filtered;
                  if (items.isEmpty) {
                    return SliverToBoxAdapter(child: _EmptyState(filter: controller.filter.value));
                  }
                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (BuildContext context, int index) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _NotificationCard(notification: items[index]),
                      ),
                      childCount: items.length,
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlossyHero extends StatelessWidget {
  const _GlossyHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3FC694), Color(0xFF0B7550)],
        ),
      ),
      child: Stack(
        children: [
          // Aero-glass highlight sheen across the top of the banner.
          Positioned(
            left: -40,
            right: -40,
            top: -60,
            child: Container(
              height: 90,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(90),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white.withOpacity(0.30), Colors.white.withOpacity(0.0)],
                ),
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.notifications_active_rounded, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Notifications & Offers'.tr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Deals, updates and order news, all in one place'.tr,
                        style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final NotificationsController controller = Get.find<NotificationsController>();
    return Obx(
      () => SizedBox(
        height: 36,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            _FilterChip(
              label: 'All'.tr,
              selected: controller.filter.value == null,
              color: AppTheme.brandSeed,
              onTap: () => controller.setFilter(null),
            ),
            for (final AppNotificationType type in AppNotificationType.values) ...[
              const SizedBox(width: 8),
              _FilterChip(
                label: NotificationStyle.labelFor(type),
                selected: controller.filter.value == type,
                color: NotificationStyle.colorFor(type),
                onTap: () => controller.setFilter(type),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: AnimatedContainer(
        duration: AppDuration.fast,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? color : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: selected ? color : Theme.of(context).dividerColor),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: selected ? Colors.white : null,
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final AppNotification notification;
  const _NotificationCard({required this.notification});

  @override
  Widget build(BuildContext context) {
    final Color typeColor = NotificationStyle.colorFor(notification.type);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Theme.of(context).dividerColor),
        boxShadow: [
          BoxShadow(
            color: typeColor.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [typeColor.withOpacity(0.85), typeColor],
              ),
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: typeColor.withOpacity(0.35), blurRadius: 8)],
            ),
            child: Icon(NotificationStyle.iconFor(notification.type), color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      timeAgo(notification.createdAt),
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: Theme.of(context).disabledColor),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(notification.message, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: typeColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    NotificationStyle.labelFor(notification.type),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: typeColor,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final AppNotificationType? filter;
  const _EmptyState({required this.filter});

  @override
  Widget build(BuildContext context) {
    final String message = filter == null
        ? "You're all caught up - no notifications yet".tr
        : "Nothing in ${NotificationStyle.labelFor(filter!)} right now".tr;
    return Padding(
      padding: const EdgeInsets.only(top: 60),
      child: Column(
        children: [
          Icon(Icons.notifications_off_outlined, size: 40, color: Theme.of(context).disabledColor),
          const SizedBox(height: 12),
          Text(message, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
