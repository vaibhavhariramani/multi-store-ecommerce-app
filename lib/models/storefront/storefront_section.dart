import 'section_config.dart';

/// One entry in a storefront's `homepage` list: which predefined section,
/// where it sits, whether it's shown, and its typed config. This is the
/// exact JSON shape the Client App reads and maps `type -> Widget`
/// (StorefrontRenderer) - never an arbitrary widget tree.
///
/// Mirrors `StorefrontSection` in the Admin App's
/// `lib/models/storefront/storefront_section.dart`.
class StorefrontSection {
  final String id;
  final String type;
  final int order;
  final bool enabled;
  final SectionConfig config;

  const StorefrontSection({
    required this.id,
    required this.type,
    required this.order,
    required this.enabled,
    required this.config,
  });

  factory StorefrontSection.fromJson(Map<String, dynamic> json) {
    final String type = json['type']?.toString() ?? '';
    final SectionConfig Function(Map<String, dynamic>)? parser =
        sectionConfigParsers[type];
    final Map<String, dynamic> configJson =
        (json['config'] as Map<String, dynamic>?) ?? const {};
    return StorefrontSection(
      id: json['id']?.toString() ?? '',
      type: type,
      order: int.tryParse(json['order']?.toString() ?? '') ?? 0,
      enabled: json['enabled'] is bool ? json['enabled'] as bool : true,
      config: parser != null ? parser(configJson) : const UnknownSectionConfig(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'order': order,
        'enabled': enabled,
        'config': config.toJson(),
      };
}
