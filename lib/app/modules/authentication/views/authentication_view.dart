import 'package:country_pickers/country.dart';
import 'package:country_pickers/country_pickers.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';
import '../../../../services/location_service.dart';
import '../../../../themes/app_theme.dart';
import '../../../routes/app_pages.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../../utils/responsive.dart';
import '../../utils/wrapper_files/scroll_wrapper.dart';
import '../controllers/authentication_controller.dart';
import '../widgets/components/social_media_auth_button.dart';
import '../widgets/country_picker.dart';
import '../widgets/desktop_hero_panel.dart';
import '../widgets/login_widget.dart';
import '../widgets/mobile_login_widget.dart';
import '../widgets/register_widget.dart';

class AuthenticationView extends GetView<AuthenticationController> {
  const AuthenticationView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => controller.isAuthProcessing.value
          ? Scaffold(
              body: Center(
                child: CircularProgressIndicator(
                  color: Theme.of(context).indicatorColor,
                ),
              ),
            )
          : Responsive.isDesktop(context)
              ? _buildDesktopLayout(context)
              : ScrollWrapper(
                  slivers: [
                    SliverSafeArea(
                      sliver: SliverMaxWidthBox(
                        maxWidth: 480,
                        sliver: SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                          sliver: SliverList(
                            delegate: SliverChildListDelegate(
                              _buildFormContent(context, includeIntro: true),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  /// Desktop/laptop layout: the plain scrollable form (unchanged from mobile)
  /// keeps the right half of the window, while the left half - otherwise
  /// empty screen real-estate on a wide browser window - gets a premium
  /// photographic hero explaining what the app actually does.
  Widget _buildDesktopLayout(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          const Expanded(flex: 6, child: DesktopHeroPanel()),
          Expanded(
            flex: 5,
            child: SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverMaxWidthBox(
                    maxWidth: 480,
                    sliver: SliverPadding(
                      padding: const EdgeInsets.fromLTRB(32, 24, 32, 40),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate(
                          _buildFormContent(context, includeIntro: false),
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

  List<Widget> _buildFormContent(BuildContext context, {required bool includeIntro}) {
    return [
      _buildSkipRow(context),
      const SizedBox(height: AppSpacing.lg),
      if (includeIntro) ...[
        const _IntroHeader(),
        const SizedBox(height: AppSpacing.xl),
      ],
      _buildTabBar(context),
      const SizedBox(height: AppSpacing.lg),
      _buildForm(context),
    ];
  }

  Widget _buildSkipRow(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton.icon(
        onPressed: () {
          String? afterLoginRoute;
          if (Get.parameters.containsKey('then')) {
            afterLoginRoute = Get.parameters['then'];
          }
          if (afterLoginRoute != null) {
            if (afterLoginRoute == "1" || afterLoginRoute == "2") {
              Get.find<DashboardController>().changeTab(int.tryParse(afterLoginRoute)!);
              Get.back();
            } else {
              Get.back();
            }
          } else {
            Get.offNamed(Routes.DASHBOARD);
          }
        },
        icon: Text('Skip'.tr, style: Theme.of(context).textTheme.labelLarge),
        label: const Icon(IconlyLight.arrow_right_2, size: 16),
        style: TextButton.styleFrom(
          foregroundColor: Theme.of(context).disabledColor,
          iconColor: Theme.of(context).disabledColor,
        ),
      ),
    );
  }

  Widget _buildTabBar(BuildContext context) {
    return Obx(
      () => Row(
        children: [
          Expanded(
            child: _TabChip(
              label: 'Login'.tr,
              selected: controller.currentTabIndex.value == 0,
              onTap: () => controller.changeTab(0),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _TabChip(
              label: 'New User'.tr,
              selected: controller.currentTabIndex.value == 1,
              onTap: () => controller.changeTab(1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    return Obx(() {
      if (controller.mobileloginbool.value) {
        return _FormCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton.icon(
                onPressed: () => controller.mobileloginbool(false),
                icon: const Icon(Icons.arrow_back, size: 16),
                label: Text('Use email & password instead'.tr),
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).disabledColor,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Sign in with phone'.tr, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                "We'll text you a one-time code".tr,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              const MobileLoginWidget(),
            ],
          ),
        );
      }
      return _FormCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (controller.currentTabIndex.value == 0) ...[
              Text('Welcome back'.tr, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Sign in to continue shopping'.tr,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              const LoginWidget(),
              const SizedBox(height: 4),
              _buildCountryPickerRow(context),
            ] else ...[
              Text('Create your account'.tr, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Join to start shopping from local stores'.tr,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              const RegisterWidget(),
            ],
            const SizedBox(height: AppSpacing.lg),
            _buildDivider(context),
            const SizedBox(height: AppSpacing.md),
            AuthSocialMediaButtons(
              isProcessing: (bool processing) => controller.isAuthProcessing(processing),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => controller.mobileloginbool(true),
                icon: const Icon(Icons.phone_outlined, size: 18),
                label: Text('Continue with phone number'.tr),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildCountryPickerRow(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: () {
          CountryPicker.pick(
            context,
            onContryPicked: (Country? country) {
              Get.find<LocationService>().selectedCountry(country);
            },
          );
        },
        icon: controller.selectedCountry != null
            ? ClipOval(
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CountryPickerUtils.getDefaultFlagImage(controller.selectedCountry!),
                ),
              )
            : const Icon(IconlyLight.location, size: 16),
        label: Text('Region'.tr, style: Theme.of(context).textTheme.labelLarge),
        style: TextButton.styleFrom(foregroundColor: Theme.of(context).disabledColor),
      ),
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider(color: Theme.of(context).dividerColor)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Text('Or continue with'.tr, style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(child: Divider(color: Theme.of(context).dividerColor)),
      ],
    );
  }
}

/// Brand mark + headline + three value props explaining what this app
/// actually is (a multi-merchant marketplace) - the login screen previously
/// dropped straight into a bare form with no context for a first-time
/// visitor.
class _IntroHeader extends StatelessWidget {
  const _IntroHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Image.asset('assets/icons/appicon.png', width: 48, height: 48),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Your neighborhood market,\nnow online'.tr,
          style: Theme.of(context).textTheme.displaySmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Discover stores near you, shop from multiple local merchants in one place, and get it all delivered to your door.'
              .tr,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.sm,
          children: [
            _ValueProp(icon: IconlyLight.location, label: 'Stores near your GPS location'.tr),
            _ValueProp(icon: IconlyLight.bag_2, label: 'One cart, multiple merchants'.tr),
            _ValueProp(icon: IconlyLight.activity, label: 'Fast delivery to your door'.tr),
          ],
        ),
      ],
    );
  }
}

class _ValueProp extends StatelessWidget {
  final IconData icon;
  final String label;
  const _ValueProp({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, size: 15, color: Theme.of(context).colorScheme.primary),
        ),
        const SizedBox(width: 8),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _TabChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TabChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: AnimatedContainer(
        duration: AppDuration.fast,
        padding: const EdgeInsets.symmetric(vertical: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? scheme.primary : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: selected ? scheme.primary : Theme.of(context).dividerColor),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: selected ? Colors.white : null,
              ),
        ),
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  final Widget child;
  const _FormCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: child,
    );
  }
}
