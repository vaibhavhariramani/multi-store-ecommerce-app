import 'package:country_pickers/country.dart';
import 'package:country_pickers/country_pickers.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';
import '../../../../services/location_service.dart';
import '../../../routes/app_pages.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../../utils/wrapper_files/padding_wrapper.dart';
import '../../utils/wrapper_files/scroll_wrapper.dart';
import '../controllers/authentication_controller.dart';
import '../widgets/components/auth_custom_divider.dart';
import '../widgets/components/social_media_auth_button.dart';
import '../widgets/country_picker.dart';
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
          : ScrollWrapper(
              slivers: [
                SliverSafeArea(
                  sliver: PaddingWrapper(
                    isSliverItem: true,
                    bottomPadding: Get.height * 0.02,
                    child: SliverToBoxAdapter(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: MaterialButton(
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            String? _afterLoginRoute;
                            if (Get.parameters.containsKey('then')) {
                              _afterLoginRoute = Get.parameters['then'];
                            }
                            if (_afterLoginRoute != null) {
                              if (_afterLoginRoute == "2" ||
                                  _afterLoginRoute == "3") {
                                Get.find<DashboardController>()
                                    .changeTab(int.tryParse(_afterLoginRoute)!);
                                Get.back();
                              } else {
                                Get.back();
                              }
                            } else {
                              Get.offNamed(Routes.DASHBOARD);
                            }
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "Skip Sign In",
                                textScaleFactor: 1.0,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(
                                      color: Theme.of(context).disabledColor,
                                    ),
                              ),
                              Icon(
                                IconlyLight.arrow_right_2,
                                size: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.fontSize,
                                color: Theme.of(context).disabledColor,
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                _buildAppBar(context),
                _buildTabButtons(context),
                SliverPadding(
                  padding: EdgeInsets.only(
                    left: Get.width * 0.05,
                    right: Get.width * 0.05,
                    top: Get.width * 0.05,
                  ),
                  sliver: SliverVisibility(
                    visible: controller.currentTabIndex.value == 0 &&
                        !controller.mobileloginbool.value,
                    sliver: const LoginWidget(),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.symmetric(
                    horizontal: Get.width * 0.05,
                  ),
                  sliver: SliverVisibility(
                    visible: controller.currentTabIndex.value == 1 &&
                        !controller.mobileloginbool.value,
                    sliver: const RegisterWidget(),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.symmetric(
                    horizontal: Get.width * 0.05,
                  ),
                  sliver: SliverVisibility(
                    visible: controller.mobileloginbool.value,
                    sliver: const MobileLoginWidget(),
                  ),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: Get.width * 0.05,
                      right: Get.width * 0.05,
                      bottom: MediaQuery.of(context).viewInsets.bottom == 0
                          ? 0
                          : Get.width * 0.05,
                      top: controller.currentTabIndex.value == 0
                          ? Get.height * 0.09
                          : 0,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const AuthCustomDivider(
                          title: 'Login',
                        ),
                        const Divider(),
                        Flexible(
                          child: AuthSocialMediaButtons(
                            isProcessing: (bool _processing) {
                              controller.isAuthProcessing(_processing);
                            },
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

  Widget _buildAppBar(BuildContext context) {
    return PaddingWrapper(
      isSliverItem: true,
      bottomPadding: Get.height * 0.02,
      child: SliverToBoxAdapter(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: RichText(
                textScaleFactor: 1.0,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: controller.currentTabIndex.value == 0
                          ? "Login Here".tr
                          : "Register Here".tr,
                      style: Theme.of(Get.context!)
                          .appBarTheme
                          .titleTextStyle!
                          .copyWith(color: Colors.green),
                    ),
                    const TextSpan(text: '\n'),
                    TextSpan(
                      text: controller.currentTabIndex.value == 0
                          ? "Hello, Welcome".tr
                          : "Create your account".tr,
                      style: Theme.of(Get.context!)
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            fontStyle: FontStyle.normal,
                            letterSpacing: -0.28,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            Card(
              elevation: 0,
              color: Theme.of(Get.context!).scaffoldBackgroundColor,
              clipBehavior: Clip.antiAliasWithSaveLayer,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Get.width * 0.1)),
              child: InkWell(
                onTap: () {
                  CountryPicker.pick(
                    context,
                    onContryPicked: (Country? _country) {
                      Get.find<LocationService>().selectedCountry(_country);
                    },
                  );
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Material(
                      color: Theme.of(Get.context!).scaffoldBackgroundColor,
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAliasWithSaveLayer,
                      elevation: 2,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 2.0 * 16,
                          minHeight: 2.0 * 16,
                          maxWidth: 2.0 * 16,
                          maxHeight: 2.0 * 16,
                        ),
                        child: controller.selectedCountry != null
                            ? CountryPickerUtils.getDefaultFlagImage(
                                controller.selectedCountry!,
                              )
                            : Center(
                                child: CircularProgressIndicator(
                                  color: Theme.of(Get.context!).indicatorColor,
                                ),
                              ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_drop_down_rounded,
                      color: Theme.of(Get.context!).iconTheme.color,
                      size: 30,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButtons(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsets.symmetric(
        horizontal: Get.width * 0.05,
      ),
      sliver: SliverToBoxAdapter(
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Theme.of(context).disabledColor,
              ),
            ),
          ),
          child: TabBar(
            controller: controller.tabController,
            onTap: controller.changeTab,
            tabs: [
              Tab(
                text: 'Login'.tr,
              ),
              Tab(
                text: 'New User'.tr,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
