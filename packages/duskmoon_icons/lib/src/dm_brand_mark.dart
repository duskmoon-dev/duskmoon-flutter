import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'dm_icon_ref.dart';

/// A brand asset with its original aspect ratio and fixed brand colors intact.
///
/// Select mono/reversed/small assets explicitly through `DmBrandIcons`.
/// [monoColor] only resolves currentColor in a mono variant; it never recolors
/// fixed-palette marks, and brands never mirror in RTL.
class DmBrandMark extends StatelessWidget {
  const DmBrandMark(
    this.icon, {
    super.key,
    this.height = 32,
    this.monoColor,
    this.semanticLabel,
  });

  final DmIconRef icon;
  final double height;
  final Color? monoColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    if (!icon.id.startsWith('brand:')) {
      throw ArgumentError.value(icon.id, 'icon', 'Use DmIcon for UI icons');
    }
    if (monoColor != null && icon.variant != 'mono') {
      throw ArgumentError('monoColor requires an explicit mono brand variant');
    }
    final viewBox = icon.definition.viewBox;
    final glyph = SvgPicture.string(
      icon.data.svg,
      height: height,
      width: height * viewBox[2] / viewBox[3],
      theme: SvgTheme(
        currentColor:
            monoColor ?? IconTheme.of(context).color ?? const Color(0xFF000000),
      ),
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      matchTextDirection: false,
    );
    final child = ExcludeSemantics(child: glyph);
    return semanticLabel == null
        ? child
        : Semantics(label: semanticLabel, image: true, child: child);
  }
}
