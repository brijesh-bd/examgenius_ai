import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../practice_test/domain/question_visual.dart';
import '../../../practice_test/presentation/widgets/question_visual_renderer.dart';
import '../../domain/note_visual.dart';
import 'diagram_layout.dart';
import 'note_blocks.dart';

/// One figure of a note section (schema v2): frame with the figure label,
/// the drawing, then caption and explanation. Every kind has its own
/// renderer; broken or unknown data shows a short notice instead.
class NoteVisualView extends StatelessWidget {
  const NoteVisualView(this.visual, {super.key});
  final NoteVisual visual;

  @override
  Widget build(BuildContext context) {
    final v = visual;
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (icon, body) = switch (v) {
      NoteNodeDiagram(isFlowchart: true) => (
        Icons.account_tree_outlined,
        NoteFlowchartRenderer(v),
      ),
      NoteNodeDiagram() => (Icons.hub_outlined, NoteDiagramRenderer(v)),
      NoteChartVisual() => (Icons.bar_chart_rounded, NoteChartRenderer(v)),
      NoteXYGraph() => (Icons.show_chart_rounded, NoteGraphRenderer(v)),
      NoteTableVisual() => (Icons.table_chart_outlined, NoteTableRenderer(v)),
      NoteFormulaVisual() => (Icons.functions_rounded, NoteFormulaRenderer(v)),
      NoteVisualInvalid() => (Icons.broken_image_outlined, const SizedBox()),
    };
    if (v is NoteVisualInvalid) {
      return Padding(
        key: const ValueKey('note-visual-invalid'),
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: NoteBox(
          color: theme.colorScheme.outline,
          child: Row(
            children: [
              Icon(icon, color: theme.colorScheme.outline),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  v.title.isEmpty
                      ? l10n.noteFigureUnavailable
                      : '${v.title} — ${l10n.noteFigureUnavailable}',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      );
    }
    const c = AppColors.previousYear;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: NoteBox(
        color: c,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: c, size: 20),
                const SizedBox(width: AppSpacing.xs),
                Expanded(child: NoteSubheading(v.title)),
              ],
            ),
            if (v is NoteChartVisual && v.illustrative)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Text(
                  l10n.noteIllustrativeData,
                  key: const ValueKey('note-illustrative'),
                  style: theme.textTheme.labelSmall?.copyWith(color: c),
                ),
              ),
            const SizedBox(height: AppSpacing.xs),
            body,
            if (v.caption.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                v.caption,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (v.explanation.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              NoteText(v.explanation),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Diagrams and flowcharts ─────────────────────────────────────────────────

class NoteDiagramRenderer extends StatelessWidget {
  const NoteDiagramRenderer(this.diagram, {super.key});
  final NoteNodeDiagram diagram;

  @override
  Widget build(BuildContext context) =>
      _NodeDiagram(diagram, key: const ValueKey('note-diagram'));
}

class NoteFlowchartRenderer extends StatelessWidget {
  const NoteFlowchartRenderer(this.flowchart, {super.key});
  final NoteNodeDiagram flowchart;

  @override
  Widget build(BuildContext context) =>
      _NodeDiagram(flowchart, key: const ValueKey('note-flowchart'));
}

/// Maximum text width inside one box (phones: two boxes side by side fit).
const double _kNodeText = 140;

class _NodeDiagram extends StatelessWidget {
  const _NodeDiagram(this.d, {super.key});
  final NoteNodeDiagram d;

  /// Box size from the measured label + description (never clipped).
  static Size measure(
    DiagramNode n,
    TextScaler scaler,
    TextStyle label,
    TextStyle desc,
  ) {
    TextPainter tp(String s, TextStyle st) => TextPainter(
      text: TextSpan(text: s, style: st),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      textScaler: scaler,
    )..layout(maxWidth: _kNodeText);
    final a = tp(n.label, label);
    final b = n.description.isEmpty ? null : tp(n.description, desc);
    // +4: rounding safety so measured text never wraps differently when drawn.
    final w = math.max(a.width, b?.width ?? 0) + 24;
    final h = a.height + (b == null ? 0 : b.height + 2) + 16;
    return switch (n.shape) {
      // A diamond's usable area is about half its box.
      NodeShape.diamond => Size(math.max(w * 1.5, 96), h * 1.7),
      NodeShape.circle => Size.square(math.max(math.max(w, h) * 1.2, 56)),
      NodeShape.parallelogram => Size(w + 28, h),
      NodeShape.cylinder => Size(w, h + 18),
      _ => Size(math.max(w, 72), math.max(h, 40)),
    };
  }

  DiagramLayout _layout(BuildContext context, {required bool leftToRight}) {
    final scaler = MediaQuery.textScalerOf(context);
    return DiagramLayout.compute(
      ids: [for (final n in d.nodes) n.id],
      sizes: {
        for (final n in d.nodes)
          n.id: measure(n, scaler, labelStyle(context), descStyle(context)),
      },
      edges: [for (final e in d.edges) (e.from, e.to)],
      leftToRight: leftToRight,
      groupOf: {for (final n in d.nodes) n.id: n.group},
    );
  }

  /// Measured and drawn with the SAME merged style (the Text widget merges
  /// the inherited DefaultTextStyle; measuring without it under-sizes boxes).
  static TextStyle labelStyle(BuildContext context) =>
      DefaultTextStyle.of(context).style
          .merge(AppTextStyles.labelBold.copyWith(fontSize: AppFontSizes.sm));
  static TextStyle descStyle(BuildContext context) =>
      DefaultTextStyle.of(context).style
          .merge(AppTextStyles.caption.copyWith(fontSize: AppFontSizes.xs));

  /// "New → Ready (Admitted); …" for screen readers.
  String _summary() {
    final label = {for (final n in d.nodes) n.id: n.label};
    return '${d.title}. ${d.edges.map((e) => '${label[e.from]} ${e.direction == EdgeDirection.both ? '↔' : '→'} ${label[e.to]}${e.label.isEmpty ? '' : ' (${e.label})'}').join('; ')}';
  }

  Widget _canvas(BuildContext context, DiagramLayout layout) {
    final scheme = Theme.of(context).colorScheme;
    final byId = {for (final n in d.nodes) n.id: n};
    return SizedBox(
      width: layout.size.width,
      height: layout.size.height,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _EdgePainter(
                layout: layout,
                diagram: d,
                line: scheme.onSurfaceVariant,
                labelBg: scheme.surface,
                labelStyle: AppTextStyles.caption.copyWith(
                  fontSize: AppFontSizes.xs,
                  fontWeight: AppFontWeights.semiBold,
                  color: scheme.onSurface,
                ),
                groupColor: scheme.primary,
                groupLabelStyle: AppTextStyles.caption.copyWith(
                  fontSize: AppFontSizes.xs,
                  fontWeight: AppFontWeights.bold,
                  color: scheme.primary,
                ),
                textScaler: MediaQuery.textScalerOf(context),
              ),
            ),
          ),
          for (final MapEntry(key: id, value: r) in layout.rects.entries)
            Positioned.fromRect(
              rect: r,
              child: _NodeBox(byId[id]!, flow: d.isFlowchart),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      container: true,
      label: _summary(),
      child: LayoutBuilder(
        builder: (context, c) {
          var layout = _layout(context, leftToRight: d.leftToRight);
          // A left-to-right pipeline wider than a phone reads better top to
          // bottom: switch when that fits (relationships are unchanged).
          if (d.leftToRight && layout.size.width > c.maxWidth) {
            final down = _layout(context, leftToRight: false);
            if (down.size.width < layout.size.width) layout = down;
          }
          final fits = layout.size.width <= c.maxWidth;
          final canvas = _canvas(context, layout);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Wider than the screen: scroll sideways inside the figure.
              if (fits)
                Center(child: canvas)
              else
                SingleChildScrollView(
                  key: const ValueKey('note-diagram-scroll'),
                  scrollDirection: Axis.horizontal,
                  child: canvas,
                ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  key: const ValueKey('note-diagram-zoom'),
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (dc) => Dialog.fullscreen(
                      child: Scaffold(
                        appBar: AppBar(title: Text(d.title)),
                        body: InteractiveViewer(
                          constrained: false,
                          minScale: 0.4,
                          maxScale: 4,
                          boundaryMargin: const EdgeInsets.all(80),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: _canvas(dc, layout),
                          ),
                        ),
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.zoom_out_map_rounded, size: 18),
                  label: Text(l10n.noteFigureZoom),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NodeBox extends StatelessWidget {
  const _NodeBox(this.node, {required this.flow});
  final DiagramNode node;
  final bool flow;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (fill, ink) = switch (node.role) {
      'start' ||
      'end' => (scheme.tertiaryContainer, scheme.onTertiaryContainer),
      'decision' => (scheme.secondaryContainer, scheme.onSecondaryContainer),
      'io' => (scheme.primaryContainer, scheme.onPrimaryContainer),
      _ => (scheme.surfaceContainerHigh, scheme.onSurface),
    };
    return Semantics(
      label: node.description.isEmpty
          ? node.label
          : '${node.label}: ${node.description}',
      child: CustomPaint(
        key: ValueKey('note-node-${node.id}'),
        painter: _ShapePainter(
          node.shape,
          fill,
          flow ? scheme.outline : scheme.primary,
        ),
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: node.shape == NodeShape.parallelogram ? 22 : 10,
              vertical: node.shape == NodeShape.cylinder ? 14 : 6,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _kNodeText),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    node.label,
                    textAlign: TextAlign.center,
                    style: _NodeDiagram.labelStyle(context)
                        .copyWith(color: ink),
                  ),
                  if (node.description.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        node.description,
                        textAlign: TextAlign.center,
                        style: _NodeDiagram.descStyle(context)
                            .copyWith(color: ink),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShapePainter extends CustomPainter {
  _ShapePainter(this.shape, this.fill, this.border);
  final NodeShape shape;
  final Color fill;
  final Color border;

  static Path path(NodeShape shape, Rect r) {
    switch (shape) {
      case NodeShape.rectangle:
        return Path()..addRect(r);
      case NodeShape.roundedRectangle:
        return Path()
          ..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)));
      case NodeShape.stadium:
        return Path()
          ..addRRect(RRect.fromRectAndRadius(r, Radius.circular(r.height / 2)));
      case NodeShape.circle:
        return Path()..addOval(r);
      case NodeShape.diamond:
        return Path()
          ..moveTo(r.center.dx, r.top)
          ..lineTo(r.right, r.center.dy)
          ..lineTo(r.center.dx, r.bottom)
          ..lineTo(r.left, r.center.dy)
          ..close();
      case NodeShape.parallelogram:
        const k = 14.0;
        return Path()
          ..moveTo(r.left + k, r.top)
          ..lineTo(r.right, r.top)
          ..lineTo(r.right - k, r.bottom)
          ..lineTo(r.left, r.bottom)
          ..close();
      case NodeShape.cylinder:
        const e = 9.0;
        return Path()
          ..moveTo(r.left, r.top + e)
          ..arcToPoint(
            Offset(r.right, r.top + e),
            radius: Radius.elliptical(r.width / 2, e),
          )
          ..lineTo(r.right, r.bottom - e)
          ..arcToPoint(
            Offset(r.left, r.bottom - e),
            radius: Radius.elliptical(r.width / 2, e),
          )
          ..close();
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(1);
    final p = path(shape, r);
    canvas.drawPath(p, Paint()..color = fill);
    canvas.drawPath(
      p,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    if (shape == NodeShape.cylinder) {
      // Inner rim of the top ellipse.
      canvas.drawArc(
        Rect.fromLTWH(r.left, r.top, r.width, 18),
        0,
        math.pi,
        false,
        Paint()
          ..color = border
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(_ShapePainter old) =>
      old.shape != shape || old.fill != fill || old.border != border;
}

/// Point on the edge of [shape] in [r] towards [toward] (arrows touch the shape).
Offset boundaryPoint(Rect r, NodeShape shape, Offset toward) {
  final c = r.center;
  final d = toward - c;
  if (d.distanceSquared < 0.01) return c;
  final w = r.width / 2;
  final h = r.height / 2;
  final t = switch (shape) {
    NodeShape.diamond => 1 / (d.dx.abs() / w + d.dy.abs() / h),
    NodeShape.circle =>
      1 / math.sqrt(math.pow(d.dx / w, 2) + math.pow(d.dy / h, 2)),
    _ => math.min(
      d.dx == 0 ? double.infinity : w / d.dx.abs(),
      d.dy == 0 ? double.infinity : h / d.dy.abs(),
    ),
  };
  return c + d * t;
}

class _EdgePainter extends CustomPainter {
  _EdgePainter({
    required this.layout,
    required this.diagram,
    required this.line,
    required this.labelBg,
    required this.labelStyle,
    required this.groupColor,
    required this.groupLabelStyle,
    required this.textScaler,
  });

  final DiagramLayout layout;
  final NoteNodeDiagram diagram;
  final Color line;
  final Color labelBg;
  final TextStyle labelStyle;
  final Color groupColor;
  final TextStyle groupLabelStyle;
  final TextScaler textScaler;

  void _arrow(Canvas canvas, Offset tip, Offset from, Paint p) {
    final dir = tip - from;
    if (dir.distance == 0) return;
    final u = dir / dir.distance;
    final n = Offset(-u.dy, u.dx);
    const len = 10.0;
    const half = 5.0;
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(
        tip.dx - u.dx * len + n.dx * half,
        tip.dy - u.dy * len + n.dy * half,
      )
      ..lineTo(
        tip.dx - u.dx * len - n.dx * half,
        tip.dy - u.dy * len - n.dy * half,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = p.color);
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Groups (layers / subsystems) behind everything.
    for (final MapEntry(key: g, value: r) in layout.groupRects.entries) {
      final rr = RRect.fromRectAndRadius(r, const Radius.circular(12));
      canvas.drawRRect(rr, Paint()..color = groupColor.withValues(alpha: 0.06));
      canvas.drawRRect(
        rr,
        Paint()
          ..color = groupColor.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke,
      );
      final tp = TextPainter(
        text: TextSpan(text: diagram.groups[g] ?? g, style: groupLabelStyle),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
        textScaler: textScaler,
      )..layout(maxWidth: r.width - 12);
      tp.paint(canvas, r.topLeft + const Offset(8, 3));
    }

    final shapes = {for (final n in diagram.nodes) n.id: n.shape};
    final paint = Paint()
      ..color = line
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    for (final route in layout.routes) {
      final e = diagram.edges[route.index];
      final curved = route.curved;
      final c1 = route.c1;
      final c2 = route.c2;
      final start = boundaryPoint(
        route.from,
        shapes[e.from]!,
        curved ? c1 : route.to.center,
      );
      final end = boundaryPoint(
        route.to,
        shapes[e.to]!,
        curved ? c2 : route.from.center,
      );
      final mid = curved
          ? _cubicAt(start, c1, c2, end, route.labelT)
          : (start + end) / 2;
      if (curved) {
        canvas.drawPath(
          Path()
            ..moveTo(start.dx, start.dy)
            ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy),
          paint,
        );
      } else {
        canvas.drawLine(start, end, paint);
      }
      if (e.direction != EdgeDirection.none) {
        _arrow(canvas, end, curved ? c2 : start, paint);
      }
      if (e.direction == EdgeDirection.both) {
        _arrow(canvas, start, curved ? c1 : end, paint);
      }
      if (e.label.isNotEmpty) {
        final tp = TextPainter(
          text: TextSpan(text: e.label, style: labelStyle),
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
          maxLines: 2,
          ellipsis: '…',
          textScaler: textScaler,
        )..layout(maxWidth: 110);
        final box = Rect.fromCenter(
          center: mid,
          width: tp.width + 8,
          height: tp.height + 4,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(box, const Radius.circular(4)),
          Paint()..color = labelBg.withValues(alpha: 0.92),
        );
        tp.paint(canvas, box.topLeft + const Offset(4, 2));
      }
    }
  }

  @override
  bool shouldRepaint(_EdgePainter old) =>
      old.layout != layout || old.line != line || old.diagram != diagram;
}

// ── Charts, tables, graphs, formulas ────────────────────────────────────────

/// Same chart drawing as Data Interpretation questions (one implementation).
class NoteChartRenderer extends StatelessWidget {
  const NoteChartRenderer(this.chart, {super.key});
  final NoteChartVisual chart;

  @override
  Widget build(BuildContext context) =>
      QuestionVisualRenderer(visual: chart.chart, framed: false);
}

class NoteTableRenderer extends StatelessWidget {
  const NoteTableRenderer(this.table, {super.key});
  final NoteTableVisual table;

  @override
  Widget build(BuildContext context) {
    // Very wide tables keep their columns and scroll sideways (shared renderer).
    if (table.columns.length > 4) {
      return QuestionVisualRenderer(
        key: const ValueKey('note-table'),
        framed: false,
        visual: QuestionVisual(
          type: QuestionVisualType.dataTable,
          title: table.title,
          columns: table.columns,
          rows: table.rows,
        ),
      );
    }
    // Comparison tables: text wraps inside the screen width, nothing cut off.
    final scheme = Theme.of(context).colorScheme;
    Widget cell(String s, {bool head = false}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Text(
        s,
        style: head ? AppTextStyles.labelBold : AppTextStyles.bodySmall,
      ),
    );
    return Table(
      key: const ValueKey('note-table'),
      border: TableBorder.all(color: scheme.outlineVariant),
      defaultVerticalAlignment: TableCellVerticalAlignment.top,
      columnWidths: {
        0: const FlexColumnWidth(0.8),
        for (var i = 1; i < table.columns.length; i++)
          i: const FlexColumnWidth(),
      },
      children: [
        TableRow(
          decoration: BoxDecoration(color: scheme.surfaceContainerHighest),
          children: [for (final h in table.columns) cell(h, head: true)],
        ),
        for (final r in table.rows)
          TableRow(children: [for (final x in r) cell(x)]),
      ],
    );
  }
}

class NoteFormulaRenderer extends StatelessWidget {
  const NoteFormulaRenderer(this.formula, {super.key});
  final NoteFormulaVisual formula;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      key: const ValueKey('note-formula'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(10),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Text(
              formula.expression,
              style: AppTextStyles.h3.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ),
        for (final v in formula.variables)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: v.symbol, style: AppTextStyles.labelBold),
                  TextSpan(
                    text:
                        ' = ${v.meaning}${v.unit.isEmpty ? '' : ' (${v.unit})'}',
                    style: AppTextStyles.body,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Numeric x–y curves (velocity–time, y = mx + c …) with real axes.
class NoteGraphRenderer extends StatelessWidget {
  const NoteGraphRenderer(this.graph, {super.key});
  final NoteXYGraph graph;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final axis = AppTextStyles.caption.copyWith(
      fontSize: AppFontSizes.xs,
      color: scheme.onSurfaceVariant,
    );
    return Column(
      key: const ValueKey('note-graph'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (graph.yLabel.isNotEmpty) Text(graph.yLabel, style: axis),
        CustomPaint(
          size: const Size(double.infinity, 220),
          painter: _XYPainter(
            graph,
            axis,
            scheme.outlineVariant,
            scheme.outline,
            MediaQuery.textScalerOf(context),
          ),
        ),
        if (graph.xLabel.isNotEmpty)
          Text(graph.xLabel, style: axis, textAlign: TextAlign.center),
        if (graph.curves.length > 1)
          Wrap(
            spacing: 12,
            children: [
              for (final (i, c) in graph.curves.indexed)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 12, height: 3, color: seriesColor(i)),
                    const SizedBox(width: 6),
                    Text(c.name, style: AppTextStyles.bodySmall),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

class _XYPainter extends CustomPainter {
  _XYPainter(this.g, this.style, this.grid, this.axis, this.scaler);
  final NoteXYGraph g;
  final TextStyle style;
  final Color grid;
  final Color axis;
  final TextScaler scaler;

  static double nice(double range) {
    if (range <= 0) return 1;
    final raw = range / 4;
    final mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    for (final m in [1.0, 2.0, 2.5, 5.0, 10.0]) {
      if (raw <= m * mag) return m * mag;
    }
    return 10 * mag;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final pts = g.curves.expand((c) => c.points);
    double lo(Iterable<double> v) => math.min(0, v.reduce(math.min));
    double hi(Iterable<double> v) => v.reduce(math.max);
    final xs = pts.map((p) => p.x);
    final ys = pts.map((p) => p.y);
    final sx = nice(hi(xs) - lo(xs));
    final sy = nice(hi(ys) - lo(ys));
    final x0 = (lo(xs) / sx).floor() * sx;
    final x1 = math.max((hi(xs) / sx).ceil() * sx, x0 + sx);
    final y0 = (lo(ys) / sy).floor() * sy;
    final y1 = math.max((hi(ys) / sy).ceil() * sy, y0 + sy);
    final plot = Rect.fromLTRB(40, 10, size.width - 10, size.height - 22);
    Offset at(double x, double y) => Offset(
      plot.left + (x - x0) / (x1 - x0) * plot.width,
      plot.bottom - (y - y0) / (y1 - y0) * plot.height,
    );
    final gp = Paint()..color = grid;
    TextPainter tp(String s) => TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    for (var y = y0; y <= y1 + sy / 2; y += sy) {
      canvas.drawLine(at(x0, y), at(x1, y), gp);
      final t = tp(formatValue(y));
      t.paint(
        canvas,
        Offset(plot.left - t.width - 4, at(x0, y).dy - t.height / 2),
      );
    }
    for (var x = x0; x <= x1 + sx / 2; x += sx) {
      final t = tp(formatValue(x));
      t.paint(canvas, Offset(at(x, y0).dx - t.width / 2, plot.bottom + 4));
    }
    final ap = Paint()
      ..color = axis
      ..strokeWidth = 1.2;
    canvas.drawLine(at(x0, y0), at(x1, y0), ap);
    canvas.drawLine(at(x0, y0), at(x0, y1), ap);
    for (final (i, c) in g.curves.indexed) {
      final p = Paint()
        ..color = seriesColor(i)
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke;
      final path = Path();
      for (final (k, pt) in c.points.indexed) {
        final o = at(pt.x, pt.y);
        k == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(path, p);
      for (final pt in c.points) {
        canvas.drawCircle(at(pt.x, pt.y), 3.5, Paint()..color = seriesColor(i));
      }
    }
  }

  @override
  bool shouldRepaint(_XYPainter old) => old.g != g || old.grid != grid;
}

/// Point at [t] on a cubic Bézier curve.
Offset _cubicAt(Offset p0, Offset p1, Offset p2, Offset p3, double t) {
  final u = 1 - t;
  return p0 * (u * u * u) +
      p1 * (3 * u * u * t) +
      p2 * (3 * u * t * t) +
      p3 * (t * t * t);
}
