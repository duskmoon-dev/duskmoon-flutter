import 'package:duskmoon_icons/duskmoon_icons.dart' show IconId;
import 'package:duskmoon_icons/src/generated/registry.dart' as catalog;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every generated variant compiles through the Flutter SVG renderer',
      () async {
    expect(catalog.icons.keys,
        unorderedEquals(IconId.values.map((id) => id.value)));
    for (final definition in catalog.icons.values) {
      expect(definition.variants, contains(definition.defaultVariant),
          reason: definition.id);
      for (final entry in definition.variants.entries) {
        final data = await SvgStringLoader(entry.value.svg).loadBytes(null);
        expect(data.lengthInBytes, greaterThan(0),
            reason: '${definition.id}/${entry.key}');
      }
    }
  }, timeout: const Timeout(Duration(minutes: 1)));
}
