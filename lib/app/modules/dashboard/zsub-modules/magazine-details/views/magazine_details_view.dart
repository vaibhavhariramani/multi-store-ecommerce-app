import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_slideshow/flutter_image_slideshow.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';
// Import for Android features.
import 'package:webview_flutter_android/webview_flutter_android.dart';
// Import for iOS features.
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import '../../../../../../widgets/custom_appbar.dart';
import '../../../../../routes/app_pages.dart';
import '../controllers/magazine_details_controller.dart';

class MagazineDetailsView extends GetView<MagazineDetailsController> {
  const MagazineDetailsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      Get.log(controller.magazineHasUrl.value.toString());
      return controller.magazineHasUrl.value
          ? _buildWebView(context)
          : _buildPamplateView(context);
    });
  }

  Widget _buildWebView(BuildContext context) {
    var webcontroller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // Update loading bar.
          },
          onPageStarted: (String url) {},
          onPageFinished: (String url) {},
          onWebResourceError: (WebResourceError error) {},
          onNavigationRequest: (NavigationRequest request) {
            if (request.url.startsWith('https://www.youtube.com/')) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(controller.selectedMagazine.value!.website_url as Uri);

    // if (Platform.isAndroid) WebView.platform = AndroidWebView();
    return WillPopScope(
      onWillPop: controller.handleMagazineViewBack,
      child: Scaffold(
        appBar: CustomAppBar(
          titleColor: Colors.green,
          title: controller.selectedMagazine.value?.title ?? '',
          webViewUrl: controller.webViewUrl.value,
          currentPage: Routes.MAGAZINE_DETAILS,
          showShareButton: true,
          onBackPressed: () async {
            await controller.handleMagazineViewBack().then((bool _canBack) {
              if (_canBack) {
                Get.back();
              }
            });
          },
        ),
        body: GestureDetector(
          onTap: () {
            FocusNode currentFocus = Focus.of(context);
            if (!currentFocus.hasPrimaryFocus) {
              currentFocus.unfocus();
            }
          },
          child: WebViewWidget(controller: webcontroller),

          // WebView(
          //   initialUrl: controller.selectedMagazine.value?.website_url,
          //   javascriptMode: JavaScriptMode.unrestricted,
          //   onWebViewCreated: controller.onWebViewCreated,
          //   onPageFinished: controller.onWebViewLoaded,
          // ),
        ),
      ),
    );
  }

  Widget _buildPamplateView(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        titleColor: Colors.green,
        title: controller.selectedMagazine.value?.title ?? '',
        currentPage: Routes.MAGAZINE_DETAILS,
        showShareButton: true,
      ),
      body: SafeArea(
        child: ImageSlideshow(
          width: double.maxFinite,
          height: double.maxFinite,
          isLoop: false,
          indicatorColor: Theme.of(context).indicatorColor,
          children: (controller.selectedMagazine.value!.img_tokens ?? [])
              .map((String _image) {
            Get.log('hii:' + _image);
            return _image.contains('http') || _image.contains('https')
                ? CachedNetworkImage(
                    imageUrl: _image,
                    fit: BoxFit.fill,
                  )
                : FadeInImage(
                    placeholder: AssetImage(_image),
                    image: AssetImage(_image),
                  );
          }).toList(),
        ),
      ),
    );
  }
}
