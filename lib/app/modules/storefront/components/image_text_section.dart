import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../models/storefront/section_config.dart';
import '../../../../themes/app_theme.dart';
import '../navigation/storefront_action_handler.dart';

class ImageTextSection extends StatelessWidget {
  final String shopId;
  final ImageTextSectionConfig config;
  const ImageTextSection({Key? key, required this.shopId, required this.config})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: config.imageUrl.isEmpty
                  ? Container(color: Theme.of(context).colorScheme.surfaceContainerHighest)
                  : CachedNetworkImage(imageUrl: config.imageUrl, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 14),
          if (config.title.isNotEmpty)
            Text(config.title, style: Theme.of(context).textTheme.headlineSmall),
          if (config.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(config.description, style: Theme.of(context).textTheme.bodyMedium),
          ],
          if (config.buttonText.isNotEmpty) ...[
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: () => StorefrontActionHandler.handle(shopId, config.buttonAction),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: Text(config.buttonText),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
