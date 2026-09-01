import 'package:cloud_firestore/cloud_firestore.dart';

import 'storefront_section.dart';

/// Mirrors the Admin App's `lib/models/storefront/storefront_config.dart`
/// field-for-field - the two apps share this schema as an informal
/// contract (see architecture doc in the storefront module).
class StorefrontBranding {
  final String storeName;
  final String tagline;
  final String logoUrl;
  final String faviconUrl;
  final String coverImageUrl;

  const StorefrontBranding({
    this.storeName = '',
    this.tagline = '',
    this.logoUrl = '',
    this.faviconUrl = '',
    this.coverImageUrl = '',
  });

  factory StorefrontBranding.fromJson(Map<String, dynamic>? j) => StorefrontBranding(
        storeName: j?['storeName']?.toString() ?? '',
        tagline: j?['tagline']?.toString() ?? '',
        logoUrl: j?['logoUrl']?.toString() ?? '',
        faviconUrl: j?['faviconUrl']?.toString() ?? '',
        coverImageUrl: j?['coverImageUrl']?.toString() ?? '',
      );
}

/// `buttonStyle` is one of `rounded` | `pill` | `square`; `fontFamily` one
/// of [predefinedFontFamilies] - both closed lists, so the Client App only
/// ever has to handle known values.
const List<String> predefinedFontFamilies = [
  'System Default',
  'Poppins',
  'Roboto',
  'Inter',
  'Lato',
  'Montserrat',
];
const List<String> predefinedButtonStyles = ['rounded', 'pill', 'square'];

class StorefrontTheme {
  final String primaryColor;
  final String secondaryColor;
  final String accentColor;
  final String backgroundColor;
  final String textColor;
  final int borderRadius;
  final String buttonStyle;
  final String fontFamily;

  // Optional dark-mode palette - null (not an empty-string default like the
  // light fields above) means "not configured", so StoreThemeBuilder knows
  // to auto-derive a dark palette from the light one above rather than
  // treating an absent value as a real color choice.
  final String? darkPrimaryColor;
  final String? darkSecondaryColor;
  final String? darkAccentColor;
  final String? darkBackgroundColor;
  final String? darkTextColor;

  // Defaults match this app's own brand palette (AppTheme.brandSeed /
  // brandSeedDark in lib/themes/app_theme.dart) so a merchant who never
  // customizes their storefront still gets a cohesive, Shopify-green look
  // instead of a generic slate-and-amber placeholder scheme.
  const StorefrontTheme({
    this.primaryColor = '#0F9D6C',
    this.secondaryColor = '#34C98E',
    this.accentColor = '#0F9D6C',
    this.backgroundColor = '#FFFFFF',
    this.textColor = '#111827',
    this.borderRadius = 10,
    this.buttonStyle = 'rounded',
    this.fontFamily = 'System Default',
    this.darkPrimaryColor,
    this.darkSecondaryColor,
    this.darkAccentColor,
    this.darkBackgroundColor,
    this.darkTextColor,
  });

  factory StorefrontTheme.fromJson(Map<String, dynamic>? j) => StorefrontTheme(
        primaryColor: j?['primaryColor']?.toString() ?? '#0F9D6C',
        secondaryColor: j?['secondaryColor']?.toString() ?? '#34C98E',
        accentColor: j?['accentColor']?.toString() ?? '#0F9D6C',
        backgroundColor: j?['backgroundColor']?.toString() ?? '#FFFFFF',
        textColor: j?['textColor']?.toString() ?? '#111827',
        borderRadius: int.tryParse(j?['borderRadius']?.toString() ?? '') ?? 10,
        buttonStyle: j?['buttonStyle']?.toString() ?? 'rounded',
        fontFamily: j?['fontFamily']?.toString() ?? 'System Default',
        darkPrimaryColor: j?['darkPrimaryColor']?.toString(),
        darkSecondaryColor: j?['darkSecondaryColor']?.toString(),
        darkAccentColor: j?['darkAccentColor']?.toString(),
        darkBackgroundColor: j?['darkBackgroundColor']?.toString(),
        darkTextColor: j?['darkTextColor']?.toString(),
      );
}

/// `type` is one of [predefinedNavigationTypes]; `referenceId` means
/// different things per type (a category id for `category`, a page slug
/// for `page`, a URL for `external`, unused for `home`/`products`). Mapped
/// to a known route in StorefrontRenderer/navigation widgets - never
/// executed as an arbitrary route string.
const List<String> predefinedNavigationTypes = [
  'home',
  'products',
  'category',
  'collection',
  'page',
  'external',
];

class NavigationItem {
  final String label;
  final String type;
  final String referenceId;
  final int order;

  const NavigationItem({
    required this.label,
    required this.type,
    this.referenceId = '',
    this.order = 0,
  });

  factory NavigationItem.fromJson(Map<String, dynamic> j) => NavigationItem(
        label: j['label']?.toString() ?? '',
        type: j['type']?.toString() ?? 'home',
        referenceId: j['referenceId']?.toString() ?? '',
        order: int.tryParse(j['order']?.toString() ?? '') ?? 0,
      );
}

/// `type` is one of `heading` | `paragraph` | `image` - intentionally the
/// only three block types a custom page can be built from.
class PageBlock {
  final String type;
  final String value;
  const PageBlock({required this.type, required this.value});
  factory PageBlock.fromJson(Map<String, dynamic> j) =>
      PageBlock(type: j['type']?.toString() ?? 'paragraph', value: j['value']?.toString() ?? '');
}

class CustomPage {
  final String slug;
  final String title;
  final List<PageBlock> content;
  const CustomPage({required this.slug, required this.title, this.content = const []});
  factory CustomPage.fromJson(Map<String, dynamic> j) => CustomPage(
        slug: j['slug']?.toString() ?? '',
        title: j['title']?.toString() ?? '',
        content: (j['content'] as List<dynamic>? ?? const [])
            .map((e) => PageBlock.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// The full shape of `Shops/{shopId}/Storefront/published` (the Client App
/// never reads `.../draft` - that's owner/admin-only per Firestore rules).
class StorefrontConfig {
  final int schemaVersion;
  final StorefrontBranding branding;
  final StorefrontTheme theme;
  final List<StorefrontSection> homepage;
  final List<NavigationItem> navigation;
  final List<CustomPage> pages;
  final DateTime? updatedAt;

  const StorefrontConfig({
    this.schemaVersion = 1,
    this.branding = const StorefrontBranding(),
    this.theme = const StorefrontTheme(),
    this.homepage = const [],
    this.navigation = const [],
    this.pages = const [],
    this.updatedAt,
  });

  /// Homepage sections, enabled-only, sorted by `order` - what
  /// StorefrontRenderer actually iterates.
  List<StorefrontSection> get visibleHomepage {
    final List<StorefrontSection> sections =
        homepage.where((StorefrontSection s) => s.enabled).toList();
    sections.sort((a, b) => a.order.compareTo(b.order));
    return sections;
  }

  factory StorefrontConfig.fromJson(Map<String, dynamic>? j) {
    if (j == null) return const StorefrontConfig();
    final dynamic updatedAtRaw = j['updatedAt'];
    return StorefrontConfig(
      schemaVersion: int.tryParse(j['schemaVersion']?.toString() ?? '') ?? 1,
      branding: StorefrontBranding.fromJson(j['branding'] as Map<String, dynamic>?),
      theme: StorefrontTheme.fromJson(j['theme'] as Map<String, dynamic>?),
      homepage: (j['homepage'] as List<dynamic>? ?? const [])
          .map((e) => StorefrontSection.fromJson(e as Map<String, dynamic>))
          .toList(),
      navigation: (j['navigation'] as List<dynamic>? ?? const [])
          .map((e) => NavigationItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      pages: (j['pages'] as List<dynamic>? ?? const [])
          .map((e) => CustomPage.fromJson(e as Map<String, dynamic>))
          .toList(),
      updatedAt: updatedAtRaw is Timestamp ? updatedAtRaw.toDate() : null,
    );
  }
}
