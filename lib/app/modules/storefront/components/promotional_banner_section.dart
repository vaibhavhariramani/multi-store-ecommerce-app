import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../models/storefront/section_config.dart';
import '../../../../themes/app_theme.dart';
import '../navigation/storefront_action_handler.dart';

/// Visually identical to HeroSection - a distinct widget/config type so the
/// Admin App can place both on the same homepage independently (e.g. a
/// hero at the top, a mid-page seasonal banner).
class PromotionalBannerSection extends StatelessWidget {
  final String shopId;
  final PromotionalBannerSectionConfig config;
  const PromotionalBannerSection({Key? key, required this.shopId, required this.config})
      : super(key: key);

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
              aspectRatio: 21 / 9,
              child: config.imageUrl.isEmpty
                  ? Container(color: Theme.of(context).colorScheme.secondary)
                  : CachedNetworkImage(
                      imageUrl: config.imageUrl,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) =>
                          Container(color: Theme.of(context).colorScheme.secondary),
                    ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 28, 18, 16),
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
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    if (config.subtitle.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        config.subtitle,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                      ),
                    ],
                    if (config.buttonText.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () =>
                            StorefrontActionHandler.handle(shopId, config.buttonAction),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            config.buttonText,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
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
