import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../controllers/authentication_controller.dart';
import 'components/otp.dart';

class MobileLoginWidget extends GetWidget<AuthenticationController> {
  const MobileLoginWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Scaffold(
        key: controller.scaffoldKey,
        backgroundColor: Colors.green,
        body: Container(
          color: Colors.green,
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          child: Stack(
            children: [
              // Align(
              //   alignment: Alignment.topCenter,
              //   child: Container(
              //     width: MediaQuery.of(context).size.width,
              //     height: MediaQuery.of(context).size.width * 0.9,
              //     child: Column(
              //       crossAxisAlignment: CrossAxisAlignment.center,
              //       mainAxisAlignment: MainAxisAlignment.center,
              //       mainAxisSize: MainAxisSize.max,
              //       children: [
              //         SizedBox(
              //           height: 20,
              //         ),
              //         Image.asset('assets/login.png', width: 300, height: 300)
              //       ],
              //     ),
              //   ),
              // ),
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
                        child: Text("Get Started",
                            style: GoogleFonts.poppins(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 18)),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Text(
                            "Please enter your mobile number to send the OTP",
                            style: GoogleFonts.poppins(
                                color: Colors.black,
                                fontWeight: FontWeight.w500,
                                fontSize: 16)),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8.0)
                            .copyWith(top: 30, bottom: 30, left: 24, right: 24),
                        child: Container(
                          alignment: Alignment.centerLeft,
                          height: 50,
                          decoration: BoxDecoration(
                              border: Border.all(color: Colors.black),
                              borderRadius: BorderRadius.circular(12)),
                          child: TextField(
                            controller: controller.phone,
                            showCursor: true,
                            textAlign: TextAlign.left,
                            style: GoogleFonts.poppins(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                            decoration: InputDecoration(
                              prefixIcon: Icon(Icons.phone),
                              border: InputBorder.none,
                              hintStyle: GoogleFonts.poppins(
                                color: Colors.black,
                              ),
                              hintText: "Phone No.",
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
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
                              child: Text("Get OTP",
                                  style: GoogleFonts.poppins(
                                      color: Colors.white, fontSize: 18)),
                            ),
                            onPressed: () {
                              if (controller.phone.text.length == 10) {
                                Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                        builder: (BuildContext context) =>
                                            OTP(controller.phone.text)));
                              } else {
                                // _scaffoldKey.currentState!.showSnackBar
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text(
                                            'Phone number should be 10 digit')));
                              }
                            }),
                      ),
                      SizedBox(height: 10),
                      SizedBox(height: 30),
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
