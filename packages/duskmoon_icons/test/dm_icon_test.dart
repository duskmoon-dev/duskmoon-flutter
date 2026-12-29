import 'package:duskmoon_icons/duskmoon_icons_registry.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget host(Widget child, {TextDirection direction = TextDirection.ltr}) =>
      Directionality(textDirection: direction, child: child);

  testWidgets('inherits size, disabled opacity and current color',
      (tester) async {
    await tester.pumpWidget(host(const IconTheme(
      data: IconThemeData(size: 20, color: Color(0xFF123456), opacity: 0.5),
      child: DmIcon(DmIcons.search),
    )));
    await tester.pumpAndSettle();
    final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(svg.width, 20);
    expect(svg.height, 20);
    expect(
      svg.colorFilter,
      ColorFilter.mode(
        const Color(0xFF123456).withValues(alpha: 0.5),
        BlendMode.srcIn,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('decorative glyph is silent and standalone label is spoken once',
      (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpWidget(host(const Column(children: [
        DmIcon(DmIcons.search),
        DmIcon(DmIcons.search, semanticLabel: 'Search documents'),
      ])));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Search documents'), findsOneWidget);
      expect(find.bySemanticsLabel('search'), findsNothing);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('only logical direction references mirror in RTL',
      (tester) async {
    await tester.pumpWidget(host(
      const DmIcon(DmIconRoles.navigationBack),
      direction: TextDirection.rtl,
    ));
    await tester.pumpAndSettle();
    final transform = tester.widget<Transform>(find.byType(Transform));
    expect(transform.transform.entry(0, 0), -1);

    await tester.pumpWidget(host(
      const DmIcon(DmIcons.arrowLeft),
      direction: TextDirection.rtl,
    ));
    expect(find.byType(Transform), findsNothing);

    await tester.pumpWidget(host(
      const DmIcon(DmIconRoles.navigationBack, mirrorInRtl: false),
      direction: TextDirection.rtl,
    ));
    expect(find.byType(Transform), findsNothing);
  });

  test(
      'state and variant resolution is explicit and unknown names stay unknown',
      () {
    expect(DmIcons.star.variant, 'outline');
    expect(DmIcons.starSolid.variant, 'solid');
    expect(DmIcons.star.data.svg, isNot(DmIcons.starSolid.data.svg));
    expect(resolveDmIcon('ui:image-off')?.id, 'ui:image-off');
    expect(resolveDmIcon('ui:image-error')?.id, 'ui:image-error');
    expect(resolveDmIcon('navigation.back')?.mirrorInRtl, isTrue);
    expect(resolveDmIcon('role:navigation.back')?.mirrorInRtl, isTrue);
    expect(resolveDmIcon('close')?.id, 'ui:close');
    expect(resolveDmIcon('mdi:close'), isNull);
    expect(
        resolveDmIcon('mdi:close', allowLegacyAliases: true)?.id, 'ui:close');
    expect(resolveDmIcon('ui:search', variant: 'solid'), isNull);
    expect(resolveDmIcon('mdi:github', allowLegacyAliases: true), isNull);
    expect(resolveDmIcon('unknown:close'), isNull);
    expect(resolveDmIcon('constructor'), isNull);
    expect(resolveDmIcon('toString'), isNull);
  });

  test('enable and disable resolve distinct actions in both variants', () {
    for (final (name, outline, solid, role) in const [
      ('enable', DmIcons.enable, DmIcons.enableSolid, DmIconRoles.actionEnable),
      (
        'disable',
        DmIcons.disable,
        DmIcons.disableSolid,
        DmIconRoles.actionDisable
      ),
    ]) {
      expect(outline.id, 'ui:$name');
      expect(outline.variant, 'outline');
      expect(solid.id, outline.id);
      expect(solid.variant, 'solid');
      expect(role.data, same(outline.data));
      expect(role.mirrorInRtl, isFalse);
      for (final key in [
        name,
        'ui:$name',
        'action.$name',
        'role:action.$name'
      ]) {
        final ref = resolveDmIcon(key)!;
        expect(ref.data, same(outline.data));
        expect(ref.mirrorInRtl, isFalse);
        expect(resolveDmIcon(key, variant: 'solid')?.data, same(solid.data));
      }
    }
    expect(DmIcons.enable.data.svg, isNot(DmIcons.disable.data.svg));
    expect(DmIcons.enableSolid.data.svg, isNot(DmIcons.disableSolid.data.svg));
  });

  test('typed organization and project marks resolve independently', () {
    const marks = {
      'gsmlg-dev': DmBrandIcons.gsmlgDev,
      'gsmlg-app': DmBrandIcons.gsmlgApp,
      'gsmlg-opt': DmBrandIcons.gsmlgOpt,
      'gsmlg-ci': DmBrandIcons.gsmlgCi,
      'gsmlg-games': DmBrandIcons.gsmlgGames,
      'gsmlg': DmBrandIcons.gsmlg,
      'samgita': DmBrandIcons.samgita,
      'gao-os': DmBrandIcons.gaoOs,
      'gaoos': DmBrandIcons.gaoos,
      'duskmoon': DmBrandIcons.duskmoon,
      'duskmoon-icons': DmBrandIcons.duskmoonIcons,
      'duskmoon-code-engine': DmBrandIcons.duskmoonCodeEngine,
      'duskmoon-visualization': DmBrandIcons.duskmoonVisualization,
    };
    for (final entry in marks.entries) {
      final id = 'brand:${entry.key}';
      expect(entry.value.id, id);
      expect(resolveDmIcon(id)?.data, same(entry.value.data));
      for (final variant in ['mark', 'small', 'mono', 'reversed']) {
        final ref = resolveDmIcon(id, variant: variant)!;
        expect(ref.data, same(entry.value.definition.variants[variant]));
        expect(ref.mirrorInRtl, isFalse);
      }
    }
    expect(resolveDmIcon('gsmlg-dev'), isNull);
    expect(resolveDmIcon('artwork:gsmlg-dev-banner'), isNull);
  });

  testWidgets('compact Samgita mark fits a 16 px navigation slot in RTL',
      (tester) async {
    const ref = DmBrandIcons.samgitaSmall;
    expect(
        resolveDmIcon('brand:samgita', variant: 'small')?.data, same(ref.data));
    expect(ref.data.svg, isNot(DmBrandIcons.samgita.data.svg));
    await tester.pumpWidget(host(
      const Center(
          child: DmBrandMark(ref, height: 16, semanticLabel: 'Samgita')),
      direction: TextDirection.rtl,
    ));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(SvgPicture)), const Size.square(16));
    expect(find.bySemanticsLabel('Samgita'), findsOneWidget);
    expect(find.byType(Transform), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('alternate designs and lettering use explicit brand references', () {
    for (final ref in const [
      DmBrandIcons.yellowDogAlternative,
      DmBrandIcons.agentNoteAlternative,
      DmBrandIcons.gaosenseAlternative,
      DmBrandIcons.fornacastAlternative,
    ]) {
      expect(ref.variant, 'alternative');
      expect(
          resolveDmIcon(ref.id, variant: 'alternative')?.data, same(ref.data));
      expect(resolveDmIcon(ref.id)?.variant, 'mark');
    }
    expect(resolveDmIcon('brand:gsmlg-dev-wordmark')?.data,
        same(DmBrandIcons.gsmlgDevWordmark.data));
    expect(resolveDmIcon('brand:gsmlg-dev-lockup', variant: 'reversed')?.data,
        same(DmBrandIcons.gsmlgDevLockupReversed.data));
    expect(resolveDmIcon('brand:gsmlg-dev-lockup', variant: 'small'), isNull);
  });

  testWidgets('brand lockup retains its aspect ratio and does not mirror',
      (tester) async {
    const ref = DmBrandIcons.duskmoonLockup;
    await tester.pumpWidget(host(
      const DmBrandMark(ref, height: 32),
      direction: TextDirection.rtl,
    ));
    await tester.pumpAndSettle();
    final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(
        svg.width, 32 * ref.definition.viewBox[2] / ref.definition.viewBox[3]);
    expect(svg.width, greaterThan(svg.height!));
    expect(svg.colorFilter, isNull);
    expect(find.byType(Transform), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('UI renderer rejects brand palette flattening', (tester) async {
    await tester.pumpWidget(host(const DmIcon(DmBrandIcons.duskmoon)));
    expect(tester.takeException(), isArgumentError);
  });
}
