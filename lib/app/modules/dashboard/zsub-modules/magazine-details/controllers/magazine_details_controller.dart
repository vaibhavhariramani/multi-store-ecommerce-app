import 'dart:async';
import 'package:ecom_customer/models/Magazines.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

class MagazineDetailsController extends GetxController {
  final RxBool magazineHasUrl = false.obs;

  final Rx<Magazines?> selectedMagazine = Rx<Magazines?>(null);

  final RxBool isLoading = false.obs;

  late WebViewController _rootwebViewController;

  final Completer<WebViewController> _webViewController =
      Completer<WebViewController>();

  final RxString webViewUrl = ''.obs;

  @override
  void onInit() {
    if (Get.arguments != null) {
      selectedMagazine(Get.arguments['magazine']);

      if (Get.arguments.containsKey('hasUrl')) {
        magazineHasUrl(Get.arguments['hasUrl']);
      }
    }
    super.onInit();
  }

  void onWebViewCreated(WebViewController _controller) async {
    _webViewController.future.then(
      (WebViewController value) => _rootwebViewController = _controller,
    );
    _webViewController.complete(_controller);
  }

  void onWebViewLoaded(_) async {
    await _rootwebViewController.currentUrl().then((String? _url) {
      webViewUrl(_url);
    });
    isLoading(false);
  }

  Future<bool> handleMagazineViewBack() async {
    if (await _rootwebViewController.canGoBack()) {
      _rootwebViewController.goBack();
      return false;
    } else {
      return true;
    }
  }
}
