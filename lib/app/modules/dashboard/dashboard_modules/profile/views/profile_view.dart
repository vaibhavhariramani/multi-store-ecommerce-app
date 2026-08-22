import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';
import 'package:vds_ecom/app/modules/utils/responsive.dart';
import 'package:vds_ecom/app/modules/utils/wrapper_files/scroll_wrapper.dart';
import 'package:vds_ecom/app/routes/app_pages.dart';
import 'package:vds_ecom/themes/app_theme.dart';
import 'package:vds_ecom/widgets/custom_appbar.dart';
import 'package:vds_ecom/widgets/profile_image.dart';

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
        const SizedBox(height: 12),
        _MenuTile(
          icon: IconlyLight.profile,
          title: 'Edit Profile'.tr,
          onTap: () => Get.toNamed(Routes.MY_PROFILE),
        ),
        _MenuTile(
          icon: IconlyLight.lock,
          title: 'Change Password'.tr,
          onTap: () => Get.toNamed(Routes.CHANGE_PASSWORD),
        ),
        const SizedBox(height: 12),
        _MenuTile(
          icon: Icons.logout,
          title: 'Logout'.tr,
          iconColor: Theme.of(context).colorScheme.error,
          onTap: controller.logout,
        ),
      ],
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
