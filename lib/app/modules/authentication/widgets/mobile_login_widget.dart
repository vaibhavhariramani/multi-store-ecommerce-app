import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/authentication_controller.dart';

class MobileLoginWidget extends GetWidget<AuthenticationController> {
  const MobileLoginWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Obx(
        () => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!controller.isOtpSent.value) ..._buildPhoneStep(context),
            if (controller.isOtpSent.value) ..._buildOtpStep(context),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildPhoneStep(BuildContext context) {
    return [
      Text(
        'Enter your mobile number to receive an OTP'.tr,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      const SizedBox(height: 14),
      TextField(
        controller: controller.phone,
        keyboardType: TextInputType.phone,
        style: Theme.of(context).textTheme.bodyLarge,
        decoration: InputDecoration(
          hintText: 'Phone number'.tr,
          prefixIcon: const Icon(Icons.phone_outlined),
        ),
      ),
      const SizedBox(height: 16),
      SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: controller.isSendingOtp.value ? null : controller.sendOtp,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: controller.isSendingOtp.value
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text('Get OTP'.tr),
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildOtpStep(BuildContext context) {
    final TextEditingController otpController = TextEditingController();
    return [
      Text(
        '${'Enter the OTP sent to'.tr} ${controller.phone.text}',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      const SizedBox(height: 14),
      TextField(
        controller: otpController,
        keyboardType: TextInputType.number,
        maxLength: 6,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              letterSpacing: 8,
            ),
        decoration: InputDecoration(
          counterText: '',
          hintText: '••••••',
        ),
      ),
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: controller.isSendingOtp.value ? null : controller.sendOtp,
          child: Text('Resend OTP'.tr),
        ),
      ),
      const SizedBox(height: 8),
      SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: controller.isAuthProcessing.value
              ? null
              : () => controller.loginByPhone(otpController.text.trim()),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: controller.isAuthProcessing.value
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text('Verify & Login'.tr),
          ),
        ),
      ),
      const SizedBox(height: 4),
      TextButton(
        onPressed: () => controller.isOtpSent(false),
        child: Text('Change phone number'.tr),
      ),
    ];
  }
}
