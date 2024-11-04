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

  @override
  Widget build(BuildContext context) {
    return isSliverItem
        ? PaddingWrapper(
            isSliverItem: isSliverItem,
            child: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: centerTitle
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: topSpacing,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title.tr,
                        textScaleFactor: 1.0 * 0.8,
                        textAlign: TextAlign.left,
                        style: titleStyle ??
                            Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                  fontStyle: FontStyle.normal,
                                ),
                      ),
                      Visibility(
                        visible: onPressed != null,
                        child: GestureDetector(
                          onTap: onPressed,
                          child: Text(
                            'View All'.tr,
                            textScaleFactor: 1.0,
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.color,
                                ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: bottomSpacing,
                  ),
                ],
              ),
            ),
          )
        : PaddingWrapper(
            isSliverItem: isSliverItem,
            child: Column(
              crossAxisAlignment: centerTitle
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: topSpacing,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      textScaleFactor: 1.0,
                      textAlign: TextAlign.left,
                      style: titleStyle ??
                          Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                fontStyle: FontStyle.normal,
                              ),
                    ),
                    Visibility(
                      visible: onPressed != null,
                      child: GestureDetector(
                        onTap: onPressed,
                        child: Text(
                          'View All'.tr,
                          textScaleFactor: 1.0,
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: Theme.of(context).disabledColor,
                                  ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: bottomSpacing,
                ),
              ],
            ),
          );
  }
}
