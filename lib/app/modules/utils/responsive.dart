import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Breakpoints and small helpers so screens can adapt between phone, tablet,
/// and desktop-width web layouts instead of just stretching the mobile
/// design across the browser window.
class Responsive {
  Responsive._();

  static const double tabletBreakpoint = 700;
  static const double desktopBreakpoint = 1100;

  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < tabletBreakpoint;

  static bool isTablet(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    return width >= tabletBreakpoint && width < desktopBreakpoint;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= desktopBreakpoint;

  /// How many grid columns a card-based section should use at this width.
  static int gridColumns(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    if (width >= desktopBreakpoint) return 5;
    if (width >= tabletBreakpoint) return 3;
    return 2;
  }

  static T value<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    if (isDesktop(context)) return desktop ?? tablet ?? mobile;
    if (isTablet(context)) return tablet ?? mobile;
    return mobile;
  }
}

/// Centers content and caps its width on wide/desktop viewports so pages
/// don't stretch edge-to-edge across a browser window, while staying full
/// width (with normal horizontal padding) on phones and tablets.
class MaxWidthBox extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const MaxWidthBox({
    Key? key,
    required this.child,
    this.maxWidth = 1200,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Sliver equivalent of [MaxWidthBox], for use directly inside a
/// [CustomScrollView]'s `slivers` list.
class SliverMaxWidthBox extends StatelessWidget {
  final Widget sliver;
  final double maxWidth;

  const SliverMaxWidthBox({
    Key? key,
    required this.sliver,
    this.maxWidth = 1200,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SliverConstrainedCrossAxis(
      maxExtent: maxWidth,
      sliver: sliver,
    );
  }
}

/// Constrains the cross-axis (width) of a sliver and centers it - the
/// sliver counterpart to wrapping a box widget in `Center` + `ConstrainedBox`.
class SliverConstrainedCrossAxis extends StatelessWidget {
  final Widget sliver;
  final double maxExtent;

  const SliverConstrainedCrossAxis({
    Key? key,
    required this.sliver,
    required this.maxExtent,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (BuildContext context, SliverConstraints constraints) {
        final double crossAxisExtent = constraints.crossAxisExtent;
        if (crossAxisExtent <= maxExtent) {
          return sliver;
        }
        final double inset = (crossAxisExtent - maxExtent) / 2;
        return SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: inset),
          sliver: sliver,
        );
      },
    );
  }
}
