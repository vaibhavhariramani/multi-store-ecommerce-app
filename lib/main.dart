import 'package:firebase_auth/firebase_auth.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:multi_store_ecommerce_app/services/location_service.dart';

import 'app/modules/cart/controllers/cart_controller.dart';
import 'app/routes/app_pages.dart';
import 'firebase_options.dart';
import 'services/address_service.dart';
import 'services/data_service.dart';
import 'services/notification_service.dart';
import 'services/theme_service.dart';
import 'services/user_service.dart';
import 'themes/app_theme.dart';
import 'app/modules/utils/locales/messages.dart';

/// `--dart-define=USE_FIREBASE_EMULATOR=true` runs the app against the local
/// Firebase Emulator Suite (see tool/seed and the README).
const bool useFirebaseEmulator = bool.fromEnvironment('USE_FIREBASE_EMULATOR');
const String emulatorHost = String.fromEnvironment('FIREBASE_EMULATOR_HOST', defaultValue: 'localhost');
const FirebaseOptions _demoOptions = FirebaseOptions(
  apiKey: 'demo-api-key',
  appId: '1:000000000000:web:0000000000000000',
  messagingSenderId: '000000000000',
  projectId: 'demo-local-bazaar',
  storageBucket: 'demo-local-bazaar.appspot.com',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Independent of each other, so run them concurrently rather than back to
  // back - halves the time spent on the native launch screen before the
  // first Flutter frame can render.
  await Future.wait([
    GetStorage.init(),
    Firebase.initializeApp(
      // The demo options carry a web app id, which the iOS SDK rejects at
      // launch, so iOS keeps its real config and only the hosts change.
      options: useFirebaseEmulator && defaultTargetPlatform != TargetPlatform.iOS
          ? _demoOptions
          : DefaultFirebaseOptions.currentPlatform,
    ),
  ]);

  if (useFirebaseEmulator) {
    // Local demo: everything runs against the Firebase Emulator Suite seeded
    // by tool/seed. No real project, account or key is involved.
    await FirebaseAuth.instance.useAuthEmulator(emulatorHost, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(emulatorHost, 8080);
  }

  if (kIsWeb && !useFirebaseEmulator) {
    // Mobile/desktop already cache Firestore reads on-disk by default; web
    // needs this turned on explicitly so returning visitors get instant
    // repeat loads instead of waiting on the network every time.
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
    );
  }

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({
    Key? key,
  }) : super(key: key);

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Local Bazaar',
      theme: LightAppTheme.themeData,
      darkTheme: DarkAppTheme.themeData,
      themeMode: AppThemeMode.load(),
      navigatorKey: Get.key,
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
      unknownRoute: AppPages.error404,
      builder: BotToastInit(),
      navigatorObservers: [BotToastNavigatorObserver()],
      popGesture: Get.isPopGestureEnable,
      transitionDuration: Get.defaultTransitionDuration,
      defaultTransition: Get.defaultTransition,
      locale: Get.deviceLocale ?? const Locale("US"),
      fallbackLocale: Get.deviceLocale ?? const Locale('US'),
      translations: Messages(),
      initialBinding: RootBinding(),
    );
  }
}

class RootBinding implements Bindings {
  @override
  void dependencies() {
    // Get.put(AmplifyServices(), permanent: true);
    Get.put(LocationService(), permanent: true);
    Get.put(UserService(), permanent: true);
    Get.put(AddressService(), permanent: true);
    Get.put(DataService(), permanent: true);
    Get.put(CartController(), permanent: true);
    Get.put(NotificationService(), permanent: true);
  }
}
