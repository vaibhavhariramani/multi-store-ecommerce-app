import 'package:flutter/material.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/shimmer_files/shimmer_helper.dart';
import 'package:multi_store_ecommerce_app/models/shimmer_shape_type.dart';

class HorizontalListLoader extends StatelessWidget {
  final bool sliverItem, showIcon;
  final ShimmerShapeType shape;

  const HorizontalListLoader({
    Key? key,
    this.sliverItem = true,
    this.showIcon = false,
    this.shape = ShimmerShapeType.Rectangle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Size _size = MediaQuery.of(context).size;
    return sliverItem
        ? SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: _size.height * 0.01,
                horizontal: _size.width * 0.05,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: shape == ShimmerShapeType.Circle
                        ? ShimmerHelper.buildCircleShimmer(
                            showIcon: showIcon,
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(8.0),
                            child: ShimmerHelper.buildBasicShimmer(
                              showIcon: showIcon,
                            ),
                          ),
                  ),
                  SizedBox.square(
                    dimension: _size.width * 0.05,
                  ),
                  Expanded(
                    child: shape == ShimmerShapeType.Circle
                        ? ShimmerHelper.buildCircleShimmer(
                            showIcon: showIcon,
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(8.0),
                            child: ShimmerHelper.buildBasicShimmer(
                              showIcon: showIcon,
                            ),
                          ),
                  ),
                  SizedBox.square(
                    dimension: _size.width * 0.05,
                  ),
                  Expanded(
                    child: shape == ShimmerShapeType.Circle
                        ? ShimmerHelper.buildCircleShimmer(
                            showIcon: showIcon,
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(8.0),
                            child: ShimmerHelper.buildBasicShimmer(
                              showIcon: showIcon,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          )
        : Padding(
            padding: EdgeInsets.symmetric(
              vertical: _size.height * 0.01,
              horizontal: _size.width * 0.05,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: shape == ShimmerShapeType.Circle
                      ? ShimmerHelper.buildCircleShimmer(
                          showIcon: showIcon,
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          child: ShimmerHelper.buildBasicShimmer(
                            showIcon: showIcon,
                          ),
                        ),
                ),
                SizedBox.square(
                  dimension: _size.width * 0.05,
                ),
                Expanded(
                  child: shape == ShimmerShapeType.Circle
                      ? ShimmerHelper.buildCircleShimmer(
                          showIcon: showIcon,
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          child: ShimmerHelper.buildBasicShimmer(
                            showIcon: showIcon,
                          ),
                        ),
                ),
                SizedBox.square(
                  dimension: _size.width * 0.05,
                ),
                Expanded(
                  child: shape == ShimmerShapeType.Circle
                      ? ShimmerHelper.buildCircleShimmer(
                          showIcon: showIcon,
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          child: ShimmerHelper.buildBasicShimmer(
                            showIcon: showIcon,
                          ),
                        ),
                ),
              ],
            ),
          );
  }
}
