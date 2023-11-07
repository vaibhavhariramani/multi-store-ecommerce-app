import 'package:reactive_forms/reactive_forms.dart';

class SearchForm {
  static final FormGroup form = FormGroup(
    {
      'search': FormControl<String>(),
    },
  );
}
