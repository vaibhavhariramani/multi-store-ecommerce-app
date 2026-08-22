/// One of the 13 predefined homepage section types the Client App's fixed
/// widget library knows how to render. This string is the only thing that
/// travels as `StorefrontSection.type` — the Client App switches on it to
/// pick a widget (see StorefrontRenderer); no arbitrary UI is ever stored.
///
/// Mirrors `SectionType` in the Admin App's
/// `lib/models/storefront/section_config.dart` field-for-field - the two
/// apps share this schema as an informal contract.
class SectionType {
  SectionType._();
  static const String hero = 'hero';
  static const String announcementBar = 'announcement_bar';
  static const String categoryGrid = 'category_grid';
  static const String featuredProducts = 'featured_products';
  static const String productGrid = 'product_grid';
  static const String productCarousel = 'product_carousel';
  static const String promotionalBanner = 'promotional_banner';
  static const String imageText = 'image_text';
  static const String bestSellers = 'best_sellers';
  static const String newArrivals = 'new_arrivals';
  static const String testimonials = 'testimonials';
  static const String storeInformation = 'store_information';
  static const String newsletter = 'newsletter';
}

/// Base type every section's `config` object implements.
abstract class SectionConfig {
  const SectionConfig();
  Map<String, dynamic> toJson();
}

/// Renders as a plain empty section - used when `type` isn't in
/// [sectionConfigParsers] (e.g. a newer Admin App version wrote a section
/// type this build doesn't know about yet) instead of throwing while
/// loading the published config.
class UnknownSectionConfig extends SectionConfig {
  const UnknownSectionConfig();
  @override
  Map<String, dynamic> toJson() => const {};
}

String? _str(Map<String, dynamic> j, String key) => j[key]?.toString();
List<String> _strList(Map<String, dynamic> j, String key) =>
    (j[key] as List<dynamic>? ?? const []).map((e) => e.toString()).toList();
int _int(Map<String, dynamic> j, String key, [int fallback = 0]) =>
    int.tryParse(j[key]?.toString() ?? '') ?? fallback;
bool _bool(Map<String, dynamic> j, String key, [bool fallback = false]) =>
    j[key] is bool ? j[key] as bool : fallback;

class HeroSectionConfig extends SectionConfig {
  final String title;
  final String subtitle;
  final String imageUrl;
  final String buttonText;
  final String buttonAction;
  const HeroSectionConfig({
    this.title = '',
    this.subtitle = '',
    this.imageUrl = '',
    this.buttonText = '',
    this.buttonAction = '',
  });
  factory HeroSectionConfig.fromJson(Map<String, dynamic> j) => HeroSectionConfig(
        title: _str(j, 'title') ?? '',
        subtitle: _str(j, 'subtitle') ?? '',
        imageUrl: _str(j, 'imageUrl') ?? '',
        buttonText: _str(j, 'buttonText') ?? '',
        buttonAction: _str(j, 'buttonAction') ?? '',
      );
  @override
  Map<String, dynamic> toJson() => {
        'title': title,
        'subtitle': subtitle,
        'imageUrl': imageUrl,
        'buttonText': buttonText,
        'buttonAction': buttonAction,
      };
}

class AnnouncementBarSectionConfig extends SectionConfig {
  final String message;
  final String link;
  const AnnouncementBarSectionConfig({this.message = '', this.link = ''});
  factory AnnouncementBarSectionConfig.fromJson(Map<String, dynamic> j) =>
      AnnouncementBarSectionConfig(
        message: _str(j, 'message') ?? '',
        link: _str(j, 'link') ?? '',
      );
  @override
  Map<String, dynamic> toJson() => {'message': message, 'link': link};
}

class CategoryGridSectionConfig extends SectionConfig {
  final String title;
  final List<String> categoryIds;
  const CategoryGridSectionConfig({this.title = '', this.categoryIds = const []});
  factory CategoryGridSectionConfig.fromJson(Map<String, dynamic> j) =>
      CategoryGridSectionConfig(
        title: _str(j, 'title') ?? '',
        categoryIds: _strList(j, 'categoryIds'),
      );
  @override
  Map<String, dynamic> toJson() => {'title': title, 'categoryIds': categoryIds};
}

class FeaturedProductsSectionConfig extends SectionConfig {
  final String title;
  final List<String> productIds;
  const FeaturedProductsSectionConfig({this.title = '', this.productIds = const []});
  factory FeaturedProductsSectionConfig.fromJson(Map<String, dynamic> j) =>
      FeaturedProductsSectionConfig(
        title: _str(j, 'title') ?? '',
        productIds: _strList(j, 'productIds'),
      );
  @override
  Map<String, dynamic> toJson() => {'title': title, 'productIds': productIds};
}

class ProductGridSectionConfig extends SectionConfig {
  final String title;
  final List<String> productIds;
  final int columns;
  const ProductGridSectionConfig({
    this.title = '',
    this.productIds = const [],
    this.columns = 2,
  });
  factory ProductGridSectionConfig.fromJson(Map<String, dynamic> j) => ProductGridSectionConfig(
        title: _str(j, 'title') ?? '',
        productIds: _strList(j, 'productIds'),
        columns: _int(j, 'columns', 2),
      );
  @override
  Map<String, dynamic> toJson() =>
      {'title': title, 'productIds': productIds, 'columns': columns};
}

class ProductCarouselSectionConfig extends SectionConfig {
  final String title;
  final List<String> productIds;
  const ProductCarouselSectionConfig({this.title = '', this.productIds = const []});
  factory ProductCarouselSectionConfig.fromJson(Map<String, dynamic> j) =>
      ProductCarouselSectionConfig(
        title: _str(j, 'title') ?? '',
        productIds: _strList(j, 'productIds'),
      );
  @override
  Map<String, dynamic> toJson() => {'title': title, 'productIds': productIds};
}

class PromotionalBannerSectionConfig extends SectionConfig {
  final String title;
  final String subtitle;
  final String imageUrl;
  final String buttonText;
  final String buttonAction;
  const PromotionalBannerSectionConfig({
    this.title = '',
    this.subtitle = '',
    this.imageUrl = '',
    this.buttonText = '',
    this.buttonAction = '',
  });
  factory PromotionalBannerSectionConfig.fromJson(Map<String, dynamic> j) =>
      PromotionalBannerSectionConfig(
        title: _str(j, 'title') ?? '',
        subtitle: _str(j, 'subtitle') ?? '',
        imageUrl: _str(j, 'imageUrl') ?? '',
        buttonText: _str(j, 'buttonText') ?? '',
        buttonAction: _str(j, 'buttonAction') ?? '',
      );
  @override
  Map<String, dynamic> toJson() => {
        'title': title,
        'subtitle': subtitle,
        'imageUrl': imageUrl,
        'buttonText': buttonText,
        'buttonAction': buttonAction,
      };
}

class ImageTextSectionConfig extends SectionConfig {
  final String title;
  final String description;
  final String imageUrl;
  final String buttonText;
  final String buttonAction;
  const ImageTextSectionConfig({
    this.title = '',
    this.description = '',
    this.imageUrl = '',
    this.buttonText = '',
    this.buttonAction = '',
  });
  factory ImageTextSectionConfig.fromJson(Map<String, dynamic> j) => ImageTextSectionConfig(
        title: _str(j, 'title') ?? '',
        description: _str(j, 'description') ?? '',
        imageUrl: _str(j, 'imageUrl') ?? '',
        buttonText: _str(j, 'buttonText') ?? '',
        buttonAction: _str(j, 'buttonAction') ?? '',
      );
  @override
  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'imageUrl': imageUrl,
        'buttonText': buttonText,
        'buttonAction': buttonAction,
      };
}

class BestSellersSectionConfig extends SectionConfig {
  final String title;
  final int limit;
  const BestSellersSectionConfig({this.title = 'Best Sellers', this.limit = 8});
  factory BestSellersSectionConfig.fromJson(Map<String, dynamic> j) => BestSellersSectionConfig(
        title: _str(j, 'title') ?? 'Best Sellers',
        limit: _int(j, 'limit', 8),
      );
  @override
  Map<String, dynamic> toJson() => {'title': title, 'limit': limit};
}

class NewArrivalsSectionConfig extends SectionConfig {
  final String title;
  final int limit;
  const NewArrivalsSectionConfig({this.title = 'New Arrivals', this.limit = 8});
  factory NewArrivalsSectionConfig.fromJson(Map<String, dynamic> j) => NewArrivalsSectionConfig(
        title: _str(j, 'title') ?? 'New Arrivals',
        limit: _int(j, 'limit', 8),
      );
  @override
  Map<String, dynamic> toJson() => {'title': title, 'limit': limit};
}

class TestimonialItem {
  final String name;
  final String message;
  final int rating;
  const TestimonialItem({required this.name, required this.message, this.rating = 5});
  factory TestimonialItem.fromJson(Map<String, dynamic> j) => TestimonialItem(
        name: j['name']?.toString() ?? '',
        message: j['message']?.toString() ?? '',
        rating: int.tryParse(j['rating']?.toString() ?? '') ?? 5,
      );
  Map<String, dynamic> toJson() => {'name': name, 'message': message, 'rating': rating};
}

class TestimonialsSectionConfig extends SectionConfig {
  final String title;
  final List<TestimonialItem> items;
  const TestimonialsSectionConfig({this.title = 'What our customers say', this.items = const []});
  factory TestimonialsSectionConfig.fromJson(Map<String, dynamic> j) => TestimonialsSectionConfig(
        title: _str(j, 'title') ?? 'What our customers say',
        items: (j['items'] as List<dynamic>? ?? const [])
            .map((e) => TestimonialItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
  @override
  Map<String, dynamic> toJson() =>
      {'title': title, 'items': items.map((e) => e.toJson()).toList()};
}

class StoreInformationSectionConfig extends SectionConfig {
  final bool showAddress;
  final bool showPhone;
  final bool showHours;
  final String customText;
  const StoreInformationSectionConfig({
    this.showAddress = true,
    this.showPhone = true,
    this.showHours = true,
    this.customText = '',
  });
  factory StoreInformationSectionConfig.fromJson(Map<String, dynamic> j) =>
      StoreInformationSectionConfig(
        showAddress: _bool(j, 'showAddress', true),
        showPhone: _bool(j, 'showPhone', true),
        showHours: _bool(j, 'showHours', true),
        customText: _str(j, 'customText') ?? '',
      );
  @override
  Map<String, dynamic> toJson() => {
        'showAddress': showAddress,
        'showPhone': showPhone,
        'showHours': showHours,
        'customText': customText,
      };
}

class NewsletterSectionConfig extends SectionConfig {
  final String title;
  final String subtitle;
  final String buttonText;
  const NewsletterSectionConfig({
    this.title = 'Join our newsletter',
    this.subtitle = '',
    this.buttonText = 'Subscribe',
  });
  factory NewsletterSectionConfig.fromJson(Map<String, dynamic> j) => NewsletterSectionConfig(
        title: _str(j, 'title') ?? 'Join our newsletter',
        subtitle: _str(j, 'subtitle') ?? '',
        buttonText: _str(j, 'buttonText') ?? 'Subscribe',
      );
  @override
  Map<String, dynamic> toJson() =>
      {'title': title, 'subtitle': subtitle, 'buttonText': buttonText};
}

/// `type` string -> config parser. Used by `StorefrontSection.fromJson`;
/// an unrecognized type falls back to [UnknownSectionConfig] rather than
/// throwing, so the Client App and Admin App can evolve independently.
final Map<String, SectionConfig Function(Map<String, dynamic>)> sectionConfigParsers = {
  SectionType.hero: HeroSectionConfig.fromJson,
  SectionType.announcementBar: AnnouncementBarSectionConfig.fromJson,
  SectionType.categoryGrid: CategoryGridSectionConfig.fromJson,
  SectionType.featuredProducts: FeaturedProductsSectionConfig.fromJson,
  SectionType.productGrid: ProductGridSectionConfig.fromJson,
  SectionType.productCarousel: ProductCarouselSectionConfig.fromJson,
  SectionType.promotionalBanner: PromotionalBannerSectionConfig.fromJson,
  SectionType.imageText: ImageTextSectionConfig.fromJson,
  SectionType.bestSellers: BestSellersSectionConfig.fromJson,
  SectionType.newArrivals: NewArrivalsSectionConfig.fromJson,
  SectionType.testimonials: TestimonialsSectionConfig.fromJson,
  SectionType.storeInformation: StoreInformationSectionConfig.fromJson,
  SectionType.newsletter: NewsletterSectionConfig.fromJson,
};
