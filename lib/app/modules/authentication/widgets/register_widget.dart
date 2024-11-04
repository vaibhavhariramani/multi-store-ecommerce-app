import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../utils/input_fields/form_input_field.dart';
import '../../utils/input_fields/phone_input_field.dart';
import '../controllers/authentication_controller.dart';

class RegisterWidget extends GetWidget<AuthenticationController> {
  const RegisterWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: ReactiveFormBuilder(
        form: () => controller.registerForm,
        builder: (BuildContext context, FormGroup _form, Widget? child) {
          return Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FormTextInputField(
                  formControlName: 'name',
                  hintText: 'Full Name'.tr + "*",
                  // onEditingComplete: () => _form.focus('phone'),
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  validationMessages: {
                    ValidationMessage.required: (control) =>
                        'Name can not be empty'.tr,
                  },
                ),
                const Divider(),
                PhoneInputField(
                    // onEditingComplete: () => _form.focus('email'),
                    ),
                SizedBox(
                  width: Get.width * 0.03,
                ),
                const Divider(),
                FormTextInputField(
                  formControlName: 'email',
                  hintText: 'Email Address'.tr + "*",
                  // onEditingComplete: () => _form.focus('password'),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validationMessages: {
                    ValidationMessage.required: (control) =>
                        'Email must not be empty'.tr,
                    ValidationMessage.email: (control) =>
                        'Must be a valid email'.tr,
                  },
                ),
                const Divider(),
                Visibility(
                  visible: true,
                  child: FormTextInputField(
                    formControlName: 'password',
                    hintText: 'Password'.tr,
                    obscureValue: !controller.isRegisterPassVisible.value,
                    onTogglePassword: () =>
                        controller.isRegisterPassVisible.toggle(),
                    // onEditingComplete: () => _form.focus('confirm_password'),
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
                ),
                const Divider(),
                Visibility(
                  visible: true,
                  child: FormTextInputField(
                    formControlName: 'confirm_password',
                    hintText: 'Confirm Password'.tr,
                    obscureValue:
                        !controller.isRegisterConfirmPassVisible.value,
                    onTogglePassword: () =>
                        controller.isRegisterConfirmPassVisible.toggle(),
                    // onEditingComplete: () => _form.unfocus(),
                    keyboardType: TextInputType.visiblePassword,
                    textInputAction: TextInputAction.done,
                    validationMessages: {
                      ValidationMessage.required: (control) =>
                          'Confirm password can not be empty'.tr,
                      ValidationMessage.mustMatch: (control) =>
                          'Passowrd & Confirm Password must be same'.tr,
                    },
                  ),
                ),
                Divider(
                  height: Get.height * 0.02,
                ),
                RichText(
                  textScaleFactor: 1.0,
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
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w400,
                              fontStyle: FontStyle.normal,
                              fontSize: 14,
                              letterSpacing: -0.28,
                              decoration: TextDecoration.underline,
                            ),
                      )
                    ],
                  ),
                ),
                Divider(
                  height: Get.height * 0.02,
                ),
                MaterialButton(
                  onPressed: controller.registerWithEmail,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Get.width * 0.02),
                    side: const BorderSide(
                      color: Colors.green,
                    ),
                  ),
                  minWidth: double.maxFinite,
                  height: Get.height * 0.06,
                  child: Center(
                    child: Text(
                      "Register".tr,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: Colors.green,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontStyle: FontStyle.normal,
                            letterSpacing: -0.28,
                          ),
                    ),
                  ),
                ),
                // AnimatedSubmitButton(
                //   color: Colors.green,
                //   onPressed: controller.registerWithEmail,
                //   buttonText: "Register".tr,
                // ),
                Divider(
                  height: Get.height * 0.04,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
