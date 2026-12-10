<div align="center">

<img src="docs/banner.jpg" alt="Local Bazaar customer app" width="100%">

# Local Bazaar · Customer App

**Shop from the stores on your street.**<br>
Discover local shops near you, browse their storefronts, fill one cart across merchants and get it delivered. Flutter + Firebase, on Android, iOS and the web.

[![Live](https://img.shields.io/badge/live-local--bazaar--shop-0F9D6C?logo=firebase&logoColor=white)](https://local-bazaar-shop.web.app) 
[![License](https://img.shields.io/badge/license-all%20rights%20reserved-F4A261.svg)](#-licence-and-security)
<br>
[![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white)](https://flutter.dev) 
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev) 
[![Firebase](https://img.shields.io/badge/Firebase-Auth%20·%20Firestore%20·%20FCM-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com) 
[![GetX](https://img.shields.io/badge/state-GetX-8E7DBE)](https://pub.dev/packages/get) 
[![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20iOS%20%7C%20Web-264653)](#-build-for-android)

<a href="https://local-bazaar-shop.web.app"><img src="https://img.shields.io/badge/▶%20Try%20it%20in%20your%20browser-0F9D6C?style=for-the-badge" alt="Try it in your browser"></a>
<a href="https://github.com/vaibhavhariramani/local-bazaar"><img src="https://img.shields.io/badge/Local%20Bazaar%20platform-264653?style=for-the-badge&logo=github&logoColor=white" alt="Local Bazaar platform"></a>
<a href="#-run-locally"><img src="https://img.shields.io/badge/Run%20it%20locally-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Run it locally"></a>

</div>

---

The Local Bazaar customer app lets shoppers find independent shops in their neighbourhood, browse each shop's own storefront, add products from several merchants to one cart and order with cash on delivery. Orders go straight to the merchant's [admin panel](https://github.com/vaibhavhariramani/VDS-Admin-Panel-Ecommerce-App/tree/getx-architecture) and, once packed, to a nearby rider in the [delivery app](https://github.com/vaibhavhariramani/delivery-app-using-flutter).

> **Branch note.** This README describes the `getx_Architecture` branch, which is the Local Bazaar multi-store customer app. Other branches hold older single-store versions; see [Branches](#-branches).

## ✨ Features

| | Feature | What it does |
| :-: | --- | --- |
| 🔐 | **Sign in your way** | Email and password, phone number with OTP, Google or Facebook, all through Firebase Authentication. |
| 🏠 | **Home** | Banners, shop categories, deals and the shops near you. |
| 📍 | **Delivery location** | GPS plus a map-based picker (OpenStreetMap through `flutter_map`) to set where the order goes. |
| 🛍️ | **Shop storefronts** | Every merchant has their own home page, categories, product pages and custom pages, designed in the admin panel. |
| 🔎 | **Search** | Find products and shops, or browse by category. |
| 🛒 | **One cart, many shops** | Add from several merchants; a mini-cart bar stays on screen. Checkout creates one order per shop. |
| 💵 | **Cash on delivery** | Pay when the order arrives. |
| 📦 | **Order tracking** | Order history and details with live status from the merchant and the rider. |
| ❤️ | **Favourites and offers** | Save products, see discounts and read shop magazines. |
| 🔔 | **Notifications** | Push notifications through Firebase Cloud Messaging, plus an in-app list. |
| 👤 | **Profile** | Edit your details, change your password and manage saved addresses. |
| 🌗 | **Light and dark mode** | Two complete themes. |

## 📸 Screenshots

Captured from the live web build at [local-bazaar-shop.web.app](https://local-bazaar-shop.web.app) on 2026-12-10.

<div align="center">

| Home | Sign in |
| :-: | :-: |
| <img src="docs/screenshots/home-mobile.jpg" width="240" alt="Home with categories and nearby shops"> | <img src="docs/screenshots/sign-in-mobile.jpg" width="240" alt="Sign in"> |

<details>
<summary><b>🖥️ Desktop</b></summary>
<br>
<img src="docs/screenshots/sign-in-desktop.jpg" width="80%" alt="Sign in on a desktop browser">
</details>

</div>

Screens behind sign-in (storefront, cart, order tracking) are not shown yet: capturing them needs a test account with sample orders.

## 👥 Who it's for

- **Shoppers** who want to buy from local stores instead of large marketplaces.
- **Marketplace operators** who run Local Bazaar for a town or region, together with the admin and rider apps.
- **Developers** looking for a real multi-merchant shopping app in Flutter with GetX and Firestore.

## 🏗 Architecture

```mermaid
flowchart LR
    U(("Shopper")) --> App

    subgraph App["Customer app (this repo)"]
        V["GetX views<br/>dashboard, storefront,<br/>search, cart, orders"]
        Ctl["Controllers"]
        S["Services<br/>UserService, DataService,<br/>LocationService, NotificationService"]
        V --> Ctl --> S
    end

    subgraph Firebase["Shared Firebase project"]
        Auth["Authentication"]
        FS[("Cloud Firestore<br/>Shops, Products, OnlineOrders,<br/>Items, Users, Banners")]
        ST[("Cloud Storage")]
        FCM["Cloud Messaging"]
    end

    S --> Auth & FS & ST
    FCM -- order updates --> App
    S -. map tiles .-> OSM["OpenStreetMap"]

    Admin["Admin panel"] --> FS
    Rider["Rider app"] --> FS
```

```
lib/
  app/
    modules/
      authentication/   sign in, sign up, phone OTP
      dashboard/        home, favourites, discounts, notifications, profile,
                        categories, all products, product details
      storefront/       a single shop's storefront, cart and pages
      search/  cart/  orders/
      utils/            splash, location picker, web view, error page
    routes/  middlewares/  forms/
  models/  services/  themes/  widgets/  constants/
```

## 🧰 Tech stack

| Layer | Technology |
|---|---|
| App | Flutter, Dart 3, GetX, get_storage |
| Auth | Firebase Authentication, `google_sign_in`, `flutter_facebook_auth`, `sign_in_with_apple` |
| Data | Cloud Firestore, Cloud Storage, Firebase Cloud Messaging |
| Maps and location | `flutter_map`, `latlong2`, `geolocator`, `geocoding`, `location` |
| UI | `cached_network_image`, `carousel_slider`, `shimmer`, `google_fonts`, `iconly` (vendored in `third_party/`) |
| Hosting | Firebase Hosting (site `local-bazaar-shop`) |

## ✅ Prerequisites

- Flutter 3.50 (checked) or a recent 3.x release with Dart 3.
- Android Studio with an Android SDK, or Xcode for iOS.
- Node.js and the Firebase CLI (`npm install -g firebase-tools`) for deploys.
- A Firebase project. To use the real marketplace data, it must be the same project as the admin panel.

## 🎯 Flutter and Dart compatibility

| | Version |
|---|---|
| Dart SDK constraint (`pubspec.yaml`) | `>=3.0.6 <4.0.0` |
| Flutter | 3.50.2 checked (see below); release-prep work targets 3.29+ |

**Checked on 2026-12-10:**

- ✅ `flutter pub get` and `flutter build web --release` succeed with Flutter 3.50.2 (Dart 3.12).
- ✅ `flutter analyze lib` reports no errors. The unused `plugins/` folder does not compile; it is not part of the build.
- Android and iOS builds were not run for this check.

## 🔥 Firebase setup

The app uses the Firebase project that the [admin panel](https://github.com/vaibhavhariramani/VDS-Admin-Panel-Ecommerce-App/tree/getx-architecture) owns. The Firestore rules and Cloud Functions for the whole platform are deployed from that repository, not this one.

To run against your own project:

1. Create a Firebase project and enable **Authentication** (Email/Password, Phone, and Google or Facebook if you want them), **Cloud Firestore**, **Storage** and **Cloud Messaging**.
2. Deploy the rules and functions from the admin panel repository to that project.
3. Generate the Firebase config for this app:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure --project=<your-project-id> --platforms=android,ios,web
   ```
   This writes `lib/firebase_options.dart`, `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist`.
4. For Google sign-in on Android, add your debug and release SHA-1 fingerprints to the Android app in Firebase.
5. Update `.firebaserc` with your project id and Hosting site.

> Firebase client config values are public identifiers, not secrets. Data is protected by the Firestore rules. Never commit service-account JSON files.

## ⚙️ Environment configuration

This branch has no `.env` file and reads no `--dart-define` values. All configuration comes from:

| File | What it holds | Commit it? |
|---|---|---|
| `lib/firebase_options.dart` | Firebase client config (generated) | Generate your own with `flutterfire configure` |
| `android/app/google-services.json` | Firebase Android config | Same |
| `ios/Runner/GoogleService-Info.plist` | Firebase iOS config | Same |
| `.firebaserc` | Firebase project and Hosting site | Yes |

Facebook sign-in also needs a Facebook App ID and client token in the Android and iOS platform files; see the [`flutter_facebook_auth` docs](https://facebook.meedu.app/).

## 💻 Run locally

```bash
git clone https://github.com/vaibhavhariramani/Ecommerce-App-using-Flutter-and-Firebase.git
cd Ecommerce-App-using-Flutter-and-Firebase
git checkout getx_Architecture
flutter pub get
flutter run                # a connected device or emulator
flutter run -d chrome      # in the browser
```

## 🤖 Build for Android

```bash
flutter build apk --release
flutter build appbundle --release   # for Google Play
```

The Android package is currently `com.vaibhav.vdsecom.vds_ecom`. Moving to `com.vaibhav.localbazaar.shop`, with release signing from a git-ignored `key.properties`, is in an open pull request. Until that is merged, release builds use the debug key and must not be uploaded to Google Play.

## 🌐 Run on the web

```bash
flutter build web --release
firebase deploy --only hosting:client-app
```

`firebase.json` serves `build/web` with a single-page-app rewrite and sets the `Cross-Origin-Opener-Policy` header that Google sign-in pop-ups need.

## 🎨 Branding

- **Name:** `name`/`description` in `pubspec.yaml`, the `MaterialApp` title in `lib/main.dart`, `web/index.html`, `web/manifest.json`, `android/app/src/main/AndroidManifest.xml` (`android:label`) and `ios/Runner/Info.plist`.
- **Colours:** `lib/themes/light_theme.dart`, `dark_theme.dart` and `app_theme.dart`. The brand green is `#0F9D6C`.
- **App icon:** replace `assets/icons/appicon.png`, then run `dart run flutter_launcher_icons`.
- **Splash screen:** replace `assets/icons/logo.png` and change the colour under `flutter_native_splash` in `pubspec.yaml`, then run `dart run flutter_native_splash:create`.

## 🤝 Contributing

1. Fork the repo and branch from `getx_Architecture`.
2. Keep changes focused. Run `flutter analyze lib` and `flutter test`.
3. Never commit service-account files, keystores, `key.properties` or `.env` files.
4. Open a pull request that says what changed and how you tested it.

## 🗺️ Roadmap

- [x] Multi-store cart with one order per shop
- [x] Per-shop storefronts designed in the admin panel
- [ ] Online payments with Razorpay (in review)
- [ ] In-app account deletion
- [ ] Order cancellation
- [ ] Automated tests for cart, checkout and search (in review)
- [ ] Store release with the `com.vaibhav.localbazaar.shop` id (in review)

## ⚠️ Known limitations

- Cash on delivery only. Razorpay online payments are in review in a separate pull request.
- No in-app account deletion yet, which Google Play and the App Store require.
- No order cancellation flow yet.
- Only a placeholder widget test on this branch. More tests are in review in a separate pull request.
- `plugins/` holds an old, unused copy of a Google Maps place picker. It does not compile and is not part of the app.

## 🔗 Related projects

- [local-bazaar](https://github.com/vaibhavhariramani/local-bazaar): platform overview and docs.
- [VDS-Admin-Panel-Ecommerce-App](https://github.com/vaibhavhariramani/VDS-Admin-Panel-Ecommerce-App/tree/getx-architecture) (`getx-architecture`): merchant admin panel and the shared backend.
- [delivery-app-using-flutter](https://github.com/vaibhavhariramani/delivery-app-using-flutter): rider app.

## 🌿 Branches

| Branch | What it is |
|---|---|
| `getx_Architecture` | Local Bazaar multi-store customer app (this README). |
| `location_picker` | Most complete single-store version (the partner store). |
| `new_changes`, `old_changes` | Earlier single-store snapshots. |
| `main` | The original 2021 app. Kept for history. |

## 📄 Licence and security

- **Licence:** this repository has no licence file yet, so all rights are reserved by the author.
- **Security:** please do not open public issues for vulnerabilities. Contact the maintainer privately through [LinkedIn](https://www.linkedin.com/in/vaibhav-hariramani/).

---

<div align="center">
  Made with ❤️ in 🇮🇳 by <a href="https://github.com/vaibhavhariramani">Vaibhav Hariramani</a>
</div>
