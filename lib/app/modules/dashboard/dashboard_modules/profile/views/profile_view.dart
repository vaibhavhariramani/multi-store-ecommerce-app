import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/responsive.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/wrapper_files/scroll_wrapper.dart';
import 'package:multi_store_ecommerce_app/app/routes/app_pages.dart';
import 'package:multi_store_ecommerce_app/services/theme_service.dart';
import 'package:multi_store_ecommerce_app/themes/app_theme.dart';
import 'package:multi_store_ecommerce_app/widgets/custom_appbar.dart';
import 'package:multi_store_ecommerce_app/widgets/profile_image.dart';

import '../controllers/profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ScrollWrapper(
        appBar: const CustomAppBar(currentPage: Routes.PROFILE, title: 'Profile'),
        slivers: [
          SliverMaxWidthBox(
            maxWidth: 700,
            sliver: SliverToBoxAdapter(
              child: controller.isLoggedIn
                  ? _buildLoggedIn(context)
                  : _buildLoggedOut(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoggedOut(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 40),
          Icon(IconlyLight.profile, size: 64, color: Theme.of(context).disabledColor),
          const SizedBox(height: 16),
          Text(
            'Sign in to view your profile'.tr,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Get.toNamed(Routes.AUTH_THEN(Get.currentRoute)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text('Login / Register'.tr),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoggedIn(BuildContext context) {
    final user = controller.user;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
          child: Row(
            children: [
              ProfileImage(image: user?.photoUrl ?? '', radius: 34),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (user?.fullName?.isNotEmpty ?? false) ? user!.fullName! : 'Add your name'.tr,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    if ((user?.email ?? '').isNotEmpty)
                      Text(
                        user!.email!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionHeader(title: 'Account'.tr),
        _MenuTile(
          icon: IconlyLight.profile,
          title: 'Edit Profile'.tr,
          onTap: () => Get.toNamed(Routes.MY_PROFILE),
        ),
        _MenuTile(
          icon: IconlyLight.bag_2,
          title: 'My Orders'.tr,
          onTap: () => Get.toNamed(Routes.ORDERS),
        ),
        _MenuTile(
          icon: IconlyLight.lock,
          title: 'Change Password'.tr,
          onTap: () => Get.toNamed(Routes.CHANGE_PASSWORD),
        ),
        const SizedBox(height: 20),
        _SectionHeader(title: 'Preferences'.tr),
        _MenuTile(
          icon: IconlyLight.setting,
          title: 'Appearance'.tr,
          onTap: () => _showAppearanceSheet(context),
        ),
        const SizedBox(height: 20),
        _SectionHeader(title: 'Legal'.tr),
        _MenuTile(
          icon: IconlyLight.paper,
          title: 'Privacy Policy'.tr,
          onTap: () => Get.toNamed(
            Routes.WEBVIEW,
            arguments: {
              'title': 'Privacy Policy',
              'url': 'https://local-bazaar-shop.web.app/privacy-policy.html',
            },
          ),
        ),
        const SizedBox(height: 20),
        _MenuTile(
          icon: Icons.logout,
          title: 'Logout'.tr,
          iconColor: Theme.of(context).colorScheme.error,
          onTap: controller.logout,
        ),
        _MenuTile(
          icon: IconlyLight.delete,
          title: 'Delete Account'.tr,
          iconColor: Theme.of(context).colorScheme.error,
          onTap: () => _confirmDeleteAccount(context),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('Delete your account?'.tr),
        content: Text(
          'This permanently deletes your account, profile, saved addresses and favorites. This cannot be undone.'
              .tr,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancel'.tr),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'Delete'.tr,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final String? error = await controller.deleteAccount();
    BotToast.showText(
      text: error ?? 'Your account has been deleted.'.tr,
      duration: const Duration(seconds: 3),
    );
  }

  void _showAppearanceSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Text('Appearance'.tr, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              _AppearanceOption(label: 'Light'.tr, mode: ThemeMode.light),
              _AppearanceOption(label: 'Dark'.tr, mode: ThemeMode.dark),
              _AppearanceOption(label: 'System default'.tr, mode: ThemeMode.system),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}

class _AppearanceOption extends StatelessWidget {
  final String label;
  final ThemeMode mode;
  const _AppearanceOption({required this.label, required this.mode});

  @override
  Widget build(BuildContext context) {
    final bool selected = AppThemeMode.load() == mode;
    return ListTile(
      title: Text(label),
      trailing: selected ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary) : null,
      onTap: () {
        AppThemeMode.set(mode);
        Navigator.of(context).pop();
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              letterSpacing: 0.6,
              color: Theme.of(context).disabledColor,
            ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  final Color? iconColor;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Material(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Icon(icon, size: 20, color: iconColor ?? Theme.of(context).iconTheme.color),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(title, style: Theme.of(context).textTheme.titleMedium),
                ),
                Icon(
                  Icons.chevron_right,
                  color: Theme.of(context).disabledColor,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
