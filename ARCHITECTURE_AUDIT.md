# Architecture Audit - Local Bazaar Client App

Audited against the repository at `getx_Architecture`. Each finding lists the
evidence (file:line where possible), the root cause, and the status: **Fixed**
(in this change set), **Planned** (roadmap step), or **Needs decision**.

## 1. Stack snapshot

| Item | Value |
|---|---|
| Flutter | 3.29.2 (stable) |
| Dart SDK constraint | `>=3.0.6 <4.0.0` |
| State / DI / routing | GetX `^4.6.1` (controllers, `Get.put`/`lazyPut`, `GetMaterialApp`) |
| Backend | Firebase Auth, Cloud Firestore `^5.4.4`, Firebase Storage, Firebase Messaging |
| Other external | AWS API Gateway (magazines, `data_service.dart:404`), AppSync GraphQL endpoint (`constants.dart:40`, unused by code paths audited here) |
| Local persistence | GetStorage (cart, theme, storefront state), Firestore offline persistence (web enabled in `main.dart`) |
| Dart files under `lib/` | 185 |
| Controllers | 21 (`class *Controller extends`) |
| Cloud Functions | **None in repo.** No `functions/` directory. |
| Firestore rules / indexes | **Not in this repo.** Rules live in the admin-panel repo; `firestore.rules` and `firestore.indexes.json` cannot be audited here. |

Firestore collections touched by the client:
`Shops` (5 call sites), `Products` (5), `OnlineOrders` (4), `Users` (3), `Items` (2),
`ShopCategories`, `Notifications`, `Favorites` (sub-collection), `Banners`, `Addresses`.

## 2. Current architecture (as found)

```
UI (views, 15 widgets doing I/O directly)
 ├─> GetX controllers (21), some doing Firestore queries themselves
 ├─> DataService (god service, ~650 lines: Firestore, HTTP, favorites, cache, geo filter)
 ├─> UserService (auth + profile + favorites bootstrap + login flows)
 ├─> CartController (cart state + order placement + Firestore writes)
 └─> LocationService / AddressService
          └─> Firebase / GetStorage / AWS HTTP
```

There is **no repository layer**. Controllers, widgets and services all call
`FirebaseFirestore.instance` directly. Target layering (UI -> controller ->
repository -> datasource) is not present anywhere.

## 3. Critical bugs

### 3.1 Subscription leaks (Fixed)

| Where | Evidence | Root cause | Impact |
|---|---|---|---|
| `orders/controllers/orders_controller.dart:24-25` | `.snapshots().listen(...)` result discarded; no `onClose` | Subscription never cancelled | Listener keeps firing after the Orders screen is gone; memory leak; updates a disposed controller |
| `dashboard/controllers/dashboard_controller.dart:50-57` | `startMonitoring()` listens to `onConnectivityChanged` without keeping the subscription; no `onClose` | Same | Leak; re-entry would stack listeners |
| `dashboard/zsub-modules/sub-menu/controllers/sub_menu_controller.dart:40` | `searchForm.control('search').valueChanges.listen(...)` discarded | Same | Leak per screen visit |

Only 3 of 21 controllers with long-lived listeners implement `onClose`; the
other listener sites are in services and are app-lifetime singletons (acceptable).

### 3.2 Unbounded Firestore re-subscription (Fixed)

`profile_sub_modules/my-profile/views/my_profile_view.dart:291-296`:
`StreamBuilder(stream: FirebaseFirestore.instance.collection('OnlineOrders')...snapshots())`
creates a **new stream object on every `build()`**. `StreamBuilder` treats a
different stream instance as a new subscription, so every rebuild of the
profile screen tears down and re-establishes the listener and re-reads the
entire order history. This is a direct Firestore cost bug.

### 3.3 Client-trusted money (Needs decision - security)

`cart_controller.dart:161-270` (`placeOrder`) writes `total`, per-item `price`,
`total` (line), and `deliveryCharges` **computed on the device** from
`CartItem.unitPrice` (`models/CartItem.dart:28`), which is a snapshot of the
product price taken when the item was added and persisted in GetStorage.

- A modified client can write any price into `OnlineOrders`/`Items`.
- A stale cart silently keeps an old price after the merchant changes it.

Only Firestore rules (not in this repo) can stop tampering, and the rules
cannot re-price an order. The proper fix is a Cloud Function (`onCreate` or a
callable) that recomputes totals from `Products` and rejects mismatches. **No
Cloud Functions exist yet**, and creating them requires a Blaze-plan decision
from you.

### 3.4 Location feature does not match the stated requirement (Planned)

`data_service.dart:47` sets `_nearbyRadiusKm = 20`, but the product requirement
is ~50 km. More importantly, `getAllNerbyShops` (`data_service.dart:270-330`)
does `Shops.limit(50).get()` and filters by distance **on the client**. This is
exactly the pattern the requirement forbids: it reads every store up to a cap
and computes distance on the device, so stores beyond the first 50 documents
are invisible regardless of distance, and every visit re-reads up to 50 docs.

Products have the same problem: `getAllProducts` (`data_service.dart:465`) is
`Products.limit(50)` with no location or store scoping, so Home's "Hot Deals"
shows an arbitrary 50, not products from nearby stores.

Fix requires a geohash field on `Shops` (written by the admin app) and a
geohash-range query. **Needs the admin repo change first** - tracked as Step 3.

### 3.5 N+1 reads on product cards (Planned)

`product_card.dart` (`showStoreName`) calls `DataService.getShopById` per
card inside a `FutureBuilder`. It is cached per session (`_shopByIdCache`),
so the cost is one read per distinct shop, but the calls are still issued
per card rather than batched from the parent list.

### 3.6 Unbounded queries (Planned)

- `OrdersController` and `my_profile_view` read **all** of a customer's orders
  with no `limit` (acceptable today; will need pagination as history grows).
- `Products.limit(50)` / `Shops.limit(50)` are hard caps that silently drop
  data rather than paginating.
- `getShopsByCategory` (`data_service.dart`) is a stub that always returns an
  empty list, so category pages show "Coming soon" even when stores exist.

### 3.7 Dead / unreachable data (Fixed for Hot Deals)

`DataService.allProducts` was declared, cleared, and read by the Hot Deals
sub-menu, but never populated. The Hot Deals "View all" page rendered blank.
Fixed in commit `211d6b3` by fetching through `getAllProducts()`.

## 4. Flutter / widget problems

- **UI doing I/O**: `my_profile_view.dart`, `storefront_category_view.dart`,
  `storefront_product_details_view.dart`, `product_card.dart` call Firestore
  directly from widgets. Violates "UI never queries Firebase".
- **`Get.put` inside a widget constructor**: `social_media_auth_button.dart:13`
  (`AuthSocialMediaButtons.authController = Get.put(...)`). Runs during
  construction of a widget, and `Get.put` can replace an existing instance.
- **Diagnostics in production code**: 83 `print(` calls across `lib/`
  (e.g. `product.dart` prints every field of every product on every parse).
  Replace with a levelled `AppLogger` (Step 2/4).
- **Repeated `setState`-after-await** patterns in `storefront_*_view.dart`
  guard with `if (!mounted)`, which is correct; no `setState`-after-dispose
  found in the audited views.
- **Spinners without an exit**: 15 files use `CircularProgressIndicator`.
  Several loaders have no error branch (e.g. Hot Deals row, Shops row). An
  empty fetch and a failed fetch look identical (`return []` in `DataService`),
  so "no products" and "network error" are indistinguishable to the user.

## 5. GetX problems

- **God service**: `DataService` (cache, Firestore reads, HTTP, favorites,
  location filtering, file upload) and `UserService` (auth, profile, favorites
  bootstrap, login flows) own far more than one responsibility.
- **Eager permanent singletons**: `main.dart` `RootBinding` registers 7 services
  as `permanent: true` at startup, so all of them initialise before the first
  frame, including `DataService`, whose constructor reads `UserService.to`.
- **Reactive surface**: 21 controllers, many expose `RxList`/`Rx` that the UI
  consumes through broad `Obx` wrappers around entire screens (e.g.
  `home_view.dart` wraps the whole `ScrollWrapper` in one `Obx`), so any
  single observable change rebuilds the whole page.
- **Lifecycle**: `onInit` performs network work in most controllers (Home
  fires 5 fetches from `addPostFrameCallback`), with no cancellation on
  dispose and no request de-duplication.

## 6. Security problems

| Area | Finding | Status |
|---|---|---|
| Pricing | Client computes and writes order totals and item prices (3.3) | Needs decision (Cloud Function) |
| Firestore rules | Not auditable from this repo | Needs the admin repo's `firestore.rules` |
| Notifications | New `Notifications` collection is globally readable by design; no write path in this app | Acceptable; admin must restrict writes |
| Client-writable order status | `placeOrder` writes `status: placed` and `paymentStatus` from the client | Needs rules: customers may create `placed` only |
| Secrets | `googleMapApiKey` is a hard-coded string in `constants.dart:3` | Planned: restrict key by HTTP referrer/app ID in Google Cloud |
| Credentials file | `credentials.txt` gitignored, not committed | OK |

## 7. UI / UX problems

- Home is one long `Obx` over the whole screen; sections do not load
  progressively (the target asks for location -> search -> categories ->
  products).
- No skeleton state shared across screens; `ShimmerHelper` is used
  inconsistently.
- Location is not a first-class header: the app bar shows a title and a
  picker dialog, with no "Deliver to" affordance and no saved-address chips.
- Product cards show price, MRP and an "ADD" stepper, but there is no
  optimistic add animation separate from the cart write.
- No global search screen with debounce, recents, or suggestions (current
  search is a per-screen field over an already-loaded list).

## 8. Recommended target architecture

```
lib/
  core/        constants, theme, routing, errors, logging, utils
  data/
    models/       immutable value objects (Product, Store, Order, ...)
    datasources/  FirestoreStoreSource, FirestoreProductSource, HttpMagazineSource
    repositories/ StoreRepository, ProductRepository, OrderRepository, ...
  features/    auth, location, home, stores, products, search, cart, checkout, orders, profile
```

Controllers depend on repository interfaces only. `CartController` keeps
local cart state; `OrderRepository` owns Firestore writes. Services that
must live for the whole app (auth session, location) stay permanent; data
caches are per feature and disposed with their screen.

## 9. Roadmap (matches the 17-step plan)

| Step | Scope | Status |
|---|---|---|
| 1 | This audit | **Done** |
| 2 | Crash / lifecycle fixes (3.1, 3.2) | **Done in this change set** |
| 3 | Firestore architecture: geohash on `Shops` (admin repo change), scoped product queries, Cloud Function for order pricing | Blocked on admin-repo change and a Blaze-plan decision |
| 4 | Repository layer (data/ + repositories) | Planned |
| 5 | Controller slimming (split `DataService`, `UserService`) | Planned |
| 6 | Local caching + pagination | Planned |
| 7 | Image sizing (`memCacheWidth`, Storage resize extension) | Partly present (`product_card.dart`) |
| 8-14 | Home, search, categories, store/product, cart, checkout, orders redesign | Planned |
| 15 | Animations | Planned |
| 16-17 | Tests + `flutter analyze` | `flutter analyze lib` currently reports 0 errors; tests not yet written |

## 10. Decisions needed from you

1. **Pricing authority**: approve a Cloud Function that recomputes order totals
   (requires Blaze plan).
2. **Radius**: confirm 50 km (the requirement) vs the current 20 km constant.
3. **Admin repo changes**: add a `geohash` (and `lat`/`lon`) to `Shops`, and
   restrict client writes to `OnlineOrders` in `firestore.rules`.
4. **Notifications write path**: confirm admin panel is the only writer.
