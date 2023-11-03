import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:vds_ecom/services/location_service.dart';

import 'app/routes/app_pages.dart';
import 'firebase_options.dart';
import 'services/data_service.dart';
import 'services/user_service.dart';
import 'themes/app_theme.dart';
import 'app/modules/utils/locales/messages.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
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
      title: 'VDS Ecom',
      theme: LightAppTheme.themeData,
      darkTheme: DarkAppTheme.themeData,
      themeMode: ThemeMode.system,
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
    Get.put(DataService(), permanent: true);
  }
}
