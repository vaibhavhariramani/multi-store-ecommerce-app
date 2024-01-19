import 'dart:convert';
import 'dart:js';
// import 'package:amplify_api/amplify_api.dart' as amplify;
import 'package:bot_toast/bot_toast.dart';
// import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
// import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../app/routes/app_pages.dart';
import '../models/Users.dart';
import '../widgets/authentication.dart';
import 'data_service.dart';

class UserService extends GetxService {
  static UserService get to => Get.find<UserService>();

  // static final AmplifyServices _amplifyService = Get.find<AmplifyServices>();

  final GetStorage _storage = GetStorage();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FacebookAuth _facebookAuth = FacebookAuth.instance;
  Rx<Users?> amplifyUser = Rx<Users?>(null);
  final Rx<User?> firebaseUser = Rx<User?>(null);
  // authResult
  bool get isLoggedIn {
    if (amplifyUser != null) {
      return true;
    } else {
      return false;
    }
  }

  String? get token {
    final _token = _storage.read('token');
    if (_token != null) {
      return _token;
    } else {
      return null;
    }
  }

  void removeToken() {
    _storage.remove('token');
  }

  @override
  void onInit() {
    firebaseUser.bindStream(_auth.userChanges());
    super.onInit();
  }

  String _errorText = "";

  Future<bool> globalLogin({
    required String loginby,
    Map<String, dynamic>? credential,
  }) async {
    _errorText = 'User not found'.tr;
    return await getUserCredentials(
      loginby,
      credential,
    ).then(
      (_userCreds) async {
        print(_userCreds.toString());
        Get.log(_userCreds.toString());
        if (_userCreds != null) {
          firebaseUser(_userCreds.user!);
          print("User added to User profile in app");
          return await _checkUser(
            loginProvider: loginby,
            email: firebaseUser.value?.providerData[0].email ??
                "${firebaseUser.value!.phoneNumber}@gmail.com",
          ).then((userExists) async {
            if (userExists) {
              BotToast.showText(
                text: 'Login Success'.tr,
                duration: 2.seconds,
              );
              refreshUserDetails(user: firebaseUser.value);
              return userExists;
            } else {
              return await createUserInDatabase(
                loginProvider: loginby,
                credentials: credential,
              );
            }
          });
        } else {
          BotToast.showText(
            text: _errorText,
            duration: 2.seconds,
          );
          return false;
        }
      },
    );
  }

  Future<UserCredential?> getUserCredentials(
      String loginby, Map<String, dynamic>? credential) async {
    // FirebaseAuth auth = FirebaseAuth.instance;
    UserCredential? userCredential;
    User? user;
    try {
      if (loginby == "login") {
        print("loginging user credentials");
        print("---> User email Id: ${credential!['email']} <----");
        print("---> Password : ${credential!['password']} <----");
        try {
          userCredential = await _auth.signInWithEmailAndPassword(
              email: credential['email'], password: credential["password"]!);
        } on FirebaseAuthException catch (e) {
          print(e);
          if (e.code == 'account-exists-with-different-credential') {
            ScaffoldMessenger.of(context as BuildContext).showSnackBar(
              Authentication.customSnackBar(
                content:
                    'The account already exists with a different credential',
              ),
            );
          } else if (e.code == 'invalid-credential') {
            ScaffoldMessenger.of(context as BuildContext).showSnackBar(
              Authentication.customSnackBar(
                content:
                    'Error occurred while accessing credentials. Try again.',
              ),
            );
          }
        } catch (e) {
          ScaffoldMessenger.of(context as BuildContext).showSnackBar(
            Authentication.customSnackBar(
              content: 'Error occurred using Google Sign In. Try again.',
            ),
          );
        }
        return userCredential;
      }

      if (loginby == "register") {
        return await _auth.createUserWithEmailAndPassword(
            email: credential!['email'], password: credential["password"]);
      }

      if (loginby == "google") {
        // final GoogleSignInAccount? googleSignInAccount =
        //     await _googleSignIn.signIn();
        // if (googleSignInAccount != null) {
        //   final GoogleSignInAuthentication googleSignInAuthentication =
        //       await googleSignInAccount.authentication;
        //   final firebase_auth.AuthCredential googleAuthCredential =
        //       firebase_auth.GoogleAuthProvider.credential(
        //     idToken: googleSignInAuthentication.idToken,
        //     accessToken: googleSignInAuthentication.accessToken,
        //   );
        //   return await firebase_auth.FirebaseAuth.instance
        //       .signInWithCredential(googleAuthCredential);
        // }
        if (kIsWeb) {
          GoogleAuthProvider authProvider = GoogleAuthProvider();

          try {
            userCredential = await _auth.signInWithPopup(authProvider);

            user = userCredential.user;
          } catch (e) {
            print(e);
          }
        } else {
          final GoogleSignIn googleSignIn = GoogleSignIn();

          final GoogleSignInAccount? googleSignInAccount =
              await googleSignIn.signIn();

          if (googleSignInAccount != null) {
            final GoogleSignInAuthentication googleSignInAuthentication =
                await googleSignInAccount.authentication;

            final AuthCredential credential = GoogleAuthProvider.credential(
              accessToken: googleSignInAuthentication.accessToken,
              idToken: googleSignInAuthentication.idToken,
            );

            try {
              userCredential = await _auth.signInWithCredential(credential);

              user = userCredential.user;
            } on FirebaseAuthException catch (e) {
              if (e.code == 'account-exists-with-different-credential') {
                ScaffoldMessenger.of(context as BuildContext).showSnackBar(
                  Authentication.customSnackBar(
                    content:
                        'The account already exists with a different credential',
                  ),
                );
              } else if (e.code == 'invalid-credential') {
                ScaffoldMessenger.of(context as BuildContext).showSnackBar(
                  Authentication.customSnackBar(
                    content:
                        'Error occurred while accessing credentials. Try again.',
                  ),
                );
              }
            } catch (e) {
              ScaffoldMessenger.of(context as BuildContext).showSnackBar(
                Authentication.customSnackBar(
                  content: 'Error occurred using Google Sign In. Try again.',
                ),
              );
            }
          }
        }

        // return user;
        return userCredential;
      }

      if (loginby == "facebook") {
        final LoginResult loginResult =
            await _facebookAuth.login(loginBehavior: LoginBehavior.webOnly);
        if (loginResult.accessToken != null) {
          Get.log(loginResult.accessToken.toString());
          final OAuthCredential facebookAuthCredential =
              FacebookAuthProvider.credential(loginResult.accessToken!.token);
          return await FirebaseAuth.instance
              .signInWithCredential(facebookAuthCredential);
        }
      }
    } on FirebaseAuthException catch (e) {
      _errorText = e.message ?? '';
      print(_errorText);
    } catch (e) {
      _errorText = e.toString();
      print(_errorText);
    }
  }

  Future<bool> createUserInDatabase({
    required String loginProvider,
    Map<String, dynamic>? credentials,
  }) async {
    late String _mutationDoc;

    switch (loginProvider) {
      case "register":
        print("creating account with: ${loginProvider}");
        print("with credentials : ${credentials}");
        // _mutationDoc = CustomMutations.createAndUpdateUserByEmail;
        break;
      case "google":
        // _mutationDoc = CustomMutations.createAndUpdateUserByGmailId;
        break;
      case "facebook":
        // _mutationDoc = CustomMutations.createAndUpdateuserByFacebookId;
        break;
      case "apple":
        // _mutationDoc = CustomMutations.createAndUpdateUserByAppleId;
        break;
    }
    Get.log("saving user");
    return await _saveUser(
      payload: Users(
        fullname: credentials?["name"] ??
            firebaseUser.value?.providerData[0].displayName,
        email: firebaseUser.value?.providerData[0].email,
        phn_number: credentials?['phone'] ??
            firebaseUser.value?.providerData[0].phoneNumber,
      ),
      // mutationDocument: _mutationDoc,
    );
  }

  Future<Users?> getLogedInUserDetails() async {
    if (
        // amplifyService.isAmlifyConfigured.value &&
        token != null && amplifyUser.value == null) {
      try {
        // final amplify.GraphQLOperation _operation = _amplifyService.api.query(
        //   request: amplify.GraphQLRequest(
        //     document: CustomQueries.getUserbyID,
        //     variables: {
        //       'id': token,
        //     },
        //   ),
        // );
        // return await _operation.response.then(
        //   (_response) {
        //     final _responseData = jsonDecode(_response.data);
        //     final Users _userData = Users.fromJson(_responseData['getUsers']);
        //     amplifyUser(_userData);
        //     Get.log(_userData.img_token.toString());
        //     return amplifyUser.value;
        //   },
        // );
        // } on amplify.ApiException catch (e) {
        // print('Query failed: $e');
      } catch (e) {
        print(e);
      }
      return null;
    }
    return null;
  }

  Future<Users?> refreshUserDetails({required User? user}) async {
    if (
        // _amplifyService.isAmlifyConfigured.value &&
        token != null) {
      try {
        // final amplify.GraphQLOperation _operation = _amplifyService.api.query(
        //   request: amplify.GraphQLRequest(
        //     document: CustomQueries.getUserbyID,
        //     variables: {
        //       'id': token,
        //     },
        //   ),
        // );
        // return await _operation.response.then(
        //   (_response) {
        //     final _responseData = jsonDecode(_response.data);
        //     final Users _userData = Users.fromJson(_responseData['getUsers']);
        amplifyUser = Users(fullname: user?.displayName).obs;
        //     print(_userData);
        //     return amplifyUser.value;
        //   },
        // );

        // } on amplify.ApiException catch (e) {
        //   print('Query failed: $e');
      } catch (e) {
        print(e);
      }
      return amplifyUser.value;
    }
    return amplifyUser.value;
  }

  Future<bool> _checkUser({
    required String loginProvider,
    required String email,
  }) async {
    // final amplify.GraphQLOperation _operation = _amplifyService.api.query(
    //   request: amplify.GraphQLRequest(
    //     document: CustomQueries.getUserbyEmail,
    //     variables: {'email': email},
    //   ),
    // );
    // return await _operation.response.then(
    //   (_response) async {
    //     var _responseData = jsonDecode(_response.data);
    //     while (!(_responseData['listUsers']['nextToken'] == null ||
    //         _responseData['listUsers']['items'].isNotEmpty)) {
    //       Get.log(1.toString());
    //       await _amplifyService.api
    //           .query(
    //             request: amplify.GraphQLRequest(
    //               document: CustomQueries.getUserbyEmailwithToken,
    //               variables: {
    //                 'email': email,
    //                 'nextToken': _responseData['listUsers']['nextToken'],
    //               },
    //             ),
    //           )
    //           .response
    //           .then((value) => _responseData = jsonDecode(value.data));
    //     }
    //     if (_responseData['listUsers']['items'].isNotEmpty) {
    //       Users? _userData;
    //       for (var _userItem in _responseData['listUsers']['items']) {
    //         if (_userItem['_deleted'] == null) {
    //           _userData = Users.fromJson(_userItem);
    //           amplifyUser(_userData);
    //           _storage.write('token', _userData.id);
    //           print('From email chek : $_userData');
    //           return true;
    //         }
    //       }
    //       return false;
    //     } else {
    //       print('from check');
    //       return false;
    //     }
    //   },
    // );
    return true;
  }

  Future<bool> _saveUser({
    required Users payload,
    //  String mutationDocument,
  }) async {
    // if (
    //   // _amplifyService.isAmlifyConfigured.value
    //   ) {
    //   try {
    //     final amplify.GraphQLOperation _operation = _amplifyService.api.mutate(
    //       request: amplify.GraphQLRequest(
    //         document: mutationDocument,
    //         variables: payload.toJson(),
    //       ),
    //     );
    //     return await _operation.response.then(
    //       (_response) {
    //         final _responseData = jsonDecode(_response.data);
    //         final Users _userData =
    //             Users.fromJson(_responseData['createUsers']);
    //         amplifyUser(_userData);
    //         _storage.write('token', _userData.id);
    //         print(_userData);
    //         BotToast.showText(
    //           text: 'Registration Successful'.tr,
    //           duration: 2.seconds,
    //         );
    //         refreshUserDetails();
    //         return true;
    //       },
    //     );
    //   } on amplify.ApiException catch (e) {
    //     print('Query failed: $e');
    //   } catch (e) {
    //     print(e);
    //   }
    // } else {
    //   return false;
    // }
    return false;
  }

  Future<void> logout() async {
    removeToken();
    amplifyUser(null);
    await _googleSignIn.signOut();
    await _facebookAuth.logOut();
    await _auth.signOut();
    DataService.to.resetAllData();
    DataService.to.resetFavoritesData();
    Get.offAllNamed(Routes.AUTHENTICATION);
  }

  Future<bool> updateData({
    required String id,
    required String fullname,
    required String img_token,
  }) async {
    // if (_amplifyService.isAmlifyConfigured.value) {
    print(id);
    print(img_token);
    print(fullname);
    // try {
    //   var url = Uri.parse(
    //       'https://YOUR_APPSYNC_ID.appsync-api.us-east-2.amazonaws.com/graphql');
    //   String latestVersionNo =
    //       """query MyQuery {
    //     getUsers(id: "$id") {
    //       _version
    //     }
    //   }""";

    //   var versionresponse = await http.post(url,
    //       headers: {'x-api-key': 'YOUR_APPSYNC_API_KEY'},
    //       body: json.encode({'query': latestVersionNo}));
    //   print('Response status: ${versionresponse.statusCode}');
    //   print('Response body: ${versionresponse.body}');
    //   Map versionResopnseMap = jsonDecode(versionresponse.body);
    //   int versionNo = versionResopnseMap["data"]["getUsers"]["_version"];
    //   print(versionNo);
    //   String updateMutation =
    //       """mutation MyMutation {
    //     updateUsers(input: {id: "$id", fullname: "$fullname", img_token: "$img_token", _version: $versionNo}) {
    //       id
    //       fullname
    //       _version
    //       img_token
    //     }
    //   }
    //   """;

    //   var response = await http.post(url,
    //       headers: {'x-api-key': 'YOUR_APPSYNC_API_KEY'},
    //       body: json.encode({'query': updateMutation}));
    //   print('Response status: ${response.statusCode}');
    //   print('Response body: ${response.body}');
    // } on amplify.ApiException catch (e) {
    //   print('Query failed: $e');
    // } catch (e) {
    //   print(e);
    // }
    //   try {
    //     final amplify.GraphQLOperation _operation = _amplifyService.api.mutate(
    //       request: amplify.GraphQLRequest(
    //         document: CustomMutations.updateUserData,
    //         variables: {
    //           "id": id,
    //           "fullname": fullname,
    //           "img_token": img_token,
    //         },
    //       ),
    //     );
    //     return await _operation.response.then(
    //       (_response) {
    //         // final _responseData = jsonDecode(_response.data);
    //         // final Users _userData =
    //         //     Users.fromJson(_responseData['createUsers']);
    //         // amplifyUser(_userData);
    //         // _storage.write('token', _userData.id);
    //         // print(_responseData);
    //         BotToast.showText(
    //           text: 'Update Successful'.tr,
    //           duration: 2.seconds,
    //         );
    //         return true;
    //       },
    //     );
    //   } on amplify.ApiException catch (e) {
    //     print('Query failed: $e');
    //   } catch (e) {
    //     print(e);
    //   }
    // } else {
    //   return false;
    // }
    return false;
  }

  String getCurrency({required String currencytype, required double value}) {
    if (currencytype == "DKK") {
      var newvalue = value.toInt().toString().replaceAll(".", ",");
      return newvalue + " DKK";
    }
    if (currencytype == "NOK") {
      var newvalue = value.toInt().toString().replaceAll(".", ",");
      return newvalue + " NOK";
    }
    if (currencytype == "SEK") {
      var newvalue = value.toInt().toString().replaceAll(".", ",");
      return newvalue + " SEK";
    }
    if (currencytype == "AED") {
      var newvalue = value.toString();
      return newvalue + " AED";
    }
    if (currencytype == "GBP") {
      var newvalue = value.toString();
      return newvalue + " GBP";
    }
    if (currencytype == "ZAR") {
      var newvalue = value.toString();
      return newvalue + " ZAR";
    }
    if (currencytype == "KWD") {
      var newvalue = value.toString();
      return newvalue + " KWD";
    }
    if (currencytype == "EUR") {
      var newvalue = value.toString();
      return newvalue + " EUR";
    }
    if (currencytype == "ISK") {
      var newvalue = value.toString();
      return newvalue + " ISK";
    }
    if (currencytype == "SAR") {
      var newvalue = value.toString();
      return newvalue + " SAR";
    }
    if (currencytype == "QAR") {
      var newvalue = value.toString();
      return newvalue + " QAR";
    }
    if (currencytype == "CHF") {
      var newvalue = value.toString();
      return newvalue + " CHF";
    }
    // return value.toInt().toString().replaceAll(".", ",");
    return value.toString() + " USD";
  }
}
