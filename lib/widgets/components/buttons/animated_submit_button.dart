import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:progress_loading_button/progress_loading_button.dart';

class AnimatedSubmitButton extends StatelessWidget {
  final String buttonText;
  final Future<dynamic> Function()? onPressed;
  final Color? color;
  const AnimatedSubmitButton({
    Key? key,
    required this.buttonText,
    required this.onPressed,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: LoadingButton(
        defaultWidget: Text(
          buttonText,
          textScaleFactor: 1.0,
          style: Theme.of(context)
              .textTheme
              .labelLarge!
              .copyWith(color: Colors.white),
        ),
        loadingWidget: const Padding(
          padding: EdgeInsets.all(4.0),
          child: CircularProgressIndicator(
            color: Colors.white,
          ),
        ),
        color: onPressed == null
            ? Theme.of(context).disabledColor
            : color ?? Theme.of(context).primaryColor,
        type: LoadingButtonType.Elevated,
        borderRadius: Get.width * 0.02,
        height: Get.height * 0.056,
        onPressed: onPressed,
      ),
    );
  }
}
