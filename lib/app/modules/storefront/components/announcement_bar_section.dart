import 'package:flutter/material.dart';

import '../../../../models/storefront/section_config.dart';
import '../navigation/storefront_action_handler.dart';

class AnnouncementBarSection extends StatelessWidget {
  final String shopId;
  final AnnouncementBarSectionConfig config;
  const AnnouncementBarSection({Key? key, required this.shopId, required this.config})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (config.message.isEmpty) return const SizedBox.shrink();
    return GestureDetector(
      onTap: config.link.isEmpty
          ? null
          : () => StorefrontActionHandler.handle(shopId, config.link),
      child: Container(
        width: double.infinity,
        color: Theme.of(context).colorScheme.primary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Text(
          config.message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
