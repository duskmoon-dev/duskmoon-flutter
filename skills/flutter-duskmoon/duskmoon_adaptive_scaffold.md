# Adaptive navigation and panes

Use a Flutter `Scaffold` for one page in an existing shell. Choose `DmScaffold` from `duskmoon_widgets` or `duskmoon_ui` for two or more destinations. The wrapper also exposes the lower-level library. For direct use declare `duskmoon_adaptive_scaffold` and import `package:duskmoon_adaptive_scaffold/duskmoon_adaptive_scaffold.dart`.

## Choose layout by available width

The standard breakpoints are in logical pixels. `Breakpoint.isActive(context)` reads `MediaQuery` and honors any platform restriction via `Theme.of(context).platform`. Inside a constrained pane, use `LayoutBuilder` to measure that pane.

| Width | Breakpoint | Default navigation in `DmScaffold` | Body override |
| --- | --- | --- | --- |
| Below 600 | `small` | Bottom bar | `smallBody` |
| 600 to below 840 | `medium` | Compact rail | `body` |
| 840 to below 1200 | `mediumLarge` | Extended rail | `mediumLargeBody` |
| 1200 to below 1600 | `large` | Extended rail | `largeBody` |
| 1600 and above | `extraLarge` | Extended rail | `extraLargeBody` |

`body` and `secondaryBody` are also the fallback builders. A missing override can therefore leave a second pane visible on a phone. Gate the secondary builder on available width, or suppress it for a specific breakpoint with `smallSecondaryBody: DmAdaptiveScaffold.emptyBuilder`.

## Keep destination and item selection separate

Place this page below an existing `MaterialApp`. Supply a map keyed by stable document IDs and the settings page content. On a phone, opening a document replaces the list. Both the header button and system Back return to the list. Widening the same window shows the selected document beside the list. Keep any editable draft above the changing slots as well.

```dart
import 'package:duskmoon_ui/duskmoon_ui.dart';
import 'package:flutter/material.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage(
      {super.key, required this.documents, required this.settings});

  final Map<String, ({String title, String body})> documents;
  final Widget settings;

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  int destination = 0;
  String? selectedId;

  void showList() => setState(() => selectedId = null);

  @override
  Widget build(BuildContext context) {
    final inLibrary = destination == 0;
    final split = inLibrary &&
        widget.documents.isNotEmpty &&
        Breakpoints.mediumLargeAndUp.isActive(context);
    final document = widget.documents[selectedId];
    final detailOnly = inLibrary && !split && document != null;

    Widget detail(BuildContext context) => document == null
        ? const Center(child: Text('Choose a document'))
        : DmMarkdown(
            key: ValueKey(selectedId),
            data: document.body,
            padding: const EdgeInsets.all(16),
          );

    return PopScope<Object?>(
      canPop: !detailOnly,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && detailOnly) showList();
      },
      child: DmScaffold(
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.book_outlined), label: 'Library'),
          NavigationDestination(
              icon: Icon(Icons.settings_outlined), label: 'Settings'),
        ],
        selectedIndex: destination,
        onSelectedIndexChange: (index) => setState(() => destination = index),
        appBarBreakpoint: Breakpoints.standard,
        appBar: DmAppBar(
          title: Text(inLibrary ? 'Library' : 'Settings'),
          leading: detailOnly ? BackButton(onPressed: showList) : null,
        ),
        body: (context) {
          if (!inLibrary) return widget.settings;
          if (detailOnly) return detail(context);
          if (widget.documents.isEmpty) {
            return const Center(child: Text('No documents yet'));
          }
          return ListView(
            key: const PageStorageKey('library'),
            children: [
              for (final entry in widget.documents.entries)
                ListTile(
                  title: Text(entry.value.title),
                  selected: entry.key == selectedId,
                  onTap: () => setState(() => selectedId = entry.key),
                ),
            ],
          );
        },
        secondaryBody: split ? detail : null,
        bodyRatio: split ? 0.4 : null,
      ),
    );
  }
}
```

Here 840 is a design choice. Check that the list, rail and detail fit with localized text. Use a wider breakpoint if needed. Use Flutter `NavigationDestination` here. Standalone `DmBottomNav` takes `DmNavDestination` and `onDestinationSelected`. If the app already routes to detail, let the router own Back and reconcile the visible route on resize.

In widget tests, set `tester.view.devicePixelRatio = 1` and vary `tester.view.physicalSize`. Register `resetDevicePixelRatio` and `resetPhysicalSize` with `addTearDown`. Check `MediaQuery.sizeOf(context).width` after pumping, including 839 → 840 → 839. Verify that detail appears once and the selection survives.

## Avoid shell surprises

- `DmScaffold` uses `smallBp`, `mediumBp`, `drawerBp` and defaults to `useDrawer: false` with zero transition duration. `DmAdaptiveScaffold` uses `smallBreakpoint`, `mediumBreakpoint`, `drawerBreakpoint` and defaults to `useDrawer: true` with a one-second transition. Drawer mode also requires a matching breakpoint, normally `Breakpoints.smallDesktop`.
- The scaffold shows its app bar in drawer mode or when `appBarBreakpoint` matches. Set `Breakpoints.standard` when it should always be present.
- To hide all navigation, own `navigationVisible`, enable `showNavigationToggle` and update state in `onNavigationVisibleChange`. Keep a way back. If `navigationRestoreInHeader: true` removes the floating restore control, provide a visible `DmAppBar(restoreNavigation: true)` or compose `DmNavigationHeader` in a custom header.
- To collapse only the rail, use `showCollapseToggle` and optionally control `isExtendedOverride` via `onExtendedChange`. Check the [artwork and icon slots](duskmoon_icons.md).
- For a custom shell use `AdaptiveLayout` with `SlotLayout(config: …)`. Map `Breakpoints.standard` and more specific breakpoints to `SlotLayout.from(key: …, builder: …)`. Use stable keys and size panes with `bodyRatio` and `bodyOrientation`. Test resizing in both directions and check focus after a slot disappears.

## Foldables and companion displays

`DuoScreenPolicy.splitBody` is the default. Separating hinges and occluding folds keep content clear of the obstruction. A non-occluding fold can be spanned when no second body is active. Use `DuoScreen.hingeOf(context)` when custom placement needs the separating bounds.

For `DuoScreenPolicy.navigationOnSecondary`, stay on `DuoScreenRole.single` until the companion is connected. Use `primary` for the main body and `secondary` for navigation plus secondary content. Return to `single` on disconnect. Hidden slots may be disposed. Store shared state outside them. Use roles instead of the deprecated `displayId` and test disconnect, hinge layout and RTL in the target environment.
