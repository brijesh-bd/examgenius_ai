import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/study_note.dart';
import 'note_blocks.dart';

/// Visual blocks of notes prompt v3: levelled headings, numeric charts
/// (bar / pie / category line) and labelled diagram specifications.

String _fmt(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

/// Heading of an explanation section, styled by its level
/// (1 major topic, 2 subtopic, 3 smaller concept).
class NoteLevelHeading extends StatelessWidget {
  const NoteLevelHeading(this.text, {super.key, this.level = 1});
  final String text;
  final int level;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = switch (level) {
      1 => theme.textTheme.titleMedium?.copyWith(
        color: theme.colorScheme.primary,
      ),
      2 => theme.textTheme.titleSmall,
      _ => theme.textTheme.labelLarge?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    };
    return Semantics(
      header: true,
      child: Padding(
        padding: EdgeInsets.only(
          top: level == 1 ? AppSpacing.sm : AppSpacing.xxs,
          bottom: AppSpacing.xxs,
        ),
        child: Text(text, style: style),
      ),
    );
  }
}

/// Bar, pie or category-line chart drawn from the AI's labelled values.
class NoteChartView extends StatelessWidget {
  const NoteChartView(this.chart, {super.key});
  final NoteChart chart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final small = theme.textTheme.labelSmall;
    final unit = chart.unit.isEmpty ? '' : ' ${chart.unit}';
    final colors = AppColors.subjectPalette;
    final total = chart.values.fold<double>(0, (a, b) => a + b);
    final isPie = chart.type == NoteChartType.pie;
    final data = [
      for (final (i, l) in chart.labels.indexed)
        '$l: ${_fmt(chart.values[i])}$unit',
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (chart.title.isNotEmpty) NoteSubheading(chart.title),
          if (chart.unit.isNotEmpty && !isPie)
            Text('↑ ${chart.unit}', style: small),
          Semantics(
            label: '${chart.title}. ${data.join(', ')}',
            child: SizedBox(
              height: isPie ? 180 : 220,
              width: double.infinity,
              child: CustomPaint(
                painter: isPie
                    ? _PiePainter(chart.values, colors)
                    : _CategoryPainter(
                        chart.labels,
                        chart.values,
                        line: chart.type == NoteChartType.line,
                        color: theme.colorScheme.primary,
                        axis: theme.colorScheme.outline,
                        labelStyle: small,
                      ),
              ),
            ),
          ),
          if (isPie) ...[
            const SizedBox(height: AppSpacing.xs),
            for (final (i, l) in chart.labels.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: colors[i % colors.length],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(child: Text(l, style: theme.textTheme.bodyMedium)),
                    Text(
                      '${_fmt(chart.values[i])}$unit'
                      '${total > 0 ? ' (${(chart.values[i] / total * 100).toStringAsFixed(1)}%)' : ''}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
          ],
          if (chart.caption.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(chart.caption, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

class _CategoryPainter extends CustomPainter {
  _CategoryPainter(
    this.labels,
    this.values, {
    required this.line,
    required this.color,
    required this.axis,
    this.labelStyle,
  });

  final List<String> labels;
  final List<double> values;
  final bool line;
  final Color color;
  final Color axis;
  final TextStyle? labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    const left = 8.0, bottom = 34.0, top = 18.0, right = 8.0;
    final maxV = math.max(values.reduce(math.max), 0.0);
    final minV = math.min(values.reduce(math.min), 0.0);
    final span = maxV - minV == 0 ? 1.0 : maxV - minV;
    final w = size.width - left - right, h = size.height - top - bottom;
    final slot = w / values.length;
    double y(double v) => top + h - (v - minV) / span * h;
    final zero = y(0);

    canvas.drawLine(
      Offset(left, zero),
      Offset(left + w, zero),
      Paint()
        ..color = axis
        ..strokeWidth = 1,
    );

    void text(String t, Offset at, double maxWidth, {bool above = false}) {
      final tp = TextPainter(
        text: TextSpan(
          text: t,
          style: labelStyle?.copyWith(color: axis),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
        maxLines: 2,
        ellipsis: '…',
      )..layout(maxWidth: math.max(maxWidth, 1));
      tp.paint(
        canvas,
        Offset(at.dx - tp.width / 2, above ? at.dy - tp.height : at.dy),
      );
    }

    final points = <Offset>[];
    for (final (i, v) in values.indexed) {
      final cx = left + slot * (i + 0.5);
      if (line) {
        points.add(Offset(cx, y(v)));
      } else {
        final barW = math.min(slot * 0.6, 48.0);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(
              cx - barW / 2,
              math.min(y(v), zero),
              cx + barW / 2,
              math.max(y(v), zero),
            ),
            const Radius.circular(3),
          ),
          Paint()..color = color,
        );
      }
      text(_fmt(v), Offset(cx, math.min(y(v), zero) - 2), slot, above: true);
      text(labels[i], Offset(cx, top + h + 4), slot - 2);
    }
    if (line && points.length >= 2) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final p in points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke,
      );
      for (final p in points) {
        canvas.drawCircle(p, 3.5, Paint()..color = color);
      }
    }
  }

  @override
  bool shouldRepaint(_CategoryPainter old) =>
      old.values != values || old.labels != labels || old.color != color;
}

class _PiePainter extends CustomPainter {
  _PiePainter(this.values, this.colors);
  final List<double> values;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold<double>(0, (a, b) => a + b);
    if (total <= 0) return;
    final r = math.min(size.width, size.height) / 2 - 4;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: r);
    final separator = Paint()
      ..color = AppColors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    var start = -math.pi / 2;
    for (final (i, v) in values.indexed) {
      final sweep = v / total * 2 * math.pi;
      canvas.drawArc(
        rect,
        start,
        sweep,
        true,
        Paint()..color = colors[i % colors.length],
      );
      canvas.drawArc(rect, start, sweep, true, separator);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_PiePainter old) => old.values != values;
}

/// A labelled diagram given as a specification: numbered parts with their
/// function, and how to read it (no image is pretended).
class NoteDiagramView extends StatelessWidget {
  const NoteDiagramView(this.diagram, {super.key});
  final NoteDiagram diagram;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const c = AppColors.previousYear;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: NoteBox(
        color: c,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.schema_outlined, color: c, size: 20),
                const SizedBox(width: AppSpacing.xs),
                Expanded(child: NoteSubheading(diagram.title)),
              ],
            ),
            if (diagram.kind.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Text(
                  diagram.kind,
                  style: theme.textTheme.labelMedium?.copyWith(color: c),
                ),
              ),
            for (final (i, p) in diagram.parts.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 11,
                      backgroundColor: c,
                      child: Text(
                        '${i + 1}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: p.label,
                              style: theme.textTheme.titleSmall,
                            ),
                            if (p.description.isNotEmpty)
                              TextSpan(
                                text: ' — ${p.description}',
                                style: theme.textTheme.bodyMedium,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (diagram.explanation.isNotEmpty) NoteText(diagram.explanation),
          ],
        ),
      ),
    );
  }
}
