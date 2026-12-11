import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/shimmer_files/shimmer_helper.dart';
import 'package:multi_store_ecommerce_app/themes/app_theme.dart';

class CircleButton extends StatelessWidget {
  final String title;
  final String? buttonImage;
  final Function() onPressed;
  const CircleButton({
    Key? key,
    required this.title,
    required this.buttonImage,
    required this.onPressed,
  }) : super(key: key);

  static const double _diameter = 68;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: _diameter,
              height: _diameter,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.primary.withOpacity(0.08),
              ),
              child: ClipOval(
                child: Container(
                  color: Theme.of(context).cardColor,
                  child: buttonImage == null || buttonImage == ''
                      ? Icon(
                          Icons.storefront_outlined,
                          color: scheme.primary,
                        )
                      : buttonImage!.contains('http')
                          ? CachedNetworkImage(
                              imageUrl: buttonImage!,
                              memCacheWidth: (_diameter * 2).round(),
                              fit: BoxFit.cover,
                              placeholder: (_, __) => Center(
                                child: ShimmerHelper.buildCircleShimmer(
                                  showIcon: true,
                                  radius: double.maxFinite,
                                ),
                              ),
                              errorWidget: (_, __, ___) => Icon(
                                Icons.storefront_outlined,
                                color: scheme.primary,
                              ),
                            )
                          : Image.asset(buttonImage!, fit: BoxFit.cover),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              // Wide enough for two lines to break at a word boundary - at
              // just diameter+12, a single 12-letter word like
              // "Departmental" doesn't fit on either line and gets
              // hyphen-free split mid-word ("Departmenta" / "l").
              width: _diameter + 24,
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
