/// Opt-in runtime registry. Importing it retains the complete icon data map.
library;

import 'src/dm_icon_ref.dart';
import 'src/generated/registry.dart';

export 'duskmoon_icons.dart';

/// Resolves canonical IDs, bare UI names, or roles. Legacy aliases are opt-in.
///
/// Unknown names and unavailable variants return null. The caller chooses a
/// context-appropriate fallback; this function never strips provider prefixes,
/// removes state suffixes, or substitutes a software brand.
DmIconRef? resolveDmIcon(
  String name, {
  String? variant,
  bool allowLegacyAliases = false,
}) {
  final roleName = name.startsWith('role:') ? name.substring(5) : name;
  final reference =
      roles[roleName] ?? (allowLegacyAliases ? aliases[name] : null);
  final definition = icons[reference?.target ?? name] ??
      (!name.contains(':') ? icons['ui:$name'] : null);
  if (definition == null) return null;
  final selected = variant ?? reference?.variant ?? definition.defaultVariant;
  if (!definition.variants.containsKey(selected)) return null;
  return DmIconRef(
    definition,
    variant: selected,
    mirrorInRtl: reference?.direction == 'mirror' || definition.rtl == 'mirror',
  );
}
