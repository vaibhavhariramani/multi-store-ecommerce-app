import 'package:flutter_test/flutter_test.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:multi_store_ecommerce_app/app/forms/auth_form.dart';

/// Sign-in and sign-up validation. These forms gate every call to
/// UserService.globalLogin, so they are the first line of defence against
/// sending bad credentials to Firebase Auth.
void main() {
  group('Sign-in form', () {
    late FormGroup form;
    setUp(() => form = AuthForm.login..reset());

    test('is invalid when empty', () {
      expect(form.valid, isFalse);
      expect(form.control('email').hasError(ValidationMessage.required), isTrue);
      expect(form.control('password').hasError(ValidationMessage.required), isTrue);
    });

    test('rejects a malformed email', () {
      form.control('email').value = 'not-an-email';
      form.control('password').value = 'secret1';
      expect(form.control('email').hasError(ValidationMessage.email), isTrue);
      expect(form.valid, isFalse);
    });

    test('accepts a valid email and any non-empty password', () {
      form.control('email').value = 'shopper@example.com';
      form.control('password').value = 'x';
      expect(form.valid, isTrue);
    });
  });

  group('Sign-up form', () {
    late FormGroup form;
    setUp(() => form = AuthForm.register..reset());

    void fillValid() {
      form.control('name').value = 'Asha';
      form.control('phone').value = '9876543210';
      form.control('email').value = 'asha@example.com';
      form.control('password').value = 'abc123';
      form.control('confirm_password').value = 'abc123';
    }

    test('accepts a complete, consistent registration', () {
      fillValid();
      expect(form.valid, isTrue);
    });

    test('phone is optional', () {
      fillValid();
      form.control('phone').value = null;
      expect(form.valid, isTrue);
    });

    test('rejects a phone number that is not 10 digits', () {
      fillValid();
      form.control('phone').value = '12345';
      expect(form.control('phone').invalid, isTrue);
      expect(form.valid, isFalse);
    });

    test('requires the password to mix letters and digits', () {
      fillValid();
      form.control('password').value = 'abcdef';
      form.control('confirm_password').value = 'abcdef';
      expect(form.control('password').invalid, isTrue);
    });

    test('rejects passwords shorter than 6 characters', () {
      fillValid();
      form.control('password').value = 'ab1';
      form.control('confirm_password').value = 'ab1';
      expect(form.control('password').invalid, isTrue);
    });

    test('rejects a confirmation that does not match', () {
      fillValid();
      form.control('confirm_password').value = 'abc124';
      expect(form.valid, isFalse);
      expect(form.control('confirm_password').hasError(ValidationMessage.mustMatch), isTrue);
    });
  });
}
