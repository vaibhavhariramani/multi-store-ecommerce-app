import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../../../services/location_service.dart';
import 'form_input_field.dart';

class PhoneInputField extends GetWidget<LocationService> {
  final Function()? onEditingComplete;
  const PhoneInputField({
    Key? key,
    this.onEditingComplete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FormTextInputField(
      formControlName: 'phone',
      hintText: 'Mobile Number'.tr,
      onEditingComplete: onEditingComplete,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      validationMessages: {
        ValidationMessage.pattern: (Object value) =>
            "Please enter a valid phone number".tr,
      },
      // prefix: controller.selectedCountry.value == null
      //     ? null
      //     : Obx(
      //         () => DecoratedBox(
      //           decoration: BoxDecoration(
      //             border: Border(
      //               bottom: BorderSide(
      //                 color: Get.isDarkMode
      //                     ? Theme.of(context).indicatorColor.withOpacity(0.5)
      //                     : Theme.of(context).indicatorColor,
      //               ),
      //             ),
      //           ),
      //           child: ClipRRect(
      //             clipBehavior: Clip.hardEdge,
      //             child: InkWell(
      //               onTap: () {
      //                 CountryPicker.pick(
      //                   context,
      //                   onContryPicked: (Country? _country) {
      //                     Get.find<LocationService>().selectedCountry(_country);
      //                   },
      //                 );
      //               },
      //               child: Padding(
      //                 padding: Theme.of(context)
      //                         .inputDecorationTheme
      //                         .contentPadding ??
      //                     const EdgeInsets.symmetric(
      //                       vertical: 15,
      //                     ),
      //                 child: Row(
      //                   mainAxisSize: MainAxisSize.min,
      //                   crossAxisAlignment: CrossAxisAlignment.center,
      //                   mainAxisAlignment: MainAxisAlignment.center,
      //                   children: [
      //                     // CountryPickerUtils.getDefaultFlagImage(
      //                     //   controller.selectedCountry.value!,
      //                     // ),
      //                     // SizedBox(
      //                     //   width: Get.width * 0.01,
      //                     // ),
      //                     Text(
      //                       controller.selectedCountry.value == null
      //                           ? ''
      //                           : "+${controller.selectedCountry.value?.phoneCode ?? ''}",
      //                       textScaleFactor:1.0,
      //                       style:
      //                           Theme.of(context).textTheme.subtitle2?.copyWith(
      //                                 color: Theme.of(context)
      //                                     .inputDecorationTheme
      //                                     .hintStyle
      //                                     ?.color,
      //                                 fontSize: Theme.of(context)
      //                                     .inputDecorationTheme
      //                                     .hintStyle
      //                                     ?.fontSize,
      //                               ),
      //                     ),

      //                     SizedBox(
      //                       width: Get.width * 0.01,
      //                     ),
      //                     Text(
      //                       controller.selectedCountry.value == null
      //                           ? ''
      //                           : '(${controller.selectedCountry.value?.iso3Code ?? ''})',
      //                       textScaleFactor:1.0,
      //                       style:
      //                           Theme.of(context).textTheme.subtitle2?.copyWith(
      //                                 color: Theme.of(context)
      //                                     .inputDecorationTheme
      //                                     .hintStyle
      //                                     ?.color,
      //                                 fontSize: Theme.of(context)
      //                                     .inputDecorationTheme
      //                                     .hintStyle
      //                                     ?.fontSize,
      //                               ),
      //                     ),
      //                     SizedBox(
      //                       width: Get.width * 0.01,
      //                     ),
      //                     SizedBox.square(
      //                       dimension: Theme.of(context)
      //                               .inputDecorationTheme
      //                               .hintStyle
      //                               ?.fontSize ??
      //                           20,
      //                       child: Image.asset(
      //                         'assets/icons/arrow-down.png',
      //                         color: Theme.of(context)
      //                             .inputDecorationTheme
      //                             .hintStyle
      //                             ?.color,
      //                       ),
      //                     ),
      //                   ],
      //                 ),
      //               ),
      //             ),
      //           ),
      //         ),
      //       ),
    );
  }
}
