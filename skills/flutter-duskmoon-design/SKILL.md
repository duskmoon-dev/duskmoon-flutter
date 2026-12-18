---
name: flutter-duskmoon-design
description: Design or review screens and reusable components for DuskMoon Flutter apps (页面设计、布局、视觉层级、交互、设计评审). Use for DuskMoon component choices, responsive layouts, light/dark palettes, platform adaptation, accessible states, or turning a brief or screenshot into a Flutter UI plan. Pair with flutter-duskmoon for implementation and exact package APIs.
---

# Design a DuskMoon experience

Use the product's content and the current Flutter catalog. The examples target DuskMoon 2.5.1. Check the installed version and existing screen conventions before proposing a new pattern.

## Start from the task

1. **Identify the decision.** What is the user trying to find, change or confirm? Write one sentence naming the object, the main action and what changes when it succeeds. Identify any destructive consequences.
2. **Inspect the host.** Find the existing app shell, routes, theme pair, target platforms, supported languages and real data shapes. For a screenshot, preserve its reading order, proportions, information density and important states. Separate observed constraints from assumptions.
3. **Sketch the smallest useful view.** Put the title, current object, main content and next action in reading order. Decide what can move behind a detail route, tab or overflow menu. Then show what a wider view keeps visible at once.
4. **Map each region to a real widget.** Use the tables below. When exact signatures matter, consult `flutter-duskmoon` if available or check the resolved public exports. In this repository use `example/design_preview` for precedents and `packages/<package>/test` for behavior.
5. **Follow the user's requested output.** For a design brief, describe layout, components, states and acceptance checks. For implementation, wire the interactions and test them. For review, lead with concrete user impact, location, reproduction and a minimal fix. Keep design-only and review-only work read-only.

Read [screen patterns](screen-patterns.md) for list/detail, settings, forms, charts, chat and editors. Use [component design and testing](component-design.md) when extending the library or checking a reusable control.

## Choose components by intent

| User intent | Compose | Design decision |
| --- | --- | --- |
| Move between destinations | `DmScaffold` for a shell, `DmAppBar` for page context | Keep a stable selected destination. Use the host's existing shell for inner pages. |
| Switch views of one object | `DmTabBar` and `DmTab` | Preserve the object and draft when the tab changes. |
| Complete the main task | `DmButton` with a verb as its `child` | Use `filled` for the main action, `tonal` or `outlined` for alternatives and `text` for low emphasis. A `DmFab` works for a persistent create action when it stays clear of content. |
| Act on the current row | `DmIconButton` with `tooltip`, or `DmActionList` | Keep frequent actions visible. Use `DmActionSize.small` for overflow when width is tight. |
| Read and scan | `DmAvatar` for identity, `DmBadge` for counts, `DmChip` for selection, `DmDivider` for boundaries | Align related labels and values. Reserve `DmCard` for a meaningful group with its own context. |
| Change a setting | `SettingsList`, `SettingsSection`, `SettingsTile` | A switch takes effect immediately. Show persistence failure and restore the saved value. |
| Edit a draft | `DmTextField`, `DmDropdown`, `DmCheckbox`, `DmSlider` or field BLoC builders | Use a visible label and local validation. Give a group of related edits one submit action. |
| Resolve a problem | Inline explanation and `DmButton`, `showDmDialog` for a consequential choice, `showDmUndoSnackbar` for a reversible action | Keep recovery close to the affected content. Make dismissing a confirmation safe. |

If the catalog lacks a dedicated primitive, name the actual composition. A loading row can use Flutter's `CircularProgressIndicator` with explanatory text. A data table can use `DataTable`. A persistent notice can be a themed surface with text and an action. Verify symbols before adding any `Dm` prefix.

## Design the layout at two sizes first

Work in logical pixels. Distinguish a window breakpoint from the space left after navigation, safe areas and surrounding panes. `Breakpoints` reads the window's `MediaQuery`. Use `LayoutBuilder` for the actual width of a nested region.

| Window width | Standard `DmScaffold` behavior | What to do with the content |
| --- | --- | --- |
| Below 600 | Bottom bar by default | Show one task. Open detail on demand. Wrap or stack long labels and actions. |
| 600 to below 840 | Compact rail | Keep a single readable column if a second one would squeeze form fields or text. |
| 840 to below 1200 | Extended rail | Consider list/detail if both panes fit. Keep a clear selected row and empty-detail prompt. |
| 1200 to below 1600, then 1600+ | Extended rail with larger body slots | Use surplus width for comparison, a preview or useful supporting context. Constrain reading width. |

These are defaults for a regular single window. Custom breakpoints, drawer mode and foldables change the result. Gate `secondaryBody` explicitly on narrow screens. In a multi-display design, keep navigation reachable while a companion connects or disconnects.

Use the scaffold's compact margin of 16 and medium-and-up margin of 24 as starting points. Align headers, filters and content to the same edge. Use smaller gaps within a group than between sections. A 4-unit rhythm with 8 between related items and 16 or 24 between sections is a useful starting layout, adjustable to the host. Avoid adding a second outer gutter when a list already supplies one.

## Use the theme to show hierarchy

Configure `MaterialApp` or `MaterialApp.router` with `DmThemeData.sunshine()` and `DmThemeData.moonlight()`, or the Forest/Ocean pair. Respect `ThemeMode`. `DuskmoonApp` optionally supplies the platform style through `platformStyle` and `child`. A `DmTheme` is a data object. Inside a widget start at `Theme.of(context)`.

| Purpose | Background | Foreground or detail |
| --- | --- | --- |
| Page and app bar | `colorScheme.surface` | `onSurface` for content, `onSurfaceVariant` for supporting text |
| Group or rail | `surfaceContainerLow` | `onSurface`, with `outlineVariant` for a divider when needed |
| Selected destination or choice | `secondaryContainer` | `onSecondaryContainer` and a visible selection cue |
| Prominent action | `primary` | `onPrimary` |
| Recoverable error | `errorContainer` | `onErrorContainer`, with a reason and next step |
| Informational, successful or warning state | `infoContainer`, `successContainer` or `warningContainer` on the color extension | Pair with `onInfoContainer`, `onSuccessContainer` or `onWarningContainer` respectively |

Obtain the extension with `theme.extension<DmColorExtension>()`. If absent, use a complete `ColorScheme` pair, such as `secondaryContainer` and `onSecondaryContainer`. Preserve meaning through text or shape as well as color. Verify contrast with actual content in both brightness modes.

- Use `textTheme.titleLarge` for a page heading, `titleMedium` for a section, `bodyLarge` or `bodyMedium` for content and `labelLarge` for actions. Reserve a larger display style for a single focal value with units and comparison context.
- Prefer component defaults. The supplied Material theme uses radius 12 for cards, radius 8 and `surfaceContainerHighest` for filled input decoration, and lower card elevation in dark mode. Other renderers have their own shapes. Separate groups with space and alignment before adding borders or shadows.
- Respect platform-style resolution where supported. A widget's `platformOverride` wins over `DmPlatformOverride`, then `DuskmoonApp`, then the theme platform. iOS/macOS default to Cupertino, Windows to Fluent, others to Material. Keep task order, labels and accessible behavior consistent across styles.
- Distinguish icons from actions. The button owns the accessible name. Use `DmIconRoles.navigationBack` for a logical direction and a fixed arrow for a physical direction. Under the [2.5.1 artwork policy](https://github.com/duskmoon-dev/duskmoon-flutter/blob/v2.5.1/packages/duskmoon_icons/ASSET_POLICY.md), UI icons use CC BY-NC-ND 4.0. Brand marks, wordmarks and lockups require separate clearance. Check intended use, attribution and composite defaults before selecting assets.

## Design transitions and acceptance checks

| Situation | What remains visible | Next step |
| --- | --- | --- |
| First load | Page identity, stable layout and a labeled progress indicator | Explain a long wait or provide cancellation where supported. |
| No data yet | What belongs here and why the list is empty | Offer the first useful action. For zero search results show the active filter and a reset. |
| Refresh or submit | Existing content or draft and a clear busy label | Guard duplicate requests. Keep unrelated actions available. |
| Validation or request failure | User input and the failed object's identity | Explain the fix inline. Focus the first invalid field or provide a scoped retry. |
| Success, cancel or undo | The resulting selection, count or saved value | Restore focus to a meaningful target. Offer undo only if reversal works. |

Test the actions using touch and keyboard. Check focus order and visible focus, accessible names and state, directional padding, long translations, RTL, text scaling and the on-screen keyboard. Aim for generous hit areas such as 48×48 logical pixels around compact glyphs. Respect reduced motion. Check resizing across the relevant breakpoint in both directions. Report which views, styles and transitions were actually exercised.
