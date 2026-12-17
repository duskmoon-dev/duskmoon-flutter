import 'dart:io';

import 'package:duskmoon_icons/duskmoon_icons.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('original SVG variants remain legible at application sizes',
      (tester) async {
    const boundary = Key('icon-matrix');
    const samples = [
      DmIcons.search,
      DmIcons.settings,
      DmIcons.folder,
      DmIcons.folderOpen,
      DmIcons.imageError,
      DmIcons.imageOff,
      DmIcons.star,
      DmIcons.starSolid,
      DmIcons.fullscreen,
      DmIcons.maximize,
    ];
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(
          key: boundary,
          child: SizedBox(
            width: 640,
            height: 384,
            child: Column(children: [
              for (final dark in [false, true])
                ColoredBox(
                  color:
                      dark ? const Color(0xFF192936) : const Color(0xFFFFFFFF),
                  child: IconTheme(
                    data: IconThemeData(
                      color: dark
                          ? const Color(0xFFF5F7FA)
                          : const Color(0xFF192936),
                    ),
                    child: Column(children: [
                      for (final size in [16.0, 20.0, 24.0, 32.0])
                        SizedBox(
                          height: 48,
                          child: Row(children: [
                            for (final sample in samples)
                              SizedBox(
                                width: 64,
                                child:
                                    Center(child: DmIcon(sample, size: size)),
                              ),
                          ]),
                        ),
                    ]),
                  ),
                ),
            ]),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // Keep exact comparisons despite host differences in SVG edge rasterization.
    final suffix = Platform.isMacOS ? '_macos' : '';
    await expectLater(
      find.byKey(boundary),
      matchesGoldenFile('goldens/dm_icon_states$suffix.png'),
    );
  });
}
