import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../models/storefront/section_config.dart';
import '../../../../themes/app_theme.dart';
import '../navigation/storefront_action_handler.dart';

class HeroSection extends StatelessWidget {
  final String shopId;
  final HeroSectionConfig config;
  const HeroSection({Key? key, required this.shopId, required this.config}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            AspectRatio(
              aspectRatio: MediaQuery.sizeOf(context).width >= 700 ? 4.6 : 2.8,
              child: config.imageUrl.isEmpty
                  ? Container(color: Theme.of(context).colorScheme.primary)
                  : CachedNetworkImage(
                      imageUrl: config.imageUrl,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) =>
                          Container(color: Theme.of(context).colorScheme.primary),
                    ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 36, 20, 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black.withOpacity(0), Colors.black.withOpacity(0.6)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (config.title.isNotEmpty)
                      Text(
                        config.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    if (config.subtitle.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        config.subtitle,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ],
                    if (config.buttonText.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      GestureDetector(
                        onTap: () =>
                            StorefrontActionHandler.handle(shopId, config.buttonAction),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            config.buttonText,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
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
