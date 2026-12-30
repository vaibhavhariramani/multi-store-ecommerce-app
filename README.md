<div align="center">

<img src="docs/banner.jpg" alt="Local Bazaar Shop: shop from the stores on your street" width="100%">

<h3>The open-source shopping app for neighbourhood marketplaces.<br>Find the shops on your street, fill one cart across all of them and pay on delivery.</h3>

[![CI](https://img.shields.io/github/actions/workflow/status/vaibhavhariramani/multi-store-ecommerce-app/ci.yml?branch=main&label=CI&logo=githubactions&logoColor=white&color=0F9D6C)](https://github.com/vaibhavhariramani/multi-store-ecommerce-app/actions/workflows/ci.yml)
[![Latest release](https://img.shields.io/github/v/release/vaibhavhariramani/multi-store-ecommerce-app?color=0F9D6C&logo=github)](https://github.com/vaibhavhariramani/multi-store-ecommerce-app/releases)
[![Downloads](https://img.shields.io/github/downloads/vaibhavhariramani/multi-store-ecommerce-app/total?color=0F9D6C&logo=android&logoColor=white)](https://github.com/vaibhavhariramani/multi-store-ecommerce-app/releases)
[![License: MIT](https://img.shields.io/badge/license-MIT-064E3B)](LICENSE)
<br>
[![Flutter 3.50](https://img.shields.io/badge/Flutter-3.50-064E3B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Platforms](https://img.shields.io/badge/platforms-Android%20%C2%B7%20iOS%20%C2%B7%20Web-064E3B)](#-get-the-app)
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-34D399)](CONTRIBUTING.md)
[![Stars](https://img.shields.io/github/stars/vaibhavhariramani/multi-store-ecommerce-app?style=flat&color=34D399&logo=github)](https://github.com/vaibhavhariramani/multi-store-ecommerce-app/stargazers)

<a href="https://local-bazaar-shop.web.app"><img src="https://img.shields.io/badge/Try%20the%20web%20demo-0F9D6C?style=for-the-badge&logo=googlechrome&logoColor=white" alt="Try the web demo"></a>
<a href="https://github.com/vaibhavhariramani/multi-store-ecommerce-app/releases/latest"><img src="https://img.shields.io/badge/Download%20APK-064E3B?style=for-the-badge&logo=android&logoColor=white" alt="Download APK"></a>
<a href="#-docker"><img src="https://img.shields.io/badge/Run%20with%20Docker-34D399?style=for-the-badge&logo=docker&logoColor=white" alt="Run with Docker"></a>

</div>

---

**Local Bazaar Shop** is the customer side of [Local Bazaar](https://github.com/vaibhavhariramani/local-bazaar), a multi-store marketplace for independent shops. Shoppers discover the stores near them, browse each store's own storefront, add products from several shops to one cart and order with cash on delivery. Each order lands in the shop's [admin panel](https://github.com/vaibhavhariramani/multi-store-ecommerce-admin) and, once packed, goes to a nearby rider in the [delivery app](https://github.com/vaibhavhariramani/delivery-app-using-flutter). Built with Flutter, GetX and Firebase, it runs on Android, iOS and the web from one codebase.

## ✨ Features

| | Feature | Why it matters |
| :-: | --- | --- |
| 🔐 | **Sign in your way** | Email and password, phone OTP, Google or Apple, all through Firebase Authentication. |
| 📍 | **Shops near you** | GPS plus a map picker (OpenStreetMap) sets your delivery address; only shops inside the 50 km delivery radius show up. |
| 🏠 | **A home that sells** | Promo banners, shop categories and nearby shops on one screen. |
| 🛍️ | **Real storefronts** | Every merchant gets its own home page, categories and best sellers, designed in the admin panel. |
| 🏷️ | **Clear prices** | Offer price, MRP and the percentage saved on every product card. |
| 🛒 | **One cart, many shops** | Add from several merchants; checkout creates one order per shop and the mini-cart bar stays on screen. |
| 💵 | **Cash on delivery** | No card needed: pay when the order arrives. |
| 📦 | **Live order status** | Placed → preparing → rider assigned → out for delivery → delivered, updated by the shop and the rider in real time. |
| ❤️ | **Favourites** | Save the shops and products you buy again. |
| 🔔 | **Push notifications** | Firebase Cloud Messaging for order updates, plus an in-app list. |
| 🌗 | **Light and dark themes** | Two complete themes, switchable from the profile. |
| 🧪 | **Offline demo** | Runs fully against the Firebase emulators with seeded sample shops and orders, no cloud project needed. |

## 📸 Screenshots

Taken with Playwright at 2x from the web build running against the seeded Firebase emulators ([`tool/screenshots`](tool/screenshots/capture.mjs)). The data is the demo seed: a shopper in Jaipur, four local shops, 32 products and a few past orders.

<div align="center">

| Sign in | Home | Storefront | Product |
| :-: | :-: | :-: | :-: |
| <img src="docs/screenshots/sign-in.jpg" width="190" alt="Sign in"> | <img src="docs/screenshots/home.jpg" width="190" alt="Home with banners, categories and nearby shops"> | <img src="docs/screenshots/store.jpg" width="190" alt="A shop's storefront"> | <img src="docs/screenshots/product.jpg" width="190" alt="Product details"> |
| **Cart** | **Profile** | **My orders** | |
| <img src="docs/screenshots/cart.jpg" width="190" alt="Cart with cash on delivery"> | <img src="docs/screenshots/profile.jpg" width="190" alt="Profile"> | <img src="docs/screenshots/orders.jpg" width="190" alt="Order history with live status"> | |

</div>

<details>
<summary><b>🌙 Dark mode</b></summary>
<br>
<div align="center">

| Home | Storefront | Product | Cart |
| :-: | :-: | :-: | :-: |
| <img src="docs/screenshots/home-dark.jpg" width="190" alt="Home, dark"> | <img src="docs/screenshots/store-dark.jpg" width="190" alt="Storefront, dark"> | <img src="docs/screenshots/product-dark.jpg" width="190" alt="Product, dark"> | <img src="docs/screenshots/cart-dark.jpg" width="190" alt="Cart, dark"> |

</div>
</details>

<details>
<summary><b>🖥️ Desktop</b></summary>
<br>
<div align="center">

<img src="docs/screenshots/desktop-home.jpg" width="720" alt="Home on desktop"><br><br>
<img src="docs/screenshots/desktop-store.jpg" width="720" alt="Storefront on desktop">

</div>
</details>

## 📲 Get the app

| Platform | How | Status |
| --- | --- | --- |
| 🌐 **Web** | [local-bazaar-shop.web.app](https://local-bazaar-shop.web.app) | Live, connected to the Local Bazaar Firebase project |
| 🤖 **Android** | APK from [Releases](https://github.com/vaibhavhariramani/multi-store-ecommerce-app/releases) | Built by the release workflow on every `v*` tag; no release published yet |
| 🍎 **iOS** | [Build from source](#%EF%B8%8F-build-from-source) | Not on the App Store |
| 🐳 **Docker** | [`ghcr.io/vaibhavhariramani/multi-store-ecommerce-app`](#-docker) | Self-contained demo; published from `main` once this setup is merged |

## 🐳 Docker

Web app plus a seeded Firebase emulator backend in one container:

```bash
docker run --rm -p 8601:8601 -p 9099:9099 -p 8080:8080 -p 4000:4000 ghcr.io/vaibhavhariramani/multi-store-ecommerce-app
```

Open <http://localhost:8601> and sign in as `customer@example.com` / `demo1234`. The Emulator UI at <http://localhost:4000> shows the data live. Nothing leaves your machine.

To build the image yourself: `docker build -t local-bazaar-shop .`

## 🛠️ Build from source

You need **Flutter 3.50** (Dart 3), plus Android Studio or Xcode for mobile.

**Try it locally with demo data (no Firebase project needed).** Needs Node.js 20+ and Java 21 for the emulators.

```bash
git clone https://github.com/vaibhavhariramani/multi-store-ecommerce-app.git
cd multi-store-ecommerce-app
cp tool/ci/firebase_options_stub.dart lib/firebase_options.dart   # placeholder config
flutter pub get

# terminal 1: start the emulators
npx firebase-tools emulators:start --only auth,firestore --project demo-local-bazaar

# terminal 2: seed demo data, then run the app against the emulators
(cd tool/seed && npm install && npm run seed)
flutter run -d chrome --dart-define=USE_FIREBASE_EMULATOR=true
```

Sign in as `customer@example.com` / `demo1234`. On an Android emulator add `--dart-define=FIREBASE_EMULATOR_HOST=10.0.2.2`. The seed points product pictures at `tool/seed/images` on GitHub; set `SEED_IMAGE_BASE` to serve your own copy.

**Connect to your own Firebase project.** Enable Authentication (Email/Password, Phone, Google), Firestore, Storage and Cloud Messaging, deploy the rules from the [admin panel repository](https://github.com/vaibhavhariramani/multi-store-ecommerce-admin), then:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=<your-project-id> --platforms=android,ios,web
flutter run
```

That writes `lib/firebase_options.dart`, `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist`. They are git-ignored: never commit them. For Google sign-in on Android, add your SHA-1 fingerprints in Firebase; Facebook sign-in also needs a Facebook App ID in the platform files.

**Release builds.**

```bash
flutter build apk --release        # Android APK
flutter build appbundle --release  # Play Store bundle
flutter build web --release        # static site in build/web
firebase deploy --only hosting:client-app
```

The app id is `com.vaibhav.localbazaar.shop`. Release builds currently use the debug signing key; release signing is in [an open pull request](https://github.com/vaibhavhariramani/multi-store-ecommerce-app/pull/2).

**Checks.** On Flutter 3.50.2, `flutter test` passes (4 tests), `flutter analyze` reports no errors (24 warnings, mostly unused fields and imports, still to clean up) and `flutter build web --release` succeeds. Android and iOS builds were not run for this README.

<details>
<summary><b>Configuration reference</b></summary>

| Setting | Where | Default |
| --- | --- | --- |
| `USE_FIREBASE_EMULATOR` | `--dart-define` | `false` |
| `FIREBASE_EMULATOR_HOST` | `--dart-define` | `localhost` |
| `ENABLE_ONLINE_PAYMENTS` | `--dart-define` | `false` (cash on delivery only) |
| Firebase client config | `lib/firebase_options.dart` (generated) | none |
| Firebase project and Hosting site | `.firebaserc` | `local-bazaar-shop` |
| Brand colour | `lib/themes/` | `#0F9D6C` |
| App icon and splash | `assets/icons/appicon.png`, `logo.png`, then `dart run flutter_launcher_icons` | |

</details>

## 🧭 How it works

```mermaid
flowchart LR
    U(("Shopper")) --> App

    subgraph App["Customer app (this repo)"]
        V["GetX views<br/>home, storefront,<br/>search, cart, orders"]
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
├── main.dart              entry point, emulator switch
├── app/
│   ├── modules/           authentication, dashboard (home, favourites,
│   │                      notifications, profile), storefront, search,
│   │                      cart, orders, utils (splash, location picker)
│   ├── routes/  middlewares/  forms/
├── models/                Shop, Product, CartItem, Users, Address …
├── services/              user, data, location, address, notifications
├── themes/  widgets/  constants/
third_party/iconly/        vendored icon package
tool/
├── seed/                  seeds the Firebase emulators with demo data
├── screenshots/           Playwright capture for this README
└── ci/                    placeholder Firebase options for CI and Docker
```

**The clever part:** the cart is a local, JSON-serialised snapshot (`CartItem`) rather than live product documents, so it survives restarts and works offline, yet it can hold items from any number of shops. At checkout the cart is split by `shopId` and written as one `OnlineOrders` document per shop, with its lines in `Items` linked by order id. That single step is what lets each merchant, and later each rider, see and fulfil only their own part of a shopper's basket, while the shopper follows all of them from one "My orders" list.

## 🗺️ Roadmap

- [x] Multi-store cart with one order per shop
- [x] Per-shop storefronts designed in the admin panel
- [x] 50 km delivery radius for nearby shops
- [x] Emulator demo, Docker image and CI
- [ ] Release signing and the `com.vaibhav.localbazaar.shop` id ([#2](https://github.com/vaibhavhariramani/multi-store-ecommerce-app/pull/2))
- [ ] Online payments with Razorpay ([#1](https://github.com/vaibhavhariramani/multi-store-ecommerce-app/pull/1))
- [ ] In-app account deletion (required by Google Play and the App Store)
- [ ] Order cancellation
- [ ] Clear the remaining analyzer warnings and grow the test suite

## 🤝 Contributing

Bug reports, fixes and features are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) and the [Code of Conduct](CODE_OF_CONDUCT.md), then open a pull request against `main`. The emulator setup above means you can work on the app without access to any real Firebase project.

Related repositories: [local-bazaar](https://github.com/vaibhavhariramani/local-bazaar) (platform overview), [multi-store-ecommerce-admin](https://github.com/vaibhavhariramani/multi-store-ecommerce-admin) (merchant admin panel, Firestore rules, Cloud Functions) and [delivery-app-using-flutter](https://github.com/vaibhavhariramani/delivery-app-using-flutter) (rider app).

## 🔐 Privacy & security

- Location is used to find nearby shops and fill in your delivery address. It is saved with your addresses and sent with an order, so that shop and its rider can deliver it.
- No API key, Firebase config file or keystore is committed. CI and Docker use a `demo-` placeholder project that only works against local emulators.
- Access control lives in the shared Firestore security rules.
- Found a vulnerability? Please report it privately; see [SECURITY.md](SECURITY.md).

## 📄 License

[MIT](LICENSE) © 2026 Vaibhav Hariramani. See [CHANGELOG.md](CHANGELOG.md) for what's new.

---

<div align="center">

**If this project helps you, please give it a ⭐. It helps others find it.**

<a href="https://github.com/vaibhavhariramani/multi-store-ecommerce-app/stargazers"><img src="https://img.shields.io/github/stars/vaibhavhariramani/multi-store-ecommerce-app?style=for-the-badge&color=0F9D6C&logo=github" alt="Star on GitHub"></a>

Made with ❤️ in 🇮🇳 by [Vaibhav Hariramani](https://github.com/vaibhavhariramani)

</div>
