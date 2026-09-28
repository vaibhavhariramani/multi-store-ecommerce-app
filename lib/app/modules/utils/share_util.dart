import 'dart:io';

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

/// The app's canonical deployed URL - used as the base for links handed to
/// someone else, rather than `Uri.base` (which would produce a broken
/// `localhost:...` link if shared from a local dev build).
const String _deployedOrigin = 'https://local-bazaar-shop.web.app';

class ShareUtil {
  ShareUtil._();

  /// Builds a stable, shareable storefront link for a shop -
  /// `/#/store/{shopId}` resolves entirely from the URL (no reliance on
  /// in-memory navigation arguments), so it works for whoever opens it.
  static String storeLink(String shopId) => '$_deployedOrigin/#/store/$shopId';

  /// Builds a stable, shareable product link, scoped to its store - same
  /// reasoning as [storeLink]. Every product belongs to exactly one shop,
  /// so this works whether the share was triggered from the marketplace's
  /// own product-details page or a storefront's.
  static String productLink(String shopId, String productId) =>
      '$_deployedOrigin/#/store/$shopId/product/$productId';

  /// Web: no consistently-supported native share sheet across desktop
  /// browsers, so copy the link instead. Mobile: the OS share sheet
  /// (WhatsApp, Gmail, etc.), via share_plus.
  ///
  /// When [imageUrl] is given, it's attached as a file so the share sheet's
  /// own preview thumbnail is the product/store photo instead of falling
  /// back to this app's icon - `Share.share` (text-only) never had a photo
  /// to show at all.
  static Future<void> share({
    required String url,
    String? text,
    String? imageUrl,
    Rect? sharePositionOrigin,
  }) async {
    if (kIsWeb) {
      await Clipboard.setData(ClipboardData(text: url));
      BotToast.showText(text: 'Link copied to clipboard'.tr, duration: 2.seconds);
      return;
    }
    final String message = text == null ? url : '$text\n$url';
    if (imageUrl != null && imageUrl.isNotEmpty) {
      try {
        final File imageFile = await DefaultCacheManager().getSingleFile(imageUrl);
        await Share.shareXFiles(
          [XFile(imageFile.path)],
          text: message,
          sharePositionOrigin: sharePositionOrigin,
        );
        return;
      } catch (e) {
        // Fall through to the text-only share below - a broken/unreachable
        // image shouldn't block sharing the link entirely.
      }
    }
    await Share.share(
      message,
      sharePositionOrigin: sharePositionOrigin,
    );
  }
}

/// Drop-in share icon button - resolves its own tap-position (share_plus
/// needs it on iPad for the popover anchor) and delegates to [ShareUtil].
class ShareIconButton extends StatelessWidget {
  final String url;
  final String? text;
  final String? imageUrl;
  final Color? color;

  const ShareIconButton({
    Key? key,
    required this.url,
    this.text,
    this.imageUrl,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.share_outlined, color: color),
      tooltip: 'Share'.tr,
      onPressed: () {
        final RenderBox? box = context.findRenderObject() as RenderBox?;
        final Rect? origin =
            box == null ? null : box.localToGlobal(Offset.zero) & box.size;
        ShareUtil.share(url: url, text: text, imageUrl: imageUrl, sharePositionOrigin: origin);
      },
    );
  }
}
