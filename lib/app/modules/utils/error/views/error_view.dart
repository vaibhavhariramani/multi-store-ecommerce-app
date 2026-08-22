import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../routes/app_pages.dart';
import '../controllers/error_controller.dart';

const List<String> _funnyHeadlines = [
  "Well, this is awkward.",
  "404: Page went shopping without us.",
  "Lost in the aisles.",
  "This page took a wrong turn at checkout.",
  "Our delivery guy couldn't find this page either.",
];

const List<String> _funnySubtitles = [
  "The page you're looking for doesn't exist, refunded, or is out of stock.",
  "Even our best shop admin can't locate this one.",
  "It's not you, it's this URL.",
  "Somewhere between the cart and checkout, this page vanished.",
];

class ErrorView extends GetView<ErrorController> {
  const ErrorView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final int seed = DateTime.now().millisecondsSinceEpoch;
    final String headline = _funnyHeadlines[seed % _funnyHeadlines.length];
    final String subtitle = _funnySubtitles[seed % _funnySubtitles.length];

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _WobblyCartIcon(),
                  const SizedBox(height: 28),
                  Text(
                    headline,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 28),
                  ElevatedButton.icon(
                    onPressed: () => Get.offAllNamed(Routes.DASHBOARD),
                    icon: const Icon(Icons.home_rounded, size: 18),
                    label: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text('Take me home'.tr),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WobblyCartIcon extends StatefulWidget {
  const _WobblyCartIcon();

  @override
  State<_WobblyCartIcon> createState() => _WobblyCartIconState();
}

class _WobblyCartIconState extends State<_WobblyCartIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final double angle = sin(_controller.value * pi) * 0.12;
        return Transform.rotate(angle: angle, child: child);
      },
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        ),
        child: Icon(
          Icons.remove_shopping_cart_rounded,
          size: 56,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
