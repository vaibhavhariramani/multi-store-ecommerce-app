import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'wrapper_files/padding_wrapper.dart';

class ContentTitle extends StatelessWidget {
  final String title;
  final double topSpacing;
  final double bottomSpacing;
  final bool centerTitle;
  final bool isSliverItem;
  final VoidCallback? onPressed;
  final TextStyle? titleStyle;

  const ContentTitle({
    Key? key,
    required this.title,
    required this.topSpacing,
    required this.bottomSpacing,
    this.centerTitle = false,
    this.isSliverItem = true,
    this.onPressed,
    this.titleStyle,
  }) : super(key: key);

  Widget _buildRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title.tr,
          textAlign: TextAlign.left,
          style: titleStyle ?? Theme.of(context).textTheme.headlineSmall,
        ),
        if (onPressed != null)
          InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(999),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'View All'.tr,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 12,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget column = Column(
      crossAxisAlignment:
          centerTitle ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: topSpacing),
        _buildRow(context),
        SizedBox(height: bottomSpacing),
      ],
    );

    return PaddingWrapper(
      isSliverItem: isSliverItem,
      child: isSliverItem ? SliverToBoxAdapter(child: column) : column,
    );
  }
}
