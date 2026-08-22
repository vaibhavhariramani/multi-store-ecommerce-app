import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';

import '../state/store_context.dart';

/// Loading/suspended/not-found states shared by every storefront screen -
/// callers render this instead of their own content while
/// `StoreContext.status` isn't `active`.
class StorefrontUnavailableView extends StatelessWidget {
  final StoreContext storeContext;
  const StorefrontUnavailableView({Key? key, required this.storeContext}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      switch (storeContext.status.value) {
        case StoreStatus.loading:
          return const Center(child: CircularProgressIndicator());
        case StoreStatus.suspended:
          return _message(
            context,
            icon: IconlyLight.info_circle,
            title: 'This store is currently unavailable.'.tr,
          );
        case StoreStatus.notFound:
          return _message(
            context,
            icon: IconlyLight.document,
            title: 'Store not found.'.tr,
            subtitle: "The store you're looking for doesn't exist.".tr,
          );
        case StoreStatus.active:
          // Callers only mount this widget for non-active states, but
          // fall back to a spinner rather than an empty screen if this is
          // reached mid-transition.
          return const Center(child: CircularProgressIndicator());
      }
    });
  }

  Widget _message(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Theme.of(context).disabledColor),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Get.offAllNamed('/dashboard'),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text('Go to marketplace'.tr),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
