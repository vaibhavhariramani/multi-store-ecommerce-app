import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/shimmer_files/shimmer_helper.dart';
import 'package:multi_store_ecommerce_app/constants/constants.dart';
import 'package:multi_store_ecommerce_app/models/Magazines.dart';
import 'package:multi_store_ecommerce_app/widgets/components/cards/common_card.dart';

class MagazineCard extends StatelessWidget {
  final Magazines magazineItem;
  final ValueChanged<Magazines> onPressed;

  const MagazineCard({
    Key? key,
    required this.magazineItem,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CommonCard(
      onTap: () {
        onPressed(magazineItem);
      },
      margin: EdgeInsets.symmetric(
        vertical: Get.height * 0.005,
      ),
      color: Theme.of(context).cardColor,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      child: SizedBox(
        width: 160,
        height: double.maxFinite,
        child: Padding(
          padding: EdgeInsets.all(Get.height * 0.008),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: magazineItem.thumbnail != null &&
                        magazineItem.thumbnail != ""
                    ? SizedBox(
                        width: double.maxFinite,
                        height: double.maxFinite,
                        child: Hero(
                          tag: 'magazineImage${magazineItem.id}',
                          child: magazineItem.thumbnail!.contains('http') ||
                                  magazineItem.thumbnail!.contains('https')
                              ? CachedNetworkImage(
                                  imageUrl: magazineItem.thumbnail!,
                                  placeholder: (_, __) => Center(
                                    child: ShimmerHelper.buildBasicShimmer(
                                      showIcon: true,
                                      horizontalPadding: 0,
                                      verticalPadding: 0,
                                      height: double.maxFinite,
                                      width: double.maxFinite,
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
                                  placeholder:
                                      AssetImage(magazineItem.thumbnail!),
                                  image: AssetImage(magazineItem.thumbnail!),
                                  fit: BoxFit.fill,
                                ),
                        ),
                      )
                    : const Center(
                        child: Text(
                          'No image',
                        ),
                      ),
              ),
              Expanded(
                flex: 2,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      magazineItem.title ?? '',
                      textScaleFactor: 1.0,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w400,
                          overflow: TextOverflow.ellipsis),
                    ),
                    Expanded(
                      child: Text(
                        // "offer ends on ${magazineItem.offer_ends_on ?? ''}",
                        "offer ends on ${dateFortter3(DateTime.tryParse(magazineItem.offer_ends_on.toString())!)}"
                            .tr,
                        textScaleFactor: 1.0,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
