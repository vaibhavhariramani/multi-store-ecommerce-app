# Releasing the Local Bazaar customer app

Store ID (Android `applicationId` and iOS bundle id): **`com.vaibhav.localbazaar.shop`**.
It is permanent once the first build is uploaded to Play or App Store Connect.

## 1. One-time: register the ID with Firebase

The Firebase config files in this repo still belong to the app's old ID, so
Firebase calls (and, on Android, Google sign-in) fail until this is done.

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=vaibhav-s-ecommerce-app \
  --android-package-name=com.vaibhav.localbazaar.shop --ios-bundle-id=com.vaibhav.localbazaar.shop
```

This registers the new Android and iOS apps in Firebase and rewrites
`lib/firebase_options.dart`, `android/app/google-services.json` and
`ios/Runner/GoogleService-Info.plist`.
   Then copy the new `REVERSED_CLIENT_ID` from `ios/Runner/GoogleService-Info.plist` into `CFBundleURLSchemes` in `ios/Runner/Info.plist` (it still holds the old one), or Google sign-in on iOS breaks.

After the upload key exists (step 2), add its SHA-1 and SHA-256 to the
Android app in Firebase console > Project settings, and later the Play App
Signing key's fingerprints too (Play Console > Setup > App signing).

## 2. One-time: Android upload key

No release keystore exists yet. Create one and keep it **out of git**
(`*.jks` and `key.properties` are already ignored):

```bash
keytool -genkey -v -keystore ~/keys/com.vaibhav.localbazaar.shop-upload.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Then create `android/key.properties`:

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=C:/Users/<you>/keys/com.vaibhav.localbazaar.shop-upload.jks
```

Without this file, release builds are signed with the debug key and Play
will reject them. Back the keystore and passwords up somewhere safe: losing
them means asking Google for an upload-key reset.

## 3. Every release

1. Bump `version:` in `pubspec.yaml`. The part after `+` is the build
   number (Android `versionCode`, iOS build) and must go up on every upload,
   e.g. `1.0.0+1` -> `1.0.1+2`.
2. `flutter test`
3. Android (Flutter 3.50, Gradle 9.5, AGP 9.3): `flutter build appbundle --release`, upload
   `build/app/outputs/bundle/release/app-release.aab` to Play Console.
4. iOS (on a Mac): `flutter build ipa --release`, upload with Xcode or
   Transporter. Signing team is set in Xcode.

## Store listing checklist

- Privacy policy URL: https://vaibhavhariramani.github.io/local-bazaar/privacy/
- Account deletion: in the app under Profile > Delete Account; web page for
  Play's "delete account URL": https://vaibhavhariramani.github.io/local-bazaar/delete-account/
- Play Data safety form and App Store privacy labels
- Screenshots, short and full description, app icon 512x512, feature graphic
