# Design and review a reusable component

Use this when a new control, a product-specific composition or a component review is requested. For an ordinary screen, compose existing controls first.

## Decide what belongs in the component

1. Find an analogous control in the installed package or the repository showcase. Check the public export, constructor, disabled behavior, actual renderers and tests. A platform override alone cannot create an unsupported renderer.
2. Describe the user's action, visible feedback and owner of each value. For example, a retry control receives a nullable `VoidCallback` from the page. The page owns the failed request, the draft, and the transition back to editing.
3. Keep domain data, persistence and navigation in the host. A reusable control should accept typed values, callbacks and content slots. Give it a stable accessible name, an explicit disabled state and a focus target. Let long labels wrap. Keep ephemeral hover, focus or animation state local.
4. If the design needs new platform renderers, use `AdaptiveWidget` on a `StatelessWidget` and switch on `resolveStyle(context)`, or call `resolvePlatformStyle(context, widgetOverride: platformOverride)`. Preserve keyboard, pointer, focus, semantics and value behavior across renderers. Prefer composing already-adaptive children when possible.
5. Include contrast, spacing, motion, direction and error recovery in the design review. For each issue give a reproducible condition, the user-visible result, the smallest correction and a check that would catch a regression.

## Example test for an action

Put this in a Flutter test file in an app with `duskmoon_ui` and `flutter_test`. For a real feature, pump the component under review and use the same action and disabled checks. Find public behavior by label so the test survives a platform renderer change.

```dart
import 'package:duskmoon_ui/duskmoon_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final style in DmPlatformStyle.values) {
    testWidgets('Retry accepts one press while idle on $style', (tester) async {
      var attempts = 0;
      Widget host({required bool busy}) {
        return DuskmoonApp(
          platformStyle: style,
          child: MaterialApp(
            theme: DmThemeData.sunshine(),
            darkTheme: DmThemeData.moonlight(),
            themeMode: ThemeMode.dark,
            localizationsDelegates: dmFluentLocalizationsDelegates,
            home: Scaffold(
              body: Center(
                child: DmButton(
                  onPressed: busy ? null : () => attempts++,
                  child: const Text('Retry save'),
                ),
              ),
            ),
          ),
        );
      }

      await tester.pumpWidget(host(busy: false));
      await tester.tap(find.text('Retry save'));
      await tester.pumpAndSettle();
      expect(attempts, 1);

      await tester.pumpWidget(host(busy: true));
      await tester.tap(find.text('Retry save'));
      await tester.pumpAndSettle();
      expect(attempts, 1);
    });
  }
}
```

Also exercise the real busy transition, cancellation, keyboard activation, accessible name and a long translation at large text scale. A forced style covers a renderer. Verify native behaviors such as the software keyboard, system navigation and display changes on the relevant target when they matter.

## When contributing to this repository

- Keep an app-specific composition in the app. For library work, put theme values and platform resolution in `duskmoon_theme`, general controls in `duskmoon_widgets`, and domain features in their focused packages. Check the dependency direction before adding imports. The lower-level packages should not import the umbrella.
- Follow the existing public API conventions. Public UI controls usually start with `Dm`. Preserve existing names such as `SettingsTile` and subclassable `FormBloc`. Export a new control through its public library. Avoid editing generated Dart files.
- Change shared tokens at their design source and use `melos run codegen` for theme tokens only when that work is requested. Icon generation has a separate source, license and pinned verification process in `packages/duskmoon_icons`.
- Run focused widget tests in the affected package, then the applicable workspace checks. For a visual change, compare representative frames at both widths and brightness levels. Record which checks ran and which states remain unverified.
