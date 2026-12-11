import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/responsive.dart';
import 'package:multi_store_ecommerce_app/app/modules/utils/wrapper_files/scroll_wrapper.dart';
import 'package:multi_store_ecommerce_app/app/routes/app_pages.dart';
import 'package:multi_store_ecommerce_app/widgets/custom_appbar.dart';
import 'package:multi_store_ecommerce_app/widgets/detail_page_bottom_bar.dart';

import '../controllers/change_password_controller.dart';

class ChangePasswordView extends GetView<ChangePasswordController> {
  const ChangePasswordView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ScrollWrapper(
        appBar: const CustomAppBar(
          currentPage: Routes.CHANGE_PASSWORD,
          title: 'Change Password',
        ),
        bottomNavigationBar: const DetailPageBottomBar(),
        slivers: [
          SliverMaxWidthBox(
            maxWidth: 480,
            sliver: SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Current Password'.tr, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    TextField(
                      controller: controller.currentPasswordController,
                      obscureText: !controller.isCurrentPassVisible.value,
                      decoration: InputDecoration(
                        hintText: 'Current password'.tr,
                        suffixIcon: IconButton(
                          onPressed: controller.isCurrentPassVisible.toggle,
                          icon: Icon(
                            controller.isCurrentPassVisible.value
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text('New Password'.tr, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    TextField(
                      controller: controller.newPasswordController,
                      obscureText: !controller.isNewPassVisible.value,
                      decoration: InputDecoration(
                        hintText: 'At least 6 characters'.tr,
                        suffixIcon: IconButton(
                          onPressed: controller.isNewPassVisible.toggle,
                          icon: Icon(
                            controller.isNewPassVisible.value
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text('Confirm New Password'.tr, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    TextField(
                      controller: controller.confirmPasswordController,
                      obscureText: !controller.isNewPassVisible.value,
                      decoration: InputDecoration(hintText: 'Re-enter new password'.tr),
                    ),
                    const SizedBox(height: 28),
                    ElevatedButton(
                      onPressed: controller.isSaving.value
                          ? null
                          : () async {
                              final bool success = await controller.changePassword();
                              if (success) Get.back();
                            },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: controller.isSaving.value
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text('Update Password'.tr),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
