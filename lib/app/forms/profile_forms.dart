import 'package:reactive_forms/reactive_forms.dart';

import '../../constants/constants.dart';

class ProfileForms {
  static final FormGroup myProfileEditForm = FormGroup({
    'first_name': FormControl<String>(
      validators: [
        Validators.required,
      ],
    ),
    'last_name': FormControl<String>(
      validators: [
        Validators.required,
      ],
    ),
    'phone': FormControl<String>(
        // validators: [
        //   // Validators.required,
        //   // Validators.pattern(phonePattern),
        // ],
        ),
  });

  static final FormGroup changeEmailForm = FormGroup({
    'email': FormControl<String>(
      validators: [
        Validators.email,
      ],
    ),
  });

  static final FormGroup changePasswordForm = FormGroup({
    'password': FormControl<String>(
      validators: [
        Validators.required,
        Validators.minLength(6),
        Validators.pattern(passwordPattern),
      ],
    ),
  });

  static final FormGroup createNewPasswordForm = FormGroup({
    'password': FormControl<String>(
      validators: [
        Validators.required,
        Validators.minLength(6),
        Validators.pattern(passwordPattern),
      ],
    ),
    'confirm_password': FormControl<String>(
      validators: [
        Validators.required,
      ],
    ),
  });
  static final FormGroup contactUsForm = FormGroup({
    'first_name': FormControl<String>(
      validators: [
        Validators.required,
      ],
    ),
    'last_name': FormControl<String>(
      validators: [
        Validators.required,
      ],
    ),
    'message': FormControl<String>(
      validators: [
        Validators.required,
      ],
    ),
  });
}
