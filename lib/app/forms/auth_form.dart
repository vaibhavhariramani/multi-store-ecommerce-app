import 'package:reactive_forms/reactive_forms.dart';

import '../../constants/constants.dart';

class AuthForm {
  static final FormGroup login = FormGroup({
    'email': FormControl<String>(
      validators: [
        Validators.required,
        Validators.email,
      ],
    ),
    'password': FormControl<String>(
        // validators: [
        //   Validators.required,
        //   Validators.minLength(6),
        //   Validators.pattern(passwordPattern),
        // ],
        ),
  });

  static final FormGroup register = FormGroup(
    {
      'name': FormControl<String>(
        validators: [
          Validators.required,
        ],
      ),
      'phone': FormControl<String>(
        validators: [
          Validators.pattern(phonePattern),
        ],
      ),
      'email': FormControl<String>(
        validators: [
          Validators.required,
          Validators.email,
        ],
      ),
      'password': FormControl<String>(
        validators: [
          Validators.required,
          Validators.minLength(6),
          Validators.pattern(passwordPattern),
        ],
      ),
      'confirm_password': FormControl<String>(
          // validators: [
          //   Validators.required,
          // ],
          ),
    },
    // validators: [
    //   Validators.mustMatch('password', 'confirm_password'),
    // ],
  );
}
