import 'package:flutter/foundation.dart';

import 'generated/icon_definition.dart';

/// A typed icon selection. Geometry remains in generated [definition] data.
@immutable
final class DmIconRef {
  const DmIconRef(
    this.definition, {
    required this.variant,
    this.mirrorInRtl = false,
  });

  final IconDefinition definition;
  final String variant;

  /// Logical navigation can mirror. Physical arrows and brands do not by default.
  final bool mirrorInRtl;

  String get id => definition.id;

  /// Invalid variants fail visibly instead of silently changing their meaning.
  IconVariant get data =>
      definition.variants[variant] ??
      (throw ArgumentError.value(variant, 'variant', 'Unavailable for $id'));
}
