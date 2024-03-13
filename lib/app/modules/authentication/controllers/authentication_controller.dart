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
  String _smsCode = "";
  String? _verificationId;
  final FirebaseAuth _auth = FirebaseAuth.instance;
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

      if (afterLoginRoute != null) {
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
    print('Forget password');
  }

  Future<void> verifyPhone() async {
    try {
      final PhoneCodeAutoRetrievalTimeout autoRetrieve = (String verId) {
        this._verificationId = verId;
      };
      final void Function(String verId, int? forceCodeResend) smsCodeSent =
          (String verId, int? forceCodeResend) {
        this._verificationId = verId;
      };
      final PhoneVerificationCompleted verifiedSuccess = (credential) async {
        print(credential.providerId + "    --------      AUTO VERIFY");
      };

      final PhoneVerificationFailed verificationFailed =
          (Exception exception) {};

      await _auth.verifyPhoneNumber(
        phoneNumber: this._countryCode + this.phone.text.trim(),
        codeAutoRetrievalTimeout: autoRetrieve,
        codeSent: smsCodeSent,
        timeout: const Duration(seconds: 120),
        verificationCompleted: verifiedSuccess,
        verificationFailed: verificationFailed,
      );
    } catch (e) {
      print("What Was the problem" + e.toString());
    }
  }

  Future<void> loginByPhone(String smsCode) async {
    isAuthProcessing(true);
    await _userService.globalLogin(loginby: "phone", credential: {
      'verificationId': loginForm.value['email'],
      'smsCode': loginForm.value['password'],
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
  }
}
