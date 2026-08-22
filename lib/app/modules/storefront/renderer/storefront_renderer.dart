import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../models/Shop.dart';
import '../../../../models/storefront/section_config.dart';
import '../../../../models/storefront/storefront_section.dart';
import '../components/announcement_bar_section.dart';
import '../components/category_grid_section.dart';
import '../components/hero_section.dart';
import '../components/image_text_section.dart';
import '../components/newsletter_section.dart';
import '../components/product_carousel_section.dart';
import '../components/product_grid_section.dart';
import '../components/promotional_banner_section.dart';
import '../components/store_information_section.dart';
import '../components/testimonials_section.dart';

/// `StorefrontSection.type -> Widget`. This is the ENTIRE dynamic-rendering
/// surface: a fixed switch over a known, closed set of types, each mapping
/// to a predefined Flutter widget already compiled into this app. There is
/// no dynamic widget interpretation, HTML parsing, or code execution here -
/// an unrecognized `type` (an Admin App version ahead of this build) is
/// logged and skipped, never guessed at.
class StorefrontRenderer {
  StorefrontRenderer._();

  static Widget buildSection(String shopId, Shop shop, StorefrontSection section) {
    final SectionConfig config = section.config;

    switch (section.type) {
      case SectionType.hero:
        return HeroSection(shopId: shopId, config: config as HeroSectionConfig);
      case SectionType.announcementBar:
        return AnnouncementBarSection(
          shopId: shopId,
          config: config as AnnouncementBarSectionConfig,
        );
      case SectionType.categoryGrid:
        return CategoryGridSection(shopId: shopId, config: config as CategoryGridSectionConfig);
      case SectionType.featuredProducts:
        return FeaturedProductsSection(
          shopId: shopId,
          config: config as FeaturedProductsSectionConfig,
        );
      case SectionType.productGrid:
        return ProductGridSection(shopId: shopId, config: config as ProductGridSectionConfig);
      case SectionType.productCarousel:
        return ProductCarouselSection(
          shopId: shopId,
          config: config as ProductCarouselSectionConfig,
        );
      case SectionType.promotionalBanner:
        return PromotionalBannerSection(
          shopId: shopId,
          config: config as PromotionalBannerSectionConfig,
        );
      case SectionType.imageText:
        return ImageTextSection(shopId: shopId, config: config as ImageTextSectionConfig);
      case SectionType.bestSellers:
        return BestSellersSection(shopId: shopId, config: config as BestSellersSectionConfig);
      case SectionType.newArrivals:
        return NewArrivalsSection(shopId: shopId, config: config as NewArrivalsSectionConfig);
      case SectionType.testimonials:
        return TestimonialsSection(shopId: shopId, config: config as TestimonialsSectionConfig);
      case SectionType.storeInformation:
        return StoreInformationSection(
          shop: shop,
          config: config as StoreInformationSectionConfig,
        );
      case SectionType.newsletter:
        return NewsletterSection(shopId: shopId, config: config as NewsletterSectionConfig);
      default:
        Get.log('StorefrontRenderer: skipping unknown section type "${section.type}"');
        return const SizedBox.shrink();
    }
  }
}
