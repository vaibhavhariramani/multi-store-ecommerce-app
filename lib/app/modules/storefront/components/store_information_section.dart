import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';

import '../../../../models/Shop.dart';
import '../../../../models/storefront/section_config.dart';
import '../../../../themes/app_theme.dart';

class StoreInformationSection extends StatelessWidget {
  final Shop shop;
  final StoreInformationSectionConfig config;
  const StoreInformationSection({Key? key, required this.shop, required this.config})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = [];

    if (config.showAddress && (shop.phy_address ?? '').isNotEmpty) {
      rows.add(_infoRow(context, IconlyLight.location, shop.phy_address!));
    }
    if (config.showPhone && (shop.phn_number ?? '').isNotEmpty) {
      rows.add(_infoRow(context, IconlyLight.call, shop.phn_number!));
    }
    if (config.showHours &&
        (shop.opening_time ?? '').isNotEmpty &&
        (shop.closing_time ?? '').isNotEmpty) {
      rows.add(_infoRow(context, IconlyLight.time_circle, '${shop.opening_time} - ${shop.closing_time}'));
    }

    if (rows.isEmpty && config.customText.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Store Information'.tr, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...rows,
            if (config.customText.isNotEmpty) ...[
              if (rows.isNotEmpty) const SizedBox(height: 8),
              Text(config.customText, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoRow(BuildContext context, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
