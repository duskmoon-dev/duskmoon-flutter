## 2.7.0

- Release 2.7.0 (2026-12-29)

## 2.6.0

- Release 2.6.0 (2026-12-26)

## 2.5.1

- Release 2.5.1 (2026-12-17)

## 2.5.0

- Release 2.5.0 (2026-12-17)

## 2.4.0

- Release 2.4.0 (2026-11-26)

## 2.3.0

- Add message footers to chat bubbles and per-message footer builders to
  `DmChatView`.
- Extend `DmChatInput` with shared focus, Escape cancellation, custom paste
  handling, attachment removal, and an optional idle action.
- Let `DmMarkdownInput` share a focus node and render without its own border.

## 2.2.11

- Release 2.2.11 (2026-11-11)

## 2.2.10

- Release 2.2.10 (2026-11-08)

## 2.2.9

- Release 2.2.9 (2026-10-31)

## 2.2.8

- Release 2.2.8 (2026-10-28)

## 2.2.7

- Add `DmControllerView`, `DmXboxControllerView`, `DmPs5ControllerView`, and
  `DmSwitchProControllerView` with continuous stick input, external hardware
  state, optional trigger meters, and independent multi-touch controls.
  Xbox/PS5 trigger touch ramps up/down at one unit per second; Switch Pro
  trigger touch remains digital.
- Add an interactive Gamepads page to the design preview showcase.

## 2.2.6

- Let Markdown inputs render in scrolling parents using `minLines`/`maxLines`,
  including preview tabs, line numbers and optional bottom bars. Preserve
  bounded-height filling and tab swiping.
- Correct package repository and issue tracker links.

## 2.2.5

- Release 2.2.5 (2026-10-26)

## 2.2.4

- Make `DmCodeEditor` enforce dynamic read-only changes for IME input without
  removing focus, and resume editing with the current controller snapshot.
- Show the mobile software keyboard on editable editor taps and retaps after
  dismissal; read-only editor taps keep the keyboard closed.

## 2.2.3

- Show an abbreviated prompt/reply popover while a touch navigation candidate
  is active, updating it during dragging and overflow scrolling.
- Keep the current chat visible while resolving distant turns, then reveal the
  exact destination without visible overshoot or reversed scrolling.
- Keep the reached turn selected when rounding leaves an invisible preceding
  row at the viewport edge.

## 2.2.2

- Support touch drag selection in the chat navigation rail: highlight on press
  and move, then jump once on release, with cancellation and a larger hit area.
- Reveal overflowed markers while holding near an edge, preserving mouse,
  keyboard, accessibility and existing selected-turn behavior.

## 2.2.1

- Allow `DmChatView(showInput: false)` to omit its built-in composer while
  preserving message navigation, pinned scrolling and unread indicators.

## 2.2.0

- Add a compact, centered navigation rail with one tick per user message in
  `DmChatView`, enabled by default and optional with `showMessageNavigation`.
- Jump to lazy, offscreen messages by click or keyboard and preview static
  prompt/reply text on hover or focus. Adapt tick spacing to long conversations.
- Preserve chronological order and pinned/unread behavior with both scroll
  directions and in-place message appends.

## 2.1.1

- Release 2.1.1 (2026-10-19)

## 2.1.0

- Use shared Tree-sitter parsing for Markdown fenced code and the code editor.
- Automatically load bundled browser grammars, cache per-block syntax and retain
  exact source text, copy behavior, theme updates and plain-text fallbacks.
- Resolve TypeScript and C++ to their distinct editor grammars.

## 2.0.0

- Own the native math renderer and KaTeX fonts, render inline formulas, and
  update cached glyphs when text scaling changes.
- Backport three official Markdown parser fixes while retaining hosted AST types.
- Support custom inline builders returning TextSpan or WidgetSpan with the themed
  render context.
- Align declared Dart and Flutter SDK requirements with package dependencies.

## 1.12.0

- Replace the Markdown syntax highlighter with the maintained `duskmoon_highlight`
  workspace package, preserving 194 languages, aliases, and light/dark styles.

## 1.11.1

- Release 1.11.1 (2026-10-09)

## 1.11.0

- Add opt-in sidebar hide/restore controls and `DmAppBar` integration that
  composes restore beside existing leading controls in the same toolbar row.
- Support nested AppBar and SliverAppBar headers through `DmNavigationHeader`,
  preserving body state and safe-area layout.
- Preserve icon-button tooltips and accessible names in Cupertino and Fluent
  styles, including disabled controls.

## 1.10.1

- Release 1.10.1 (2026-10-09)

## 1.10.0

- Release 1.10.0 (2026-10-07)

## 1.9.2

- Release 1.9.2 (2026-10-07)

## 1.9.1

- Release 1.9.1 (2026-10-06)

## 1.9.0

- Release 1.9.0 (2026-10-05)

## 1.8.0

- Release 1.8.0 (2026-07-17)

## 1.7.1

- Release 1.7.1 (2026-07-08)

## 1.7.0

- Release 1.7.0 (2026-06-29)

## 1.6.2

- Release 1.6.2 (2026-06-18)

## 1.6.1

- Release 1.6.1 (2026-06-16)

## 1.6.0

- Release 1.6.0 (2026-04-28)

## 1.5.0

- Release 1.5.0 (2026-04-13)

## 1.4.4

- Release 1.4.4 (2026-04-13)

## 1.4.3

- Release 1.4.3 (2026-04-12)

## 1.4.2

- Release 1.4.2 (2026-04-11)

## 1.4.1

- Release 1.4.1 (2026-04-10)

## 1.4.0

- Release 1.4.0 (2026-04-08)

## 1.3.0

- Release 1.3.0 (2026-04-08)

## 1.2.3

- Release 1.2.3 (2026-04-07)

## 1.2.2

- Release 1.2.2 (2026-04-07)

## 1.2.1

- Release 1.2.1 (2026-04-07)

## 1.0.0

- First stable release

## 0.1.0

- Initial release
- 18 adaptive widgets with Material/Cupertino platform rendering
- `AdaptiveWidget` mixin and `DmPlatformOverride` infrastructure
- Scaffold: `DmScaffold`, `DmActionList`
- Buttons: `DmButton`, `DmIconButton`, `DmFab`
- Inputs: `DmTextField`, `DmCheckbox`, `DmSwitch`, `DmSlider`
- Layout: `DmCard`, `DmDivider`
- Navigation: `DmAppBar`, `DmBottomNav`, `DmTabBar`, `DmDrawer`
- Data Display: `DmBadge`, `DmChip`, `DmAvatar`
