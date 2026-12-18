# Choose and wire a chart

Use `package:duskmoon_visualization/duskmoon_visualization.dart` or the umbrella. Start with the user's comparison, units, missing-data rule and required interaction. Keep an existing simple chart when its model is sufficient.

| Question | Entry point | Data contract |
| --- | --- | --- |
| How did a metric change? | `DmVizLineChart.series` | Ordered `DmVizSeries` of `DmVizDatum`. Lines are straight by default and `null` leaves a gap. Enable markers for sparse samples. |
| How do categories compare? | `DmVizBarChart.series` | Category IDs for x, optional `DmVizCategory` labels and `orientation`. Use horizontal bars for long labels. |
| Are two variables related? | `DmVizScatterChart.series` | Numeric coordinates and stable IDs. Use `DmVizMarker` to differentiate points. |
| Where is a matrix dense or empty? | `DmVizHeatmap.cells` | Ordered `rows` and `columns` plus `DmVizHeatmapDatum` entries with `rowId`, `columnId` and nullable `value`. Value labels are opt-in. |
| Which nodes are connected? | `DmVizNetworkGraph.fixed` | `nodes` with IDs and x/y positions, `edges` with stable IDs and matching source/target IDs. Write moved positions back to the model. |
| Where are the features? | `DmVizMapChart.mercator` | Local `GeoJsonFeatureCollection` with identified Polygon, MultiPolygon or Point features. Keep latitude within ±85° and avoid antimeridian crossings. |

## Use stable IDs and a meaningful axis

This example reports the selected targets to the parent. Rebuild with the returned selection to keep the highlighted marks and any detail pane synchronized.

```dart
import 'package:duskmoon_visualization/duskmoon_visualization.dart';
import 'package:flutter/material.dart';

Widget latencyChart({
  required List<DmVizTarget> selected,
  required ValueChanged<List<DmVizTarget>> onSelection,
}) =>
    DmVizLineChart.series(
      height: 300,
      xAxis: const DmVizAxis.category(),
      yAxis: const DmVizAxis.numeric(unit: 'ms'),
      options: const DmVizOptions(
        title: 'Request latency',
        summary:
            'Tuesday has no sample. Latency increased from Wednesday to Thursday.',
      ),
      marker: const DmVizMarker(visible: true),
      series: const [
        DmVizSeries(
          id: 'latency',
          name: 'Median latency',
          data: [
            DmVizDatum(id: 'mon', x: 'Mon', y: 15),
            DmVizDatum(id: 'tue', x: 'Tue', y: null),
            DmVizDatum(id: 'wed', x: 'Wed', y: 17),
            DmVizDatum(id: 'thu', x: 'Thu', y: 19),
          ],
        ),
      ],
      interaction: DmVizInteraction(
        selection: selected,
        onEvent: (event) {
          if (event is DmVizSelectionEvent) onSelection(event.ids);
        },
      ),
    );
```

Use IDs that survive sorting, filtering and translation. For example `DmVizTarget.datum('latency', 'wed')` identifies the Wednesday sample in this fixture. In real multi-week data use an unambiguous ID such as the sample date. Choose `DmVizAxis.time` for timestamps and `DmVizFormat` with a time zone for display. Keep zero and missing values distinct. Derive the summary from current data.

## Decide who owns the interaction

- For local selection, omit `selection` and optionally set `defaultSelection`. Supplying `selection`, `hiddenSeriesIds` or `viewport` makes the corresponding state controlled. Handle `DmVizSelectionEvent`, `DmVizVisibilityEvent` and `DmVizViewportEvent` and feed changes back into the next build.
- For a linked view, distinguish inspection via `DmVizTooltipEvent` from committed selection. Use `DmVizBrushEvent.range` for an interval, `DmVizNodeMoveEvent.position` to update a dragged node, and the target ID for a selected map feature.
- Let the chart inherit the host theme or derive a palette via `DmChartPalette.fromTheme(Theme.of(context))`. Use `DmVizOptions` for title, description, summary and loading. Check a narrow parent, long labels, no data and dark mode.
- Test keyboard and touch access. Focus the plot, use arrows to inspect and Enter or Space to select. Check **Show chart data** for a text alternative. For numeric or time lines test Shift+Left/Right brushing if enabled. For interactive scenes check pan, zoom and reset.

## Preserve existing charts

The simple line, bar and scatter constructors still take `data` with `DmVizPoint` and a non-null y. `DmVizHeatmap` uses `DmVizHeatmapCell` and integer dimensions. The original network constructor uses `links`, while `.fixed` takes `edges`. Keep `DmVizMapChart(geoJson: …, projection: …)` for custom projections.

The opt-in `package:duskmoon_visualization/duskmoon_visualization_compat.dart` exposes a wider legacy surface. Use it only for an actual migration need. In this repository compare `docs/visualization-migration.md` and the shared chart fixtures in `example/design_preview`.
