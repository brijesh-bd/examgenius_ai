import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/question_visual.dart';

/// The ONE renderer for question charts and tables (Data Interpretation).
/// Used by the practice test, the full-length CBT screen, answer review,
/// Learn practice and the admin paper preview — never re-implemented.
///
/// Layout rules: nothing overflows horizontally (wide charts and tables
/// scroll sideways inside their own box), labels wrap / ellipsize instead of
/// clipping, colours follow the light / dark theme.
class QuestionVisualRenderer extends StatelessWidget {
  const QuestionVisualRenderer({
    super.key,
    required this.visual,
    this.broken = false,
    this.framed = true,
  });

  final QuestionVisual? visual;

  /// Visual data was sent but could not be read: say so instead of guessing.
  final bool broken;

  /// false = chart / table only (no card, no title): for hosts that draw
  /// their own figure frame (AI Study Notes).
  final bool framed;

  /// Chart height (bars / lines); pies size themselves to the width.
  static const double chartHeight = 220;

  @override
  Widget build(BuildContext context) {
    final v = visual;
    final l10n = context.l10n;
    if (v == null) {
      return broken
          ? _Frame(
              key: const ValueKey('visual-unavailable'),
              child: Row(
                children: [
                  Icon(
                    Icons.broken_image_outlined,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(l10n.visualUnavailable)),
                ],
              ),
            )
          : const SizedBox.shrink();
    }
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      label: _summary(l10n, v),
      child: _MaybeFrame(
        framed: framed,
        key: ValueKey('visual-${v.type.name}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (framed) Text(v.title, style: AppTextStyles.labelBold),
            if (v.unit != null)
              Text(
                l10n.visualUnit(v.unit!),
                style: AppTextStyles.caption.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            const SizedBox(height: 10),
            switch (v.type) {
              QuestionVisualType.dataTable => _DataTable(v),
              QuestionVisualType.pie ||
              QuestionVisualType.doughnut => _CircularChart(v),
              _ => _CartesianChart(v),
            },
          ],
        ),
      ),
    );
  }

  /// Screen-reader text: type, title and every value.
  static String _summary(AppLocalizations l10n, QuestionVisual v) {
    final kind = switch (v.type) {
      QuestionVisualType.bar => l10n.visualBar,
      QuestionVisualType.groupedBar => l10n.visualGroupedBar,
      QuestionVisualType.stackedBar => l10n.visualStackedBar,
      QuestionVisualType.line => l10n.visualLine,
      QuestionVisualType.pie => l10n.visualPie,
      QuestionVisualType.doughnut => l10n.visualDoughnut,
      QuestionVisualType.dataTable => l10n.visualTable,
    };
    if (v.isTable) {
      return '$kind: ${v.title}. ${v.columns.join(', ')}. '
          '${v.rows.map((r) => r.join(', ')).join('; ')}';
    }
    final parts = [
      for (final s in v.series)
        '${s.name}: ${[for (var i = 0; i < v.categories.length; i++) '${v.categories[i]} ${formatValue(s.data[i])}'].join(', ')}',
    ];
    return '$kind: ${v.title}. ${parts.join('; ')}';
  }
}

/// 120 → "120", 12.5 → "12.5", 3.14159 → "3.14".
String formatValue(double v) {
  if (v == v.roundToDouble()) return v.toStringAsFixed(0);
  return v
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
}

Color seriesColor(int i) =>
    AppColors.subjectPalette[i % AppColors.subjectPalette.length];

class _MaybeFrame extends StatelessWidget {
  const _MaybeFrame({super.key, required this.framed, required this.child});
  final bool framed;
  final Widget child;

  @override
  Widget build(BuildContext context) => framed ? _Frame(child: child) : child;
}

class _Frame extends StatelessWidget {
  const _Frame({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: child,
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.items);
  final List<(String, Color)> items;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 6,
    children: [
      for (final (label, color) in items)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(child: Text(label, style: AppTextStyles.bodySmall)),
          ],
        ),
    ],
  );
}

// ── Bar / grouped / stacked / line ─────────────────────────────────────────

class _CartesianChart extends StatelessWidget {
  const _CartesianChart(this.v);
  final QuestionVisual v;

  /// Minimum width per category so bars and labels stay readable.
  double get _slot => switch (v.type) {
    QuestionVisualType.groupedBar => math.max(56, v.series.length * 22.0 + 18),
    QuestionVisualType.line => 52,
    _ => 52,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final axisStyle = AppTextStyles.caption.copyWith(
      fontSize: AppFontSizes.xs,
      color: scheme.onSurfaceVariant,
    );
    final valueStyle = AppTextStyles.caption.copyWith(
      fontSize: AppFontSizes.xs,
      fontWeight: AppFontWeights.semiBold,
      color: scheme.onSurface,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (v.yAxisLabel != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(v.yAxisLabel!, style: axisStyle),
          ),
        LayoutBuilder(
          builder: (context, c) {
            final width = c.maxWidth;
            final needed =
                _CartesianPainter.yAxisWidth + v.categories.length * _slot;
            final chart = CustomPaint(
              key: const ValueKey('visual-chart'),
              size: Size(
                math.max(width, needed),
                QuestionVisualRenderer.chartHeight,
              ),
              painter: _CartesianPainter(
                visual: v,
                axisStyle: axisStyle,
                valueStyle: valueStyle,
                grid: scheme.outlineVariant,
                axis: scheme.outline,
                textScaler: MediaQuery.textScalerOf(context),
              ),
            );
            // Too many categories for the screen: scroll inside the box.
            return needed > width
                ? SingleChildScrollView(
                    key: const ValueKey('visual-scroll'),
                    scrollDirection: Axis.horizontal,
                    child: chart,
                  )
                : chart;
          },
        ),
        if (v.xAxisLabel != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              v.xAxisLabel!,
              style: axisStyle,
              textAlign: TextAlign.center,
            ),
          ),
        if (v.series.length > 1) ...[
          const SizedBox(height: 8),
          _Legend([
            for (final (i, s) in v.series.indexed) (s.name, seriesColor(i)),
          ]),
        ],
        // Stacked segments and multi-line points cannot always carry their
        // own labels: the exact values are listed too (same data, no extra).
        if (v.type == QuestionVisualType.stackedBar ||
            (v.type == QuestionVisualType.line && v.series.length > 1)) ...[
          const SizedBox(height: 10),
          KeyedSubtree(
            key: const ValueKey('visual-values'),
            child: _DataTable(valuesTable(v)),
          ),
        ],
      ],
    );
  }
}

/// The chart's own numbers as a table (categories × series).
QuestionVisual valuesTable(QuestionVisual v) => QuestionVisual(
  type: QuestionVisualType.dataTable,
  title: v.title,
  columns: [v.xAxisLabel ?? '', for (final s in v.series) s.name],
  rows: [
    for (final (i, c) in v.categories.indexed)
      [c, for (final s in v.series) formatValue(s.data[i])],
  ],
);

class _CartesianPainter extends CustomPainter {
  _CartesianPainter({
    required this.visual,
    required this.axisStyle,
    required this.valueStyle,
    required this.grid,
    required this.axis,
    required this.textScaler,
  });

  final QuestionVisual visual;
  final TextStyle axisStyle;
  final TextStyle valueStyle;
  final Color grid;
  final Color axis;
  final TextScaler textScaler;

  static const double yAxisWidth = 44;
  static const double xLabelHeight = 34;
  static const double topPad = 18;

  TextPainter _text(
    String s,
    TextStyle style, {
    double? maxWidth,
    int lines = 1,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: lines,
      ellipsis: '…',
      textScaler: textScaler,
    );
    tp.layout(maxWidth: maxWidth ?? double.infinity);
    return tp;
  }

  /// "Nice" axis step (1, 2, 2.5, 5 × 10ⁿ) for about [ticks] intervals.
  static double niceStep(double range, int ticks) {
    if (range <= 0) return 1;
    final raw = range / ticks;
    final mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    for (final m in [1.0, 2.0, 2.5, 5.0, 10.0]) {
      if (raw <= m * mag) return m * mag;
    }
    return 10 * mag;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final v = visual;
    final stacked = v.type == QuestionVisualType.stackedBar;
    final n = v.categories.length;
    // Value domain (stacked = column totals); always includes 0.
    var maxV = 0.0;
    var minV = 0.0;
    for (var i = 0; i < n; i++) {
      if (stacked) {
        maxV = math.max(maxV, v.series.fold(0.0, (a, s) => a + s.data[i]));
      } else {
        for (final s in v.series) {
          maxV = math.max(maxV, s.data[i]);
          minV = math.min(minV, s.data[i]);
        }
      }
    }
    final step = niceStep(maxV - minV, 4);
    final top = (maxV / step).ceil() * step;
    final bottom = (minV / step).floor() * step;
    final span = (top - bottom) == 0 ? 1.0 : top - bottom;

    final plot = Rect.fromLTRB(
      yAxisWidth,
      topPad,
      size.width - 4,
      size.height - xLabelHeight,
    );
    double y(double value) =>
        plot.bottom - (value - bottom) / span * plot.height;

    // Grid + y labels.
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var t = bottom; t <= top + step / 2; t += step) {
      final yy = y(t);
      canvas.drawLine(Offset(plot.left, yy), Offset(plot.right, yy), gridPaint);
      final tp = _text(formatValue(t), axisStyle, maxWidth: yAxisWidth - 6);
      tp.paint(canvas, Offset(yAxisWidth - 6 - tp.width, yy - tp.height / 2));
    }
    canvas.drawLine(
      Offset(plot.left, y(0)),
      Offset(plot.right, y(0)),
      Paint()
        ..color = axis
        ..strokeWidth = 1.2,
    );

    final slot = plot.width / n;
    // X labels (wrap to 2 lines, ellipsis — never clipped).
    for (var i = 0; i < n; i++) {
      final tp = _text(
        v.categories[i],
        axisStyle,
        maxWidth: slot - 4,
        lines: 2,
      );
      tp.paint(
        canvas,
        Offset(plot.left + slot * i + (slot - tp.width) / 2, plot.bottom + 4),
      );
    }

    final showValues =
        v.series.length == 1 || v.type == QuestionVisualType.groupedBar;
    void valueLabel(double value, double cx, double atY, double maxW) {
      final tp = _text(
        formatValue(value),
        valueStyle,
        maxWidth: math.max(maxW, 24),
      );
      final above = value >= 0;
      final ty = above ? atY - tp.height - 2 : atY + 2;
      tp.paint(
        canvas,
        Offset(cx - tp.width / 2, ty.clamp(0, size.height - tp.height)),
      );
    }

    if (v.type == QuestionVisualType.line) {
      for (final (si, s) in v.series.indexed) {
        final paint = Paint()
          ..color = seriesColor(si)
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke;
        final path = Path();
        for (var i = 0; i < n; i++) {
          final p = Offset(plot.left + slot * (i + 0.5), y(s.data[i]));
          i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(path, paint);
        for (var i = 0; i < n; i++) {
          final p = Offset(plot.left + slot * (i + 0.5), y(s.data[i]));
          canvas.drawCircle(p, 4, Paint()..color = seriesColor(si));
          if (showValues) valueLabel(s.data[i], p.dx, p.dy - 4, slot);
        }
      }
      return;
    }

    // Bars.
    final groups = v.type == QuestionVisualType.groupedBar
        ? v.series.length
        : 1;
    final barW = math.min(36.0, (slot * 0.7) / groups);
    for (var i = 0; i < n; i++) {
      final x0 = plot.left + slot * i + (slot - barW * groups) / 2;
      if (stacked) {
        var acc = 0.0;
        for (final (si, s) in v.series.indexed) {
          final r = Rect.fromLTRB(x0, y(acc + s.data[i]), x0 + barW, y(acc));
          canvas.drawRect(r, Paint()..color = seriesColor(si));
          // Segment value inside the segment when it fits.
          final tp = _text(
            formatValue(s.data[i]),
            valueStyle.copyWith(color: AppColors.white),
            maxWidth: barW,
          );
          if (tp.height + 2 <= r.height && tp.width <= barW) {
            tp.paint(canvas, r.center - Offset(tp.width / 2, tp.height / 2));
          }
          acc += s.data[i];
        }
        valueLabel(acc, x0 + barW / 2, y(acc), slot);
      } else {
        for (var g = 0; g < groups; g++) {
          final s = v.series[g];
          final value = s.data[i];
          final left = x0 + barW * g;
          final r = Rect.fromLTRB(
            left,
            math.min(y(value), y(0)),
            left + barW - 2,
            math.max(y(value), y(0)),
          );
          canvas.drawRRect(
            RRect.fromRectAndCorners(
              r,
              topLeft: const Radius.circular(3),
              topRight: const Radius.circular(3),
            ),
            Paint()..color = seriesColor(g),
          );
          if (showValues) {
            valueLabel(value, left + (barW - 2) / 2, y(value), barW + 8);
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(_CartesianPainter old) =>
      old.visual != visual || old.axisStyle != axisStyle || old.grid != grid;
}

// ── Pie / doughnut ──────────────────────────────────────────────────────────

class _CircularChart extends StatelessWidget {
  const _CircularChart(this.v);
  final QuestionVisual v;

  @override
  Widget build(BuildContext context) {
    final data = v.series.first.data;
    final total = data.fold<double>(0, (a, b) => a + b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            final d = math.min(c.maxWidth, 200.0);
            return Center(
              child: CustomPaint(
                key: const ValueKey('visual-chart'),
                size: Size.square(d),
                painter: _PiePainter(
                  data: data,
                  doughnut: v.type == QuestionVisualType.doughnut,
                  labelStyle: AppTextStyles.caption.copyWith(
                    fontSize: AppFontSizes.xs,
                    fontWeight: AppFontWeights.bold,
                    color: AppColors.white,
                  ),
                  hole: Theme.of(context).colorScheme.surfaceContainerLowest,
                  textScaler: MediaQuery.textScalerOf(context),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        // Exact values live in the legend (slices only show rounded percentages).
        _Legend([
          for (final (i, label) in v.categories.indexed)
            (
              // Values already in % need no second percentage.
              v.unit == '%'
                  ? '$label: ${formatValue(data[i])}%'
                  : '$label: ${formatValue(data[i])} (${(data[i] / total * 100).toStringAsFixed(1)}%)',
              seriesColor(i),
            ),
        ]),
      ],
    );
  }
}

class _PiePainter extends CustomPainter {
  _PiePainter({
    required this.data,
    required this.doughnut,
    required this.labelStyle,
    required this.hole,
    required this.textScaler,
  });

  final List<double> data;
  final bool doughnut;
  final TextStyle labelStyle;
  final Color hole;
  final TextScaler textScaler;

  @override
  void paint(Canvas canvas, Size size) {
    final total = data.fold<double>(0, (a, b) => a + b);
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final rect = Rect.fromCircle(center: center, radius: r);
    var start = -math.pi / 2;
    for (final (i, value) in data.indexed) {
      final sweep = value / total * 2 * math.pi;
      canvas.drawArc(rect, start, sweep, true, Paint()..color = seriesColor(i));
      // Percentage on slices big enough to hold it.
      if (value / total >= 0.06) {
        final mid = start + sweep / 2;
        final at =
            center +
            Offset(math.cos(mid), math.sin(mid)) * r * (doughnut ? 0.78 : 0.62);
        final tp = TextPainter(
          text: TextSpan(
            text: '${(value / total * 100).round()}%',
            style: labelStyle,
          ),
          textDirection: TextDirection.ltr,
          textScaler: textScaler,
        )..layout();
        tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
      }
      start += sweep;
    }
    if (doughnut) canvas.drawCircle(center, r * 0.55, Paint()..color = hole);
  }

  @override
  bool shouldRepaint(_PiePainter old) => old.data != data || old.hole != hole;
}

// ── Data table ──────────────────────────────────────────────────────────────

class _DataTable extends StatelessWidget {
  const _DataTable(this.v);
  final QuestionVisual v;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final numeric = RegExp(r'^[\s₹$+-]*[\d,]+(\.\d+)?\s*%?$');
    Widget cell(String s, {bool header = false}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Text(
        s,
        textAlign: !header && numeric.hasMatch(s)
            ? TextAlign.right
            : TextAlign.left,
        style: header ? AppTextStyles.labelBold : AppTextStyles.body,
      ),
    );
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        key: const ValueKey('visual-table'),
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: c.maxWidth),
          child: Table(
            defaultColumnWidth: const IntrinsicColumnWidth(),
            border: TableBorder.all(color: scheme.outlineVariant),
            children: [
              TableRow(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                ),
                children: [for (final h in v.columns) cell(h, header: true)],
              ),
              for (final r in v.rows)
                TableRow(children: [for (final s in r) cell(s)]),
            ],
          ),
        ),
      ),
    );
  }
}
