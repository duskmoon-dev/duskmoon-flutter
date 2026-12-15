import 'package:duskmoon_icons/src/generated/registry.dart' as catalog;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every generated variant compiles through the Flutter SVG renderer',
      () async {
    var count = 0;
    for (final definition in catalog.icons.values) {
      for (final entry in definition.variants.entries) {
        final data = await SvgStringLoader(entry.value.svg).loadBytes(null);
        expect(data.lengthInBytes, greaterThan(0),
            reason: '${definition.id}/${entry.key}');
        count++;
      }
    }
    expect(catalog.icons.length, 265);
    expect(count, 354);
  }, timeout: const Timeout(Duration(minutes: 1)));
}
