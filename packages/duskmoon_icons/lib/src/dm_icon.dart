import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'dm_icon_ref.dart';

/// A monochrome UI icon that inherits size, color and opacity from [IconTheme].
///
/// Icons are decorative by default. Give standalone informative icons a
/// [semanticLabel]; buttons should own their label and keep the child decorative.
class DmIcon extends StatelessWidget {
  const DmIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
    this.mirrorInRtl,
  });

  final DmIconRef icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  /// Overrides the reference's logical direction policy, never its geometry.
  final bool? mirrorInRtl;

  @override
  Widget build(BuildContext context) {
    if (!icon.id.startsWith('ui:')) {
      throw ArgumentError.value(icon.id, 'icon', 'Use DmBrandMark for brands');
    }
    final theme = IconTheme.of(context);
    final effectiveSize = size ?? theme.size ?? 24;
    final baseColor = color ?? theme.color ?? const Color(0xFF000000);
    final effectiveColor = baseColor.withValues(
      alpha: baseColor.a * (theme.opacity ?? 1),
    );
    Widget glyph = SvgPicture.string(
      icon.data.svg,
      width: effectiveSize,
      height: effectiveSize,
      colorFilter: ColorFilter.mode(effectiveColor, BlendMode.srcIn),
      excludeFromSemantics: true,
      matchTextDirection: false,
    );
    final shouldMirror = (mirrorInRtl ??
            (icon.mirrorInRtl || icon.definition.rtl == 'mirror')) &&
        Directionality.maybeOf(context) == TextDirection.rtl;
    if (shouldMirror) {
      glyph = Transform.flip(flipX: true, child: glyph);
    }
    final child = ExcludeSemantics(child: glyph);
    return semanticLabel == null
        ? child
        : Semantics(label: semanticLabel, image: true, child: child);
  }
}
