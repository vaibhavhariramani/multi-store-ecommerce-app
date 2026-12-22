import 'dart:convert';
import 'dart:math';

import 'package:bot_toast/bot_toast.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../app/routes/app_pages.dart';
import '../models/Users.dart';
import 'account_deletion.dart';
import 'data_service.dart';

class UserService extends GetxService {
  static UserService get to => Get.find<UserService>();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  bool _googleSignInInitialized = false;

  Rx<Users?> amplifyUser = Rx<Users?>(null);
  final Rx<User?> firebaseUser = Rx<User?>(null);

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('Users');

  /// Firebase Auth is the single source of truth for session state - a user
  /// is logged in the moment Firebase says so, independent of whether their
  /// Firestore profile (`amplifyUser`) has finished loading yet.
  ///
  /// Reads the reactive `firebaseUser` (kept in sync via `userChanges()`)
  /// rather than `_auth.currentUser` directly - the latter is a plain field
  /// read, so an `Obx` checking `isLoggedIn` would never re-run when auth
  /// state changed elsewhere (e.g. logging in from a different tab), and a
  /// screen already mounted before login stayed stuck on its signed-out
  /// state until the whole page was rebuilt from scratch.
  bool get isLoggedIn => firebaseUser.value != null;

  String _errorText = "";

  @override
  void onInit() {
    firebaseUser.bindStream(_auth.userChanges());
    super.onInit();
  }

  /// Resolves once Firebase Auth has restored (or confirmed there is no)
  /// existing session - more reliable than `_auth.currentUser` right at
  /// startup, especially on web where restoration is asynchronous. Public so
  /// the splash screen can gate navigation on just the (fast, local) auth
  /// state without waiting on a Firestore round trip for the profile too.
  Future<User?> resolveCurrentUser() => _auth.authStateChanges().first;

  /// Firebase Auth's synchronously-cached user, already restored from disk
  /// by the time Flutter's first frame renders. Used as a fallback when
  /// [resolveCurrentUser] takes too long to resolve via its stream.
  User? get currentUser => _auth.currentUser;

  Future<bool> globalLogin({
    required String loginby,
    Map<String, dynamic>? credential,
  }) async {
    _errorText = 'User not found'.tr;
    final UserCredential? userCreds =
        await getUserCredentials(loginby, credential);
    final User? user = userCreds?.user;

    if (user == null) {
      BotToast.showText(text: _errorText, duration: 2.seconds);
      return false;
    }

    firebaseUser(user);
    final bool userExists = await _checkUser(uid: user.uid);
    if (userExists) {
      await refreshUserDetails(user: user);
      BotToast.showText(text: 'Login Success'.tr, duration: 2.seconds);
      return true;
    }
    return createUserInDatabase(loginProvider: loginby, credentials: credential);
  }

  Future<void> _ensureGoogleSignInInitialized() async {
    if (_googleSignInInitialized || kIsWeb) return;
    // GoogleService-Info.plist isn't bundled as an Xcode resource in this
    // project, so the native SDK can't auto-discover GIDClientID from it -
    // it must come from Dart. Pulling it from the already-initialized
    // Firebase app (rather than hardcoding it) guarantees it matches
    // whichever Firebase project firebase_options.dart actually points at.
    await _googleSignIn.initialize(
      clientId: Firebase.app().options.iosClientId,
    );
    _googleSignInInitialized = true;
  }

  Future<UserCredential?> getUserCredentials(
      String loginby, Map<String, dynamic>? credential) async {
    UserCredential? userCredential;
    try {
      if (loginby == "login") {
        try {
          userCredential = await _auth.signInWithEmailAndPassword(
            email: credential!['email'],
            password: credential["password"]!,
          );
        } on FirebaseAuthException catch (e) {
          _errorText = _messageForAuthError(e);
        }
        return userCredential;
      }

      if (loginby == "phone") {
        final AuthCredential phoneCredential = PhoneAuthProvider.credential(
          verificationId: credential!['verificationId'],
          smsCode: credential['smsCode'],
        );
        return await _auth.signInWithCredential(phoneCredential);
      }

      if (loginby == "register") {
        try {
          return await _auth.createUserWithEmailAndPassword(
            email: credential!['email'],
            password: credential["password"],
          );
        } on FirebaseAuthException catch (e) {
          _errorText = _messageForAuthError(e);
        }
        return null;
      }

      if (loginby == "google") {
        if (kIsWeb) {
          final GoogleAuthProvider authProvider = GoogleAuthProvider();
          try {
            userCredential = await _auth.signInWithPopup(authProvider);
          } on FirebaseAuthException catch (e) {
            _errorText = _messageForAuthError(e);
          }
          return userCredential;
        }

        try {
          await _ensureGoogleSignInInitialized();
        } catch (e) {
          debugPrint('[GOOGLE_SIGNIN_DEBUG] initialize() failed: $e');
          rethrow;
        }
        GoogleSignInAccount? googleSignInAccount;
        try {
          googleSignInAccount = await _googleSignIn.authenticate();
        } on GoogleSignInException catch (e) {
          debugPrint('[GOOGLE_SIGNIN_DEBUG] GoogleSignInException code=${e.code} description=${e.description} details=${e.details}');
          if (e.code != GoogleSignInExceptionCode.canceled) {
            _errorText = e.description ?? 'Google sign-in failed.'.tr;
          }
          return null;
        }

        final AuthCredential authCredential = GoogleAuthProvider.credential(
          idToken: googleSignInAccount.authentication.idToken,
        );

        try {
          userCredential = await _auth.signInWithCredential(authCredential);
        } on FirebaseAuthException catch (e) {
          _errorText = _messageForAuthError(e);
        }
        return userCredential;
      }

      if (loginby == "apple") {
        // Required by Apple/Firebase: the nonce Apple signs into the
        // identity token must match one we generate and hash here, or
        // Firebase rejects the credential as a replay-attack precaution.
        final String rawNonce = _generateNonce();
        final String hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();

        AuthorizationCredentialAppleID appleCredential;
        try {
          appleCredential = await SignInWithApple.getAppleIDCredential(
            scopes: [
              AppleIDAuthorizationScopes.email,
              AppleIDAuthorizationScopes.fullName,
            ],
            nonce: hashedNonce,
          );
        } on SignInWithAppleAuthorizationException catch (e) {
          if (e.code != AuthorizationErrorCode.canceled) {
            _errorText = 'Apple sign-in failed.'.tr;
          }
          return null;
        }

        final OAuthCredential oauthCredential = OAuthProvider('apple.com').credential(
          idToken: appleCredential.identityToken,
          rawNonce: rawNonce,
        );

        try {
          userCredential = await _auth.signInWithCredential(oauthCredential);
        } on FirebaseAuthException catch (e) {
          _errorText = _messageForAuthError(e);
          return null;
        }

        // Apple only ever includes the name on the very first authorization
        // - Firebase's own displayName isn't populated from the identity
        // token at all, so without this, createUserInDatabase's fallback to
        // fbUser.displayName would leave a first-time Apple sign-up with no
        // name on file.
        final String? givenName = appleCredential.givenName;
        final String? familyName = appleCredential.familyName;
        if (givenName != null || familyName != null) {
          final String fullName = [givenName, familyName].whereType<String>().join(' ').trim();
          if (fullName.isNotEmpty) {
            await userCredential.user?.updateDisplayName(fullName);
          }
        }
        return userCredential;
      }

      if (loginby == "facebook") {
        // Firebase runs the Facebook sign-in itself (browser flow), so the
        // app ships no Facebook SDK. Needs the Facebook provider enabled in
        // the Firebase console.
        final FacebookAuthProvider provider = FacebookAuthProvider();
        return kIsWeb
            ? await _auth.signInWithPopup(provider)
            : await _auth.signInWithProvider(provider);
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('[GOOGLE_SIGNIN_DEBUG] FirebaseAuthException code=${e.code} message=${e.message}');
      _errorText = _messageForAuthError(e);
    } catch (e) {
      debugPrint('[GOOGLE_SIGNIN_DEBUG] uncaught: $e');
      _errorText = e.toString();
    }
    return null;
  }

  /// Cryptographically random string used as Sign in with Apple's replay
  /// protection nonce - Apple signs its SHA-256 hash into the identity
  /// token, and Firebase checks it against the raw value we send alongside.
  String _generateNonce([int length = 32]) {
    const String charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final Random random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)]).join();
  }

  String _messageForAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'account-exists-with-different-credential':
        return 'An account already exists with a different sign-in method.'.tr;
      case 'invalid-credential':
      case 'wrong-password':
        return 'Incorrect email or password.'.tr;
      case 'user-not-found':
        return 'No account found for that email.'.tr;
      case 'email-already-in-use':
        return 'An account already exists for that email.'.tr;
      case 'weak-password':
        return 'That password is too weak.'.tr;
      default:
        return e.message ?? 'Something went wrong. Please try again.'.tr;
    }
  }

  Future<bool> _checkUser({required String uid}) async {
    final doc = await _usersCollection.doc(uid).get();
    return doc.exists;
  }

  Future<bool> createUserInDatabase({
    required String loginProvider,
    Map<String, dynamic>? credentials,
  }) async {
    final User? fbUser = firebaseUser.value ?? _auth.currentUser;
    if (fbUser == null) return false;

    final Users newUser = Users(
      id: fbUser.uid,
      fullName: (credentials?['name'] as String?) ?? fbUser.displayName,
      email: (credentials?['email'] as String?) ?? fbUser.email,
      phone: (credentials?['phone'] as String?) ?? fbUser.phoneNumber,
      photoUrl: fbUser.photoURL,
      provider: loginProvider,
      createdAt: DateTime.now(),
    );

    try {
      await _usersCollection.doc(newUser.id).set(newUser.toJson());
      amplifyUser(newUser);
      BotToast.showText(text: 'Registration Successful'.tr, duration: 2.seconds);
      return true;
    } catch (e) {
      Get.log('createUserInDatabase error: $e');
      BotToast.showText(
        text: 'Could not save your profile. Please try again.'.tr,
        duration: 2.seconds,
      );
      return false;
    }
  }

  /// Restores the signed-in session on app start: waits for Firebase Auth to
  /// resolve, then loads the matching Firestore profile.
  Future<Users?> getLogedInUserDetails() async {
    final User? user = await resolveCurrentUser();
    if (user == null) return null;
    return refreshUserDetails(user: user);
  }

  Future<Users?> refreshUserDetails({required User? user}) async {
    if (user == null) return null;
    try {
      final doc = await _usersCollection.doc(user.uid).get();
      if (doc.exists) {
        amplifyUser(Users.fromJson(doc.data()!, id: user.uid));
      }
    } catch (e) {
      Get.log('refreshUserDetails error: $e');
    }
    return amplifyUser.value;
  }

  Future<bool> sendPasswordResetEmail({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      BotToast.showText(
        text: 'Password reset email sent. Check your inbox.'.tr,
        duration: 3.seconds,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      BotToast.showText(text: _messageForAuthError(e), duration: 3.seconds);
      return false;
    }
  }

  /// Deletes the signed-in customer's account: their profile, saved
  /// addresses and favourites, then the sign-in itself.
  ///
  /// Returns false, without deleting anything, when the last sign-in is too
  /// old for Firebase to allow it. The caller then asks the customer to sign
  /// in again and retry.
  Future<bool> deleteAccount() async {
    final User? user = _auth.currentUser;
    if (user == null) return false;
    if (!AccountDeletion.signedInRecently(user.metadata.lastSignInTime)) {
      return false;
    }
    await AccountDeletion(_firestore).deleteUserData(user.uid);
    try {
      await user.delete();
    } on FirebaseAuthException catch (e) {
      // The data is already gone; signing out below still leaves the
      // customer with nothing stored. Log it so a failure is visible.
      Get.log('Auth user delete failed: ${e.code}');
    }
    await logout(redirectTo: Routes.AUTHENTICATION);
    return true;
  }

  Future<void> logout({String? redirectTo}) async {
    amplifyUser(null);
    try {
      if (!kIsWeb) {
        await _googleSignIn.signOut();
      }
    } catch (_) {}
    await _auth.signOut();
    DataService.to.resetAllData();
    DataService.to.resetFavoritesData();
    Get.offAllNamed(redirectTo ?? Routes.AUTHENTICATION);
  }

  Future<bool> updateData({
    required String id,
    required String fullName,
    String? photoUrl,
    String? phone,
    String? address,
  }) async {
    try {
      await _usersCollection.doc(id).update({
        'fullName': fullName,
        if (photoUrl != null) 'photoUrl': photoUrl,
        if (phone != null) 'phone': phone,
        if (address != null) 'address': address,
      });
      amplifyUser(
        amplifyUser.value?.copyWith(
          fullName: fullName,
          photoUrl: photoUrl,
          phone: phone,
          address: address,
        ),
      );
      BotToast.showText(text: 'Update Successful'.tr, duration: 2.seconds);
      return true;
    } catch (e) {
      Get.log('updateData error: $e');
      BotToast.showText(text: 'Update failed. Please try again.'.tr, duration: 2.seconds);
      return false;
    }
  }

  String getCurrency({required String currencytype, required double value}) {
    switch (currencytype) {
      case "DKK":
        return "${value.toInt().toString().replaceAll(".", ",")} DKK";
      case "NOK":
        return "${value.toInt().toString().replaceAll(".", ",")} NOK";
      case "SEK":
        return "${value.toInt().toString().replaceAll(".", ",")} SEK";
      case "AED":
        return "$value AED";
      case "GBP":
        return "$value GBP";
      case "ZAR":
        return "$value ZAR";
      case "KWD":
        return "$value KWD";
      case "EUR":
        return "$value EUR";
      case "ISK":
        return "$value ISK";
      case "SAR":
        return "$value SAR";
      case "QAR":
        return "$value QAR";
      case "CHF":
        return "$value CHF";
      default:
        return "$value ₹";
    }
  }
}
