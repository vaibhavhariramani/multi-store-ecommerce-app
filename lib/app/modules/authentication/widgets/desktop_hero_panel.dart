import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';

import '../../../../themes/app_theme.dart';

/// Desktop/laptop-only companion panel for the login screen. Phones get the
/// plain scrollable form only; on a wide browser window that leaves the
/// other half of the screen empty, so this fills it with a photographic
/// hero and an auto-cycling "how it works" sequence explaining the app
/// before someone signs up.
class DesktopHeroPanel extends StatefulWidget {
  const DesktopHeroPanel({Key? key}) : super(key: key);

  @override
  State<DesktopHeroPanel> createState() => _DesktopHeroPanelState();
}

class _DesktopHeroPanelState extends State<DesktopHeroPanel> {
  static const List<_HowItWorksStep> _steps = <_HowItWorksStep>[
    _HowItWorksStep(
      icon: IconlyBold.location,
      title: 'Find stores near you',
      subtitle: 'We use your GPS to surface local merchants first.',
    ),
    _HowItWorksStep(
      icon: IconlyBold.bag_2,
      title: 'Shop multiple merchants at once',
      subtitle: 'One cart, one checkout - even across different local stores.',
    ),
    _HowItWorksStep(
      icon: IconlyBold.activity,
      title: 'Delivered fast to your door',
      subtitle: 'Track every order from pickup to your doorstep in real time.',
    ),
  ];

  int _activeStep = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      setState(() => _activeStep = (_activeStep + 1) % _steps.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppTheme.brandSeed, Color(0xFF0B7550)],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Opacity(
            opacity: 0.28,
            child: CachedNetworkImage(
              // Free-to-use (Unsplash License) editorial photo, hotlinked
              // from Unsplash's own CDN - no local asset/licensing burden.
              imageUrl:
                  'https://images.unsplash.com/photo-1695653422259-8a74ffe90401?auto=format&fit=crop&w=1400&q=80',
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  AppTheme.brandSeed.withOpacity(0.15),
                  const Color(0xFF0B7550).withOpacity(0.88),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        child:
                            Image.asset('assets/icons/appicon.png', width: 36, height: 36),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Local Bazaar',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Shopping, reimagined for\nyour neighborhood'.tr,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'One app to browse, order, and track deliveries from every local store around you.'
                        .tr,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white.withOpacity(0.85),
                        ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AnimatedSwitcher(
                    duration: AppDuration.slow,
                    transitionBuilder: (Widget child, Animation<double> animation) =>
                        FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.12),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: _StepCard(
                      key: ValueKey<int>(_activeStep),
                      step: _steps[_activeStep],
                      index: _activeStep,
                      total: _steps.length,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: List<Widget>.generate(
                      _steps.length,
                      (int i) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: AnimatedContainer(
                          duration: AppDuration.medium,
                          width: i == _activeStep ? 22 : 8,
                          height: 6,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(i == _activeStep ? 0.95 : 0.4),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HowItWorksStep {
  final IconData icon;
  final String title;
  final String subtitle;
  const _HowItWorksStep({required this.icon, required this.title, required this.subtitle});
}

class _StepCard extends StatelessWidget {
  final _HowItWorksStep step;
  final int index;
  final int total;
  const _StepCard({
    Key? key,
    required this.step,
    required this.index,
    required this.total,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Colors.white.withOpacity(0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.16),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(step.icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${'Step'.tr} ${index + 1}/$total',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.white.withOpacity(0.7),
                        letterSpacing: 0.4,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  step.title.tr,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  step.subtitle.tr,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withOpacity(0.85),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
