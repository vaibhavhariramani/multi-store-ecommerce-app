import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:keyboard_dismisser/keyboard_dismisser.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../../../themes/app_theme.dart';
import '../../utils/input_fields/form_input_field.dart';
import '../controllers/authentication_controller.dart';

class LoginWidget extends GetWidget<AuthenticationController> {
  const LoginWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ReactiveFormBuilder(
        form: () => controller.loginForm,
        builder: (BuildContext context, FormGroup _form, Widget? child) {
          return Obx(
            () => KeyboardDismisser(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                // mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  FormTextInputField(
                    formControlName: 'email',
                    hintText: 'Email Address'.tr,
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
                    obscureValue: !controller.isLoginPassVisible.value,
                    onTogglePassword: () =>
                        controller.isLoginPassVisible.toggle(),
                    keyboardType: TextInputType.visiblePassword,
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: controller.login,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text("Login".tr),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: controller.forgetPassword,
                    child: Text('Forgot Password?'.tr),
                  ),
                ],
              ),
            ),
          );
        },
      );
  }
}
