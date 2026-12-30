import 'package:bot_toast/bot_toast.dart';
import 'package:country_pickers/country.dart';
import 'package:country_pickers/utils/utils.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../../../services/location_service.dart';
import '../../../../services/user_service.dart';
import '../../../forms/auth_form.dart';
import '../../../routes/app_pages.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../../utils/navigator/model/nested_nav_model.dart';

/// The dashboard's tabs (/profile, /favorites) aren't pages of their own, so
/// opening one by name shows the error page. Opens the dashboard on that tab
/// instead; returns false when [route] isn't one.
bool openDashboardTab(String? route) {
  if (route != Routes.PROFILE && route != Routes.FAVORITES) return false;
  final int tab = NestedNavPages.routes
      .indexWhere((NestedNavModel tab) => tab.page.name == route);
  Get.offAllNamed(Routes.DASHBOARD, arguments: {'tab': tab});
  return true;
}

class AuthenticationController extends GetxController
    with GetSingleTickerProviderStateMixin {
  late TabController tabController;

  final RxInt currentTabIndex = 0.obs;
  RxBool mobileloginbool = false.obs;
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  TextEditingController phone = new TextEditingController();

  final FormGroup loginForm = AuthForm.login;

  final FormGroup registerForm = AuthForm.register;

  final RxBool isLoginPassVisible = true.obs,
      isRegisterPassVisible = false.obs,
      isRegisterConfirmPassVisible = false.obs,
      isAuthProcessing = false.obs;

  static final UserService _userService = UserService.to;

  static final LocationService _locationService = LocationService.to;

  Country? get selectedCountry => _locationService.selectedCountry.value;
  String _countryCode = "+91";
  String? _verificationId;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final RxBool isOtpSent = false.obs;
  final RxBool isSendingOtp = false.obs;
  @override
  void onInit() {
    tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: currentTabIndex.value,
    );

    super.onInit();
  }

  void changeTab(int index) {
    currentTabIndex(index);
  }

  void _checkUserAndNavigate() async {
    print("User Authenticated ,Now checking permission and routing ");
    await Future.delayed(300.milliseconds, () {
      String? afterLoginRoute;

      if (Get.parameters.containsKey('then')) {
        afterLoginRoute = Get.parameters['then']!;
      }

      if (openDashboardTab(afterLoginRoute)) return;

      if (afterLoginRoute == "1" || afterLoginRoute == "2") {
        // These come from DashboardController.changeTab() redirecting here
        // for an auth-gated tab (index 1 = Favorites, 2 = Cart) - "then" is
        // a tab index, not a route path, so switch tabs on the existing
        // Dashboard instead of treating it as Get.offNamed's argument
        // (which would 404, since "1"/"2" aren't real route names).
        if (Get.isRegistered<DashboardController>()) {
          Get.find<DashboardController>().changeTab(int.parse(afterLoginRoute!));
          Get.back();
        } else {
          Get.offNamed(Routes.DASHBOARD, arguments: {'tab': int.parse(afterLoginRoute!)});
        }
      } else if (afterLoginRoute != null) {
        Get.offNamed(afterLoginRoute);
      } else {
        Get.offNamed(Routes.DASHBOARD);
      }
    });
  }

  @override
  void onClose() {
    loginForm.reset();
    registerForm.reset();
    isLoginPassVisible(false);
    isRegisterPassVisible(false);
    isRegisterConfirmPassVisible(false);
    super.onClose();
  }

  void login() async {
    Get.log('loginin');
    if (loginForm.valid) {
      loginForm.unfocus();
      isAuthProcessing(true);
      await _userService.globalLogin(loginby: "login", credential: {
        'email': loginForm.value['email'],
        'password': loginForm.value['password'],
        // 'password': "P@ssw0rd!",
      }).then(
        (_loginResponse) {
          print(_loginResponse);
          isAuthProcessing(_loginResponse);
          if (_loginResponse) {
            _checkUserAndNavigate();
          }
        },
      );
    } else {
      loginForm.markAllAsTouched();
    }
  }

  void registerWithEmail() async {
    if (registerForm.valid) {
      print("Registering new User");
      print("Country Code is " + _locationService.currentCountryCode.value);
      registerForm.unfocus();
      isAuthProcessing(true);
      await _userService.globalLogin(
        loginby: "register",
        credential: {
          'name': registerForm.value['name'],
          'phone': registerForm.value['phone'] == null ||
                  registerForm.value['phone'] == ""
              ? null
              : "+${CountryPickerUtils.getCountryByIsoCode(_locationService.currentCountryCode.value).phoneCode}-${registerForm.value['phone']}",
          'email': registerForm.value['email'],
          'password': registerForm.value['password'],
          // 'password': "P@ssw0rd!",
        },
      ).then(
        (_registerResponse) {
          isAuthProcessing(_registerResponse);

          if (_registerResponse) {
            _checkUserAndNavigate();
          }
        },
      );
    } else {
      BotToast.showText(
        text: 'Registration Unsuccessful'.tr,
        duration: 2.seconds,
      );
      registerForm.markAllAsTouched();
    }
  }

  void forgetPassword() {
    final String email = (loginForm.control('email').value as String?) ?? '';
    if (email.isEmpty || loginForm.control('email').hasErrors) {
      BotToast.showText(
        text: 'Enter your email above first, then tap "Forgot Password".'.tr,
        duration: 3.seconds,
      );
      return;
    }
    _userService.sendPasswordResetEmail(email: email);
  }

  Future<void> sendOtp() async {
    if (phone.text.trim().length < 6) {
      BotToast.showText(
        text: 'Enter a valid phone number.'.tr,
        duration: 2.seconds,
      );
      return;
    }
    isSendingOtp(true);
    try {
      final PhoneCodeAutoRetrievalTimeout autoRetrieve = (String verId) {
        _verificationId = verId;
      };
      final void Function(String verId, int? forceCodeResend) smsCodeSent =
          (String verId, int? forceCodeResend) {
        _verificationId = verId;
        isSendingOtp(false);
        isOtpSent(true);
        BotToast.showText(text: 'OTP sent.'.tr, duration: 2.seconds);
      };
      final PhoneVerificationCompleted verifiedSuccess = (credential) async {
        // Some devices can auto-resolve the SMS without the user typing it
        // in; codeAutoRetrievalTimeout/codeSent above still fire either way,
        // so the manual entry path below remains the primary flow.
        Get.log('Phone auto-verification completed');
      };
      final PhoneVerificationFailed verificationFailed =
          (FirebaseAuthException exception) {
        debugPrint('[PHONE_AUTH_DEBUG] code=${exception.code} message=${exception.message}');
        isSendingOtp(false);
        BotToast.showText(
          text: exception.message ?? 'Could not send OTP. Try again.'.tr,
          duration: 3.seconds,
        );
      };

      debugPrint('[PHONE_AUTH_DEBUG] requesting OTP for ${_countryCode + phone.text.trim()}');
      await _auth.verifyPhoneNumber(
        phoneNumber: _countryCode + phone.text.trim(),
        codeAutoRetrievalTimeout: autoRetrieve,
        codeSent: smsCodeSent,
        timeout: const Duration(seconds: 120),
        verificationCompleted: verifiedSuccess,
        verificationFailed: verificationFailed,
      );
    } catch (e) {
      debugPrint('[PHONE_AUTH_DEBUG] uncaught: $e');
      isSendingOtp(false);
      BotToast.showText(
        text: 'Could not send OTP. Try again.'.tr,
        duration: 3.seconds,
      );
    }
  }

  Future<void> loginByPhone(String smsCode) async {
    if (_verificationId == null) {
      BotToast.showText(
        text: 'Request an OTP first.'.tr,
        duration: 2.seconds,
      );
      return;
    }
    isAuthProcessing(true);
    await _userService.globalLogin(loginby: "phone", credential: {
      'verificationId': _verificationId,
      'smsCode': smsCode,
    }).then(
      (_loginResponse) {
        isAuthProcessing(_loginResponse);
        if (_loginResponse) {
          _checkUserAndNavigate();
        }
      },
    );
  }
}
