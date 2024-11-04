import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:keyboard_dismisser/keyboard_dismisser.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../utils/input_fields/form_input_field.dart';
import '../controllers/authentication_controller.dart';

class LoginWidget extends GetWidget<AuthenticationController> {
  const LoginWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: ReactiveFormBuilder(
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
                      obscureValue: !controller.isLoginPassVisible.value,
                      onTogglePassword: () =>
                          controller.isLoginPassVisible.toggle(),
                      // onEditingComplete: () => _form.unfocus(),
                      keyboardType: TextInputType.visiblePassword,
                      textInputAction: TextInputAction.done,
                      // validationMessages: (control) => {
                      //   ValidationMessage.required:
                      //       'The password must not be empty'.tr,
                      //   ValidationMessage.minLength:
                      //       'The password must be at least 6 characters'.tr,
                      //   ValidationMessage.pattern:
                      //       'Passowrd should be alphanumeric'.tr
                      // },
                    ),
                  ),
                  Divider(
                    height: Get.height * 0.05,
                  ),
                  MaterialButton(
                    onPressed: controller.login,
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
                        "Login".tr,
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
                  //   onPressed: controller.login,
                  //   buttonText: "Login".tr,
                  // ),
                  Divider(
                    height: Get.height * 0.08,
                  ),
                  // MaterialButton(
                  //   onPressed: controller.forgetPassword,
                  //   materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  //   child: Text(
                  //     'Forgot Password'.tr,
                  //     style: Theme.of(context).textTheme.button?.copyWith(
                  //           color: Theme.of(context).textTheme.bodyText1?.color,
                  //           fontSize: 16,
                  //           fontWeight: FontWeight.bold,
                  //           fontStyle: FontStyle.normal,
                  //           letterSpacing: -0.28,
                  //         ),
                  //   ),
                  // ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
