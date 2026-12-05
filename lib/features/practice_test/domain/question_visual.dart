import 'package:flutter/foundation.dart';

/// Chart / table types a question can carry (backend `questionVisual.js`).
enum QuestionVisualType {
  bar,
  groupedBar,
  stackedBar,
  line,
  pie,
  doughnut,
  dataTable;

  static QuestionVisualType? fromJson(Object? v) => switch (v) {
    'bar' => bar,
    'grouped_bar' => groupedBar,
    'stacked_bar' => stackedBar,
    'line' => line,
    'pie' => pie,
    'doughnut' => doughnut,
    'data_table' => dataTable,
    _ => null,
  };

  bool get isCircular => this == pie || this == doughnut;
  bool get isBar => this == bar || this == groupedBar || this == stackedBar;
}

@immutable
class VisualSeries {
  const VisualSeries(this.name, this.data);
  final String name;
  final List<double> data;
}

/// Data a Data Interpretation question needs: a chart (categories + series)
/// or a table (columns + rows). Parsed defensively: anything inconsistent
/// makes [QuestionVisual.tryParse] return null, so a broken chart is never
/// drawn with wrong numbers.
@immutable
class QuestionVisual {
  const QuestionVisual({
    required this.type,
    required this.title,
    this.xAxisLabel,
    this.yAxisLabel,
    this.unit,
    this.categories = const [],
    this.series = const [],
    this.columns = const [],
    this.rows = const [],
  });

  final QuestionVisualType type;
  final String title;
  final String? xAxisLabel;
  final String? yAxisLabel;
  final String? unit;

  /// Charts.
  final List<String> categories;
  final List<VisualSeries> series;

  /// Tables.
  final List<String> columns;
  final List<List<String>> rows;

  bool get isTable => type == QuestionVisualType.dataTable;

  /// Every value shown (accessibility summary, tests).
  Iterable<double> get values => series.expand((s) => s.data);

  String get _typeJson => switch (type) {
    QuestionVisualType.groupedBar => 'grouped_bar',
    QuestionVisualType.stackedBar => 'stacked_bar',
    QuestionVisualType.dataTable => 'data_table',
    _ => type.name,
  };

  /// Same shape as the API (round-trips through [tryParse]).
  Map<String, dynamic> toJson() => {
    'type': _typeJson,
    'title': title,
    'xAxisLabel': ?xAxisLabel,
    'yAxisLabel': ?yAxisLabel,
    'unit': ?unit,
    if (isTable) ...{
      'columns': columns,
      'rows': rows,
    } else ...{
      'categories': categories,
      'series': [
        for (final s in series) {'name': s.name, 'data': s.data},
      ],
    },
  };

  /// null when absent or malformed (the caller decides what to show).
  static QuestionVisual? tryParse(Object? json) {
    if (json is! Map) return null;
    final type = QuestionVisualType.fromJson(json['type']);
    final title = (json['title'] as Object?)?.toString().trim() ?? '';
    if (type == null || title.isEmpty) return null;
    String? opt(String k) {
      final v = (json[k] as Object?)?.toString().trim();
      return v == null || v.isEmpty ? null : v;
    }

    List<String>? strings(Object? v) =>
        v is List ? [for (final x in v) '$x'.trim()] : null;

    if (type == QuestionVisualType.dataTable) {
      final columns = strings(json['columns']);
      final raw = json['rows'];
      if (columns == null || columns.length < 2 || raw is! List) return null;
      final rows = <List<String>>[];
      for (final r in raw) {
        final cells = strings(r is Map ? r['cells'] : r);
        if (cells == null || cells.length != columns.length) return null;
        rows.add(cells);
      }
      if (rows.isEmpty) return null;
      return QuestionVisual(
        type: type,
        title: title,
        unit: opt('unit'),
        columns: columns,
        rows: rows,
      );
    }

    final categories = strings(json['categories']);
    final rawSeries = json['series'];
    if (categories == null || categories.length < 2 || rawSeries is! List) {
      return null;
    }
    final series = <VisualSeries>[];
    for (final s in rawSeries) {
      if (s is! Map || s['data'] is! List) return null;
      final data = <double>[];
      for (final v in s['data'] as List) {
        if (v is! num || !v.isFinite) return null;
        data.add(v.toDouble());
      }
      if (data.length != categories.length) return null;
      series.add(VisualSeries('${s['name'] ?? title}'.trim(), data));
    }
    if (series.isEmpty) return null;
    if (type.isCircular &&
        (series.length != 1 ||
            series.first.data.any((v) => v < 0) ||
            series.first.data.fold<double>(0, (a, v) => a + v) <= 0)) {
      return null;
    }
    if (type == QuestionVisualType.stackedBar &&
        series.any((s) => s.data.any((v) => v < 0))) {
      return null;
    }
    return QuestionVisual(
      type: type,
      title: title,
      xAxisLabel: opt('xAxisLabel'),
      yAxisLabel: opt('yAxisLabel'),
      unit: opt('unit'),
      categories: categories,
      series: series,
    );
  }
}
