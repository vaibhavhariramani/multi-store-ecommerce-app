import 'package:flutter/material.dart';

class CommonCard extends StatelessWidget {
  final double elevation;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final ShapeBorder? shape;
  final Clip? clipBehavior;
  final VoidCallback? onTap;

  const CommonCard({
    Key? key,
    this.elevation = 0,
    this.radius = 15.0,
    required this.child,
    this.padding,
    this.color,
    this.margin,
    this.shape,
    this.clipBehavior,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Widget _buildChild() {
      return padding == null || padding == EdgeInsets.zero
          ? child
          : Padding(
              padding: padding ?? EdgeInsets.zero,
              child: child,
            );
    }

    return Card(
      color: color ?? Theme.of(context).cardColor,
      margin: margin ?? EdgeInsets.zero,
      elevation: elevation,
      shape: shape ??
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
            side: BorderSide(color: Theme.of(context).dividerColor),
          ),
      clipBehavior: clipBehavior ?? Clip.antiAlias,
      child: onTap == null
          ? _buildChild()
          : InkWell(
              onTap: onTap,
              child: _buildChild(),
            ),
    );
  }
}
