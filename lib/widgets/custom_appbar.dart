import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconly/iconly.dart';
import 'package:tap_debouncer/tap_debouncer.dart';
import 'package:multi_store_ecommerce_app/constants/constants.dart';

import '../app/modules/dashboard/controllers/dashboard_controller.dart';
import '../app/modules/dashboard/dashboard_modules/notifications/widgets/notifications_popover.dart';
import '../app/modules/utils/pick_location/views/widgets/select_location_dialog.dart';
import '../app/routes/app_pages.dart';
import '../services/address_service.dart';
import '../services/location_service.dart';
import '../services/user_service.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String webViewUrl;
  final String currentPage;
  final bool automaticallyImplyLeading;
  final bool showNotificationButton;
  final bool showFavoriteButton;
  final bool showSearchButton;
  final bool showFilterButton;
  final VoidCallback? onSearchButtonPressed;
  final ValueChanged<bool>? onFavoriteButtonPressed;
  final VoidCallback? onFilterButtonPressed;
  final VoidCallback? onBackPressed;
  final bool isFavoriteItemValue;
  final Color? titleColor;

  /// Extra action icons appended after the built-in ones (e.g. a share
  /// button) - callers that need something this app bar doesn't already
  /// model as a boolean+callback pair pass widgets directly instead.
  final List<Widget>? extraActions;

  const CustomAppBar({
    Key? key,
    this.title = '',
    this.titleColor,
    this.webViewUrl = '',
    required this.currentPage,
    this.automaticallyImplyLeading = true,
    this.showNotificationButton = false,
    this.showFavoriteButton = false,
    this.isFavoriteItemValue = false,
    this.showSearchButton = false,
    this.showFilterButton = false,
    this.onSearchButtonPressed,
    this.onFavoriteButtonPressed,
    this.onFilterButtonPressed,
    this.onBackPressed,
    this.extraActions,
  }) : super(key: key);

  @override
  Size get preferredSize => const Size(double.maxFinite, kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final UserService _userService = UserService.to;
    return AppBar(
      centerTitle: false,
      titleSpacing: currentPage == Routes.HOME
          ? Get.width * 0.01
          : (currentPage == Routes.HOME ||
                  currentPage == Routes.DISCOUNT ||
                  currentPage == Routes.FAVORITES ||
                  currentPage == Routes.PROFILE)
              ? AppBarTheme.of(context).titleSpacing
              : (Get.width * 0.01) - 10,
      backgroundColor: Colors.transparent,
      automaticallyImplyLeading: false,
      leading: currentPage == Routes.HOME
          // ? InkWell(
          //     onTap: () {
          //       _userService.amplifyUser.value == null
          //           ? Get.toNamed(Routes.AUTHENTICATION)
          //           : Get.toNamed(Routes.MY_PROFILE);
          //     },
          //     child: ProfileImage(
          //         image: UserService.to.isLoggedIn
          //             ? _userService.amplifyUser.value?.img_token ?? ""
          //             : "",
          //         radius: 20),
          //   )
          ? IconButton(
              // Was a hardcoded red PNG asset, clashing with the brand's
              // green palette everywhere else - a themed icon matches (and
              // follows dark mode) instead.
              icon: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 1.4,
                  ),
                ),
                child: Icon(
                  IconlyLight.location,
                  size: 16,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              onPressed: () => Get.dialog(
                const SelectLocationDialog(),
                barrierDismissible: true,
              ),
              color: Colors.transparent,
              focusColor: Colors.transparent,
              hoverColor: Colors.transparent,
              splashColor: Colors.transparent,
              disabledColor: Colors.transparent,
              highlightColor: Colors.transparent,
            )
          : currentPage == Routes.HOME ||
                  currentPage == Routes.DISCOUNT ||
                  currentPage == Routes.FAVORITES ||
                  currentPage == Routes.PROFILE
              ?
              // null
              IconButton(
                  icon: Icon(
                    Icons.menu,
                    color: Theme.of(context).appBarTheme.iconTheme?.color,
                  ),
                  onPressed: () => Get.find<DashboardController>()
                      .scaffoldKey
                      .currentState!
                      .openDrawer(),
                  color: Colors.transparent,
                  focusColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                  splashColor: Colors.transparent,
                  disabledColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                )
              : IconButton(
                  icon: Center(
                    child: Image.asset(
                      "assets/icons/back.png",
                      scale: 1,
                      width: Theme.of(context).iconTheme.size ?? 20,
                      height: Theme.of(context).iconTheme.size ?? 20,
                      color: Theme.of(context).appBarTheme.iconTheme?.color,
                    ),
                  ),
                  onPressed: onBackPressed ??
                      () {
                        // Tab pages (Cart in particular) are reached via
                        // NestedNav.offAndToNamed, which replaces the whole
                        // nested stack - there's nothing above them to pop,
                        // so a plain Get.back() silently did nothing. Fall
                        // back to the Home tab when there's truly nowhere
                        // to go back to.
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        } else if (Get.isRegistered<DashboardController>()) {
                          Get.find<DashboardController>().changeTab(0);
                        } else {
                          Get.offAllNamed(Routes.DASHBOARD);
                        }
                      },
                  color: Colors.transparent,
                  focusColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                  splashColor: Colors.transparent,
                  disabledColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                ),
      title: currentPage == Routes.HOME
          ? GestureDetector(
              onTap: () => Get.dialog(
                const SelectLocationDialog(),
                barrierDismissible: true,
              ),
              child: _buildHomeTitle(context),
            )
          : Get.currentRoute == Routes.MAGAZINE_DETAILS
              ? _buildMagazineTitle(context)
              : Text(
                  title == ''
                      ? currentPage == Routes.DISCOUNT
                          ? "Discount".tr
                          : currentPage == Routes.FAVORITES
                              ? "Favorites".tr
                              : currentPage == Routes.PROFILE
                                  ? "Profile".tr
                                  : (title)
                                      .replaceAll('-', ' ')
                                      .replaceAll('_', ' ')
                                      .capitalize!
                      : (title)
                          .tr
                          .replaceAll('-', ' ')
                          .replaceAll('_', ' ')
                          .capitalize!,
                  textScaleFactor: 1.0,
                  style: AppBarTheme.of(context).titleTextStyle?.copyWith(
                        color: titleColor,
                        fontSize: 20,
                      ),
                ),
      actions: [
        Visibility(
          visible: showNotificationButton,
          // `Builder` gives a context scoped to just this icon button, so
          // NotificationsPopover.show can find its RenderBox to anchor the
          // dropdown - the outer `context` belongs to the whole AppBar.
          child: Builder(
            builder: (BuildContext iconContext) => IconButton(
              icon: Icon(
                IconlyLight.notification,
                color: Theme.of(context).appBarTheme.iconTheme?.color,
              ),
              onPressed: () => NotificationsPopover.show(iconContext),
              color: Colors.transparent,
              focusColor: Colors.transparent,
              hoverColor: Colors.transparent,
              splashColor: Colors.transparent,
              disabledColor: Colors.transparent,
              highlightColor: Colors.transparent,
            ),
          ),
        ),
        Visibility(
          visible: showFavoriteButton && onFavoriteButtonPressed != null,
          child: TapDebouncer(
            onTap: onFavoriteButtonPressed == null
                ? null
                : () async {
                    onFavoriteButtonPressed!(isFavoriteItemValue);
                    await Future<void>.delayed(1.seconds);
                  },
            builder: (BuildContext context, TapDebouncerFunc? onFavTap) {
              return IconButton(
                icon: Icon(
                  isFavoriteItemValue ? IconlyBold.heart : IconlyLight.heart,
                  color: isFavoriteItemValue
                      ? Colors.green
                      : Theme.of(context).appBarTheme.iconTheme?.color,
                ),
                onPressed: onFavTap,
                color: Theme.of(context).appBarTheme.iconTheme?.color,
                focusColor: Colors.transparent,
                hoverColor: Colors.transparent,
                splashColor: Colors.transparent,
                disabledColor: Colors.transparent,
                highlightColor: Colors.transparent,
              );
            },
          ),
        ),
        Visibility(
          visible: showSearchButton && onSearchButtonPressed != null,
          child: IconButton(
            icon: Icon(
              IconlyLight.search,
              color: Theme.of(context).appBarTheme.iconTheme?.color,
            ),
            onPressed: onSearchButtonPressed ?? () {},
            color: Theme.of(context).appBarTheme.iconTheme?.color,
            focusColor: Colors.transparent,
            hoverColor: Colors.transparent,
            splashColor: Colors.transparent,
            disabledColor: Colors.transparent,
            highlightColor: Colors.transparent,
          ),
        ),
        Visibility(
          visible: showFilterButton && onFilterButtonPressed != null,
          child: IconButton(
            icon: Icon(
              IconlyLight.filter,
              color: Theme.of(context).appBarTheme.iconTheme?.color,
            ),
            onPressed: onFilterButtonPressed ?? () {},
            color: Theme.of(context).appBarTheme.iconTheme?.color,
            focusColor: Colors.transparent,
            hoverColor: Colors.transparent,
            splashColor: Colors.transparent,
            disabledColor: Colors.transparent,
            highlightColor: Colors.transparent,
          ),
        ),
        ...?extraActions,
      ],
    );
  }

  /// A static "Hello" reads flat next to a name every single visit - the
  /// time-of-day variant is a small, free touch of personality other
  /// premium shopping apps use for the same greeting slot.
  String _timeOfDayGreeting() {
    final int hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning'.tr;
    if (hour < 17) return 'Good afternoon'.tr;
    return 'Good evening'.tr;
  }

  /// Prefers the saved address's own label ("Murlipura, Jaipur", "Home
  /// (Galway)") - short and already reads like a market name. Falls back to
  /// the raw resolved address text, capped at 50 characters with an
  /// ellipsis so a long reverse-geocoded string never blows out the fixed-
  /// width row next to it. "Pick address" only shows when nothing has
  /// resolved yet at all.
  String _locationLabel() {
    final String? savedLabel = AddressService.to.defaultAddress?.label;
    if (savedLabel != null && savedLabel.isNotEmpty) return savedLabel;

    final String resolved = LocationService.to.selectedAddress.value;
    if (resolved.isEmpty) return 'Pick address'.tr;
    return resolved.length > 50 ? '${resolved.substring(0, 50)}...' : resolved;
  }

  Widget _buildHomeTitle(context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
              !UserService.to.isLoggedIn || title == ''
                  ? 'Welcome'.tr
                  : '${_timeOfDayGreeting()} ${title.toTitleCase()}',
              textScaleFactor: 1.0,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppBarTheme.of(context).titleTextStyle?.copyWith(
                    fontSize: 20,
                  ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: Get.height * 0.003),
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppBarTheme.of(context).titleTextStyle?.color,
                size: 22,
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Obx(
            () => Row(
              children: [
                const Icon(
                  IconlyLight.location,
                  size: 13,
                ),
                const SizedBox(
                  width: 3,
                ),
                SizedBox(
                  width: 200,
                  child: Text(
                    _locationLabel(),
                    textScaleFactor: 1.0,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMagazineTitle(context) {
    return Container(
      width: Get.width * 0.75,
      decoration: BoxDecoration(
        color: Theme.of(context).appBarTheme.backgroundColor,
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (title).replaceAll('-', ' ').replaceAll('_', ' ').capitalize!,
            textScaleFactor: 1.0,
            textAlign: TextAlign.left,
            style: AppBarTheme.of(context).titleTextStyle?.copyWith(
                  color: titleColor,
                  fontSize: 16,
                ),
          ),
          SizedBox(
            height: Get.height * 0.005,
          ),
          Visibility(
            visible: webViewUrl != '',
            child: Text(
              webViewUrl.contains('https')
                  ? '\uD83D\uDD12 ' + webViewUrl
                  : '\uD83D\uDD13 ' + webViewUrl,
              textScaleFactor: 1.0,
              textAlign: TextAlign.left,
              maxLines: 1,
              overflow: TextOverflow.visible,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}
