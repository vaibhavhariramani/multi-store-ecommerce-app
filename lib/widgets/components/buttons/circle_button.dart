import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vds_ecom/app/modules/utils/shimmer_files/shimmer_helper.dart';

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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.all(2.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Expanded(
              flex: 4,
              child: Center(
                child: SizedBox.square(
                  dimension: Get.width * 0.15,
                  child: Material(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    type: MaterialType.button,
                    shape: const CircleBorder(),
                    elevation: 5,
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    child: buttonImage == null || buttonImage == ''
                        ? const Center(
                            child: Text(
                              'No image',
                            ),
                          )
                        : buttonImage!.contains('http') ||
                                buttonImage!.contains('https')
                            ? CachedNetworkImage(
                                imageUrl: buttonImage!,
                                placeholder: (_, __) => Center(
                                  child: ShimmerHelper.buildCircleShimmer(
                                    showIcon: true,
                                    radius: double.maxFinite,
                                  ),
                                ),
                                errorWidget: (_, __, ___) => Center(
                                  child: Icon(
                                    Icons.error,
                                    color: Theme.of(context).iconTheme.color,
                                  ),
                                ),
                                fit: BoxFit.fill,
                              )
                            : FadeInImage(
                                placeholder: AssetImage(buttonImage!),
                                image: AssetImage(buttonImage!),
                                fit: BoxFit.fill,
                              ),
                  ),
                ),
              ),
            ),
            Expanded(
              // padding: const EdgeInsets.all(2.0),
              flex: 2,
              child: Center(
                child: Text(
                  title,
                  textScaleFactor: 1.0,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                        fontWeight: FontWeight.w400,
                        fontStyle: FontStyle.normal,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
