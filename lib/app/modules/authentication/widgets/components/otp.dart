import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pin_code_text_field/pin_code_text_field.dart';

import '../../controllers/authentication_controller.dart';

class OTP extends GetWidget<AuthenticationController> {
  final String phone;
  OTP(this.phone);
  TextEditingController _phone = new TextEditingController();
  TextEditingController otp = new TextEditingController();
  String _countryCode = "+91";
  String _smsCode = "";
  String? _verificationId;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isSigningIn = false;
  @override
  void initState() {
    // TODO: implement initState
    _phone.text = controller.phone as String;
    verifyPhone();
    // controller.initState();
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
        phoneNumber: this._countryCode + this._phone.text.trim(),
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

  // void signIn() async {
  //   final AuthCredential credential = PhoneAuthProvider.credential(
  //       verificationId: _verificationId!, smsCode: _smsCode.trim());
  //   signInWithCredential(credential);
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.green,
        leading: IconButton(
            icon: Icon(
              Icons.arrow_back_ios,
              color: Colors.white,
            ),
            onPressed: () {
              // Navigator.pushReplacement(
              //     context,
              //     MaterialPageRoute(
              //         builder: (BuildContext context) => Login()));
            }),
      ),
      body: Container(
        color: Colors.green,
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.width * 0.85,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0).copyWith(bottom: 0),
                      child: Text("Verify Your Mobile Number",
                          style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                    ),
                    Image.asset('assets/login.png', width: 250, height: 250)
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32))),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 12, top: 32),
                      child: Text("Otp Verification",
                          style: GoogleFonts.poppins(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 18)),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text(
                          "Please enter OTP sent to your mobile number +91 ${_phone.text}",
                          style: GoogleFonts.poppins(
                              color: Colors.black,
                              fontWeight: FontWeight.w500,
                              fontSize: 16)),
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    Center(
                      child: PinCodeTextField(
                        autofocus: true,
                        controller: otp,
                        highlight: true,
                        highlightColor: Colors.black,
                        defaultBorderColor: Colors.black.withOpacity(0.3),
                        hasTextBorderColor: Colors.black,
                        maxLength: 6,
                        pinBoxRadius: 12,
                        onDone: (text) {
                          _smsCode = text;
                        },
                        pinBoxWidth: 45,
                        pinBoxHeight: 45,
                        wrapAlignment: WrapAlignment.spaceAround,
                        pinBoxDecoration:
                            ProvidedPinBoxDecoration.defaultPinBoxDecoration,
                        pinTextStyle: TextStyle(
                            fontSize: 22.0,
                            color: Colors.black,
                            fontWeight: FontWeight.bold),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Didn't receive the code? ",
                          style: GoogleFonts.poppins(
                              color: Colors.black,
                              fontWeight: FontWeight.w500,
                              fontSize: 16),
                        ),
                        TextButton(
                            onPressed: verifyPhone,
                            child: Text(
                              "RESEND",
                              style: GoogleFonts.poppins(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16),
                            ))
                      ],
                    ),
                    SizedBox(
                      height: 14,
                    ),
                    Center(
                      child: MaterialButton(
                          elevation: 0,
                          minWidth: MediaQuery.of(context).size.width * 0.9,
                          height: 50,
                          color: Colors.green,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: 10.0, horizontal: 42.0),
                            child: Text(
                              "LogIn",
                              style: GoogleFonts.poppins(
                                  color: Colors.white, fontSize: 18),
                            ),
                          ),
                          onPressed: () {
                            if (_smsCode.length == 6) {
                              controller.loginByPhone(_smsCode);
                            } else {
                              Fluttertoast.showToast(
                                  msg: 'Please enter a valid OTP');
                            }
                          }),
                    ),
                    SizedBox(height: 30),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  // signInWithCredential(AuthCredential credential) async {
  //   User user;
  //   try {
  //     final authRes = await _auth.signInWithCredential(credential);
  //     user = authRes.user!;
  //     if (user != null) {
  //       await UserProvider().getUserDetails();
  //       if (UserProvider().pincode != null) {
  //         await Navigator.pushReplacement(
  //             context,
  //             MaterialPageRoute(
  //                 builder: (BuildContext context) => HomeScreen()));
  //       } else {
  //         await Navigator.pushReplacement(
  //             context,
  //             MaterialPageRoute(
  //                 builder: (BuildContext context) => SelectAddress()));
  //       }
  //     } else {
  //       print('ccv');
  //     }
  //   } catch (err) {
  //     setState(() {});
  //     print(err.toString());
  //   }
  // }
}
