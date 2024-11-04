import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reactive_forms/reactive_forms.dart';

class FormTextInputField extends StatelessWidget {
  final int maxLines;
  final bool readOnly;
  final String formControlName;
  final String hintText;
  final Map<String, String Function(Object)>? validationMessages;
  final bool obscureValue;
  final VoidCallback? onTogglePassword;
  final VoidCallback? onEditingComplete;
  final TextInputAction textInputAction;
  final TextInputType keyboardType;
  final Widget? prefix;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final InputBorder? border;
  final EdgeInsetsGeometry? contentPadding;

  const FormTextInputField({
    Key? key,
    this.maxLines = 1,
    this.readOnly = false,
    required this.formControlName,
    required this.hintText,
    this.validationMessages,
    this.obscureValue = false,
    this.onTogglePassword,
    this.prefix,
    this.prefixIcon,
    this.suffixIcon,
    this.border,
    this.contentPadding,
    this.onEditingComplete,
    required this.textInputAction,
    required this.keyboardType,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ReactiveTextField(
      maxLines: keyboardType == TextInputType.visiblePassword ? 1 : maxLines,
      readOnly: readOnly,
      formControlName: formControlName,
      validationMessages: validationMessages,
      obscureText:
          hintText.toLowerCase().contains('password') ? obscureValue : false,
      cursorColor: Theme.of(context).textSelectionTheme.cursorColor,
      style: Theme.of(context).inputDecorationTheme.hintStyle?.copyWith(
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
      showErrors: (control) =>
          control.invalid && (control.touched || control.dirty),
      onEditingComplete: onEditingComplete as Function(FormControl<Object?>)?,
      textInputAction: textInputAction,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: Theme.of(context).inputDecorationTheme.hintStyle,
        contentPadding: contentPadding ??
            Theme.of(context).inputDecorationTheme.contentPadding,
        // contentPadding: EdgeInsets.zero,
        icon: prefix,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon ??
            (hintText.toLowerCase().contains('password')
                ? IconButton(
                    onPressed: onTogglePassword,
                    icon: Icon(
                      obscureValue ? Icons.visibility_off : Icons.visibility,
                      color: Theme.of(context)
                          .inputDecorationTheme
                          .hintStyle
                          ?.color,
                    ),
                  )
                : null),
        border: border ??
            UnderlineInputBorder(
              borderSide: BorderSide(
                color: Get.isDarkMode
                    ? Theme.of(context).indicatorColor.withOpacity(0.5)
                    : Theme.of(context).indicatorColor,
              ),
            ),
        enabledBorder: border ??
            UnderlineInputBorder(
              borderSide: BorderSide(
                color: Get.isDarkMode
                    ? Theme.of(context).indicatorColor.withOpacity(0.5)
                    : Theme.of(context).indicatorColor,
              ),
            ),
        errorBorder: border ??
            UnderlineInputBorder(
              borderSide: BorderSide(
                color: Get.isDarkMode
                    ? Theme.of(context).indicatorColor.withOpacity(0.5)
                    : Theme.of(context).indicatorColor,
              ),
            ),
        focusedBorder: border ??
            UnderlineInputBorder(
              borderSide: BorderSide(
                color: Get.isDarkMode
                    ? Theme.of(context).indicatorColor.withOpacity(0.5)
                    : Theme.of(context).indicatorColor,
              ),
            ),
        focusedErrorBorder: border ??
            UnderlineInputBorder(
              borderSide: BorderSide(
                color: Get.isDarkMode
                    ? Theme.of(context).indicatorColor.withOpacity(0.5)
                    : Theme.of(context).indicatorColor,
              ),
            ),
        disabledBorder: border ??
            UnderlineInputBorder(
              borderSide: BorderSide(
                color: Get.isDarkMode
                    ? Theme.of(context).indicatorColor.withOpacity(0.5)
                    : Theme.of(context).indicatorColor,
              ),
            ),
      ),
    );
  }
}
