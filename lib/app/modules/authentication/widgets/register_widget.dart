import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../../../themes/app_theme.dart';
import '../../../routes/app_pages.dart';
import '../../utils/input_fields/form_input_field.dart';
import '../../utils/input_fields/phone_input_field.dart';
import '../controllers/authentication_controller.dart';

class RegisterWidget extends GetWidget<AuthenticationController> {
  const RegisterWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ReactiveFormBuilder(
        form: () => controller.registerForm,
        builder: (BuildContext context, FormGroup _form, Widget? child) {
          return Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FormTextInputField(
                  formControlName: 'name',
                  hintText: '${'Full Name'.tr}*',
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  validationMessages: {
                    ValidationMessage.required: (control) =>
                        'Name can not be empty'.tr,
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                const PhoneInputField(),
                const SizedBox(height: AppSpacing.sm),
                FormTextInputField(
                  formControlName: 'email',
                  hintText: '${'Email Address'.tr}*',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validationMessages: {
                    ValidationMessage.required: (control) =>
                        'Email must not be empty'.tr,
                    ValidationMessage.email: (control) =>
                        'Must be a valid email'.tr,
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                FormTextInputField(
                  formControlName: 'password',
                  hintText: 'Password'.tr,
                  obscureValue: !controller.isRegisterPassVisible.value,
                  onTogglePassword: () =>
                      controller.isRegisterPassVisible.toggle(),
                  keyboardType: TextInputType.visiblePassword,
                  textInputAction: TextInputAction.next,
                  validationMessages: {
                    ValidationMessage.required: (control) =>
                        'The password must not be empty'.tr,
                    ValidationMessage.minLength: (control) =>
                        'The password must be at least 6 characters'.tr,
                    ValidationMessage.pattern: (control) =>
                        'Passowrd should be alphanumeric'.tr,
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                FormTextInputField(
                  formControlName: 'confirm_password',
                  hintText: 'Confirm Password'.tr,
                  obscureValue:
                      !controller.isRegisterConfirmPassVisible.value,
                  onTogglePassword: () =>
                      controller.isRegisterConfirmPassVisible.toggle(),
                  keyboardType: TextInputType.visiblePassword,
                  textInputAction: TextInputAction.done,
                  validationMessages: {
                    ValidationMessage.required: (control) =>
                        'Confirm password can not be empty'.tr,
                    ValidationMessage.mustMatch: (control) =>
                        'Passowrd & Confirm Password must be same'.tr,
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                RichText(
                  textAlign: TextAlign.left,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: "By Continue, Agree our ".tr,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w400,
                              fontStyle: FontStyle.normal,
                              fontSize: 14,
                              letterSpacing: -0.28,
                            ),
                      ),
                      TextSpan(
                        text: "Terms & Conditions".tr,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w400,
                              fontStyle: FontStyle.normal,
                              fontSize: 14,
                              letterSpacing: -0.28,
                              decoration: TextDecoration.underline,
                            ),
                      ),
                      TextSpan(
                        text: " and Acknowledgement read our ".tr,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w400,
                              fontStyle: FontStyle.normal,
                              fontSize: 14,
                              letterSpacing: -0.28,
                            ),
                      ),
                      TextSpan(
                        text: "Privacy policy".tr,
                        recognizer: TapGestureRecognizer()
                          ..onTap = () => Get.toNamed(
                                Routes.WEBVIEW,
                                arguments: {
                                  'title': 'Privacy Policy',
                                  'url': 'https://vaibhavhariramani.github.io/local-bazaar/privacy/',
                                },
                              ),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w400,
                              fontStyle: FontStyle.normal,
                              fontSize: 14,
                              letterSpacing: -0.28,
                              decoration: TextDecoration.underline,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: controller.registerWithEmail,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text("Register".tr),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
  }
}
