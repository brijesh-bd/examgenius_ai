import 'package:flutter/foundation.dart';

import '../../practice_test/domain/question_visual.dart';

/// Structured visuals of AI Study Notes (backend `noteVisuals.js`, schema v2):
/// drawn natively from data — never an image, never a list pretending to be
/// a diagram. Parsing is defensive: anything inconsistent becomes
/// [NoteVisualInvalid], which the app shows as a small fallback, so one bad
/// figure never breaks a note.
const kNoteVisualSchema = 2;

@immutable
sealed class NoteVisual {
  const NoteVisual({
    required this.title,
    this.caption = '',
    this.explanation = '',
  });

  final String title;
  final String caption;
  final String explanation;

  static NoteVisual parse(Object? json) {
    if (json is! Map) {
      return const NoteVisualInvalid(title: '', reason: 'not_an_object');
    }
    final m = json.cast<String, dynamic>();
    final title = _s(m['title']);
    final caption = _s(m['caption']);
    final explanation = _s(m['explanation']);
    final v = (m['v'] as num?)?.toInt() ?? kNoteVisualSchema;
    // Written by a newer server than this app understands: fall back politely.
    if (v > kNoteVisualSchema) {
      return NoteVisualInvalid(title: title, reason: 'newer_version');
    }
    if (title.isEmpty) {
      return const NoteVisualInvalid(title: '', reason: 'title_missing');
    }
    switch (m['kind']) {
      case 'diagram' || 'flowchart':
        return NoteNodeDiagram.parse(m, title, caption, explanation) ??
            NoteVisualInvalid(title: title, reason: 'graph_invalid');
      case 'chart':
        final chart = QuestionVisual.tryParse({
          'type': m['chartType'],
          'title': title,
          'unit': m['unit'],
          'xAxisLabel': m['xAxisLabel'],
          'yAxisLabel': m['yAxisLabel'],
          'categories': m['categories'],
          'series': m['series'],
        });
        return chart == null
            ? NoteVisualInvalid(title: title, reason: 'chart_invalid')
            : NoteChartVisual(
                title: title,
                caption: caption,
                explanation: explanation,
                chart: chart,
                illustrative: m['dataKind'] != 'actual',
              );
      case 'graph':
        return NoteXYGraph.parse(m, title, caption, explanation) ??
            NoteVisualInvalid(title: title, reason: 'graph_points_invalid');
      case 'table':
        final columns = _strs(m['columns']);
        final rows = <List<String>>[];
        for (final r in (m['rows'] as List?) ?? const []) {
          final cells = _strs(r is Map ? r['cells'] : r);
          if (cells.length != columns.length) {
            return NoteVisualInvalid(title: title, reason: 'table_row_width');
          }
          rows.add(cells);
        }
        if (columns.length < 2 || rows.isEmpty) {
          return NoteVisualInvalid(title: title, reason: 'table_invalid');
        }
        return NoteTableVisual(
          title: title,
          caption: caption,
          explanation: explanation,
          columns: columns,
          rows: rows,
        );
      case 'formula':
        final expression = _s(m['expression']);
        if (expression.isEmpty) {
          return NoteVisualInvalid(title: title, reason: 'formula_empty');
        }
        return NoteFormulaVisual(
          title: title,
          caption: caption,
          explanation: explanation,
          expression: expression,
          variables: [
            for (final x in (m['variables'] as List?) ?? const [])
              if (x is Map && _s(x['symbol']).isNotEmpty)
                (
                  symbol: _s(x['symbol']),
                  meaning: _s(x['meaning']),
                  unit: _s(x['unit']),
                ),
          ],
        );
      default:
        return NoteVisualInvalid(title: title, reason: 'kind_unknown');
    }
  }
}

String _s(Object? v) => v is String ? v.trim() : (v is num ? '$v' : '');
List<String> _strs(Object? v) => [
  for (final x in (v as List?) ?? const []) _s(x),
];

enum NodeShape {
  rectangle,
  roundedRectangle,
  circle,
  diamond,
  cylinder,
  stadium,
  parallelogram;

  static NodeShape fromJson(Object? v) => switch (v) {
    'rectangle' => rectangle,
    'circle' => circle,
    'diamond' => diamond,
    'cylinder' => cylinder,
    'stadium' => stadium,
    'parallelogram' => parallelogram,
    _ => roundedRectangle,
  };
}

enum EdgeDirection {
  forward,
  both,
  none;

  static EdgeDirection fromJson(Object? v) => switch (v) {
    'both' => both,
    'none' => none,
    _ => forward,
  };
}

@immutable
class DiagramNode {
  const DiagramNode({
    required this.id,
    required this.label,
    this.description = '',
    this.shape = NodeShape.roundedRectangle,
    this.role,
    this.group,
  });
  final String id;
  final String label;
  final String description;
  final NodeShape shape;

  /// Flowcharts: start | end | process | decision | io.
  final String? role;
  final String? group;
}

@immutable
class DiagramEdge {
  const DiagramEdge({
    required this.from,
    required this.to,
    this.label = '',
    this.direction = EdgeDirection.forward,
  });
  final String from;
  final String to;
  final String label;
  final EdgeDirection direction;
}

/// Diagrams and flowcharts: connected nodes (shared layout and painter).
class NoteNodeDiagram extends NoteVisual {
  const NoteNodeDiagram({
    required super.title,
    super.caption,
    super.explanation,
    required this.isFlowchart,
    required this.leftToRight,
    required this.nodes,
    required this.edges,
    this.groups = const {},
  });

  final bool isFlowchart;
  final bool leftToRight;
  final List<DiagramNode> nodes;
  final List<DiagramEdge> edges;

  /// group id → label (layers, subsystems).
  final Map<String, String> groups;

  static NoteNodeDiagram? parse(
    Map<String, dynamic> m,
    String title,
    String caption,
    String explanation,
  ) {
    final flow = m['kind'] == 'flowchart';
    final nodes = <DiagramNode>[];
    final ids = <String>{};
    for (final n in (m['nodes'] as List?) ?? const []) {
      if (n is! Map) return null;
      final id = _s(n['id']);
      final label = _s(n['label']);
      if (id.isEmpty || label.isEmpty || !ids.add(id)) return null;
      final role = flow
          ? (_s(n['role']).isEmpty ? 'process' : _s(n['role']))
          : null;
      nodes.add(
        DiagramNode(
          id: id,
          label: label,
          description: _s(n['description']),
          role: role,
          group: _s(n['group']).isEmpty ? null : _s(n['group']),
          shape: flow
              ? switch (role) {
                  'start' || 'end' => NodeShape.stadium,
                  'decision' => NodeShape.diamond,
                  'io' => NodeShape.parallelogram,
                  _ => NodeShape.rectangle,
                }
              : NodeShape.fromJson(n['shape']),
        ),
      );
    }
    final edges = <DiagramEdge>[];
    for (final e in (m['edges'] as List?) ?? const []) {
      if (e is! Map) return null;
      final from = _s(e['from']);
      final to = _s(e['to']);
      // Never draw an arrow to a box that does not exist.
      if (!ids.contains(from) || !ids.contains(to)) return null;
      edges.add(
        DiagramEdge(
          from: from,
          to: to,
          label: _s(e['label']),
          direction: flow
              ? EdgeDirection.forward
              : EdgeDirection.fromJson(e['direction']),
        ),
      );
    }
    if (nodes.length < 2 || edges.isEmpty) return null;
    return NoteNodeDiagram(
      title: title,
      caption: caption,
      explanation: explanation,
      isFlowchart: flow,
      leftToRight: !flow && m['layout'] == 'left_to_right',
      nodes: nodes,
      edges: edges,
      groups: {
        for (final g in (m['groups'] as List?) ?? const [])
          if (g is Map && _s(g['id']).isNotEmpty) _s(g['id']): _s(g['label']),
      },
    );
  }
}

class NoteChartVisual extends NoteVisual {
  const NoteChartVisual({
    required super.title,
    super.caption,
    super.explanation,
    required this.chart,
    this.illustrative = true,
  });

  /// Same data model (and renderer) as Data Interpretation questions.
  final QuestionVisual chart;

  /// Worked-example numbers, not published figures (shown as a badge).
  final bool illustrative;
}

typedef XYPoint = ({double x, double y});

class NoteXYGraph extends NoteVisual {
  const NoteXYGraph({
    required super.title,
    super.caption,
    super.explanation,
    this.xLabel = '',
    this.yLabel = '',
    required this.curves,
  });

  final String xLabel;
  final String yLabel;
  final List<({String name, List<XYPoint> points})> curves;

  static NoteXYGraph? parse(
    Map<String, dynamic> m,
    String title,
    String caption,
    String explanation,
  ) {
    final curves = <({String name, List<XYPoint> points})>[];
    for (final c in (m['curves'] as List?) ?? const []) {
      if (c is! Map) return null;
      final points = <XYPoint>[];
      for (final p in (c['points'] as List?) ?? const []) {
        final x = p is Map ? p['x'] : null;
        final y = p is Map ? p['y'] : null;
        if (x is! num || y is! num || !x.isFinite || !y.isFinite) return null;
        points.add((x: x.toDouble(), y: y.toDouble()));
      }
      if (points.length < 2) return null;
      points.sort((a, b) => a.x.compareTo(b.x));
      curves.add((name: _s(c['name']), points: points));
    }
    if (curves.isEmpty) return null;
    return NoteXYGraph(
      title: title,
      caption: caption,
      explanation: explanation,
      xLabel: _s(m['xLabel']),
      yLabel: _s(m['yLabel']),
      curves: curves,
    );
  }
}

class NoteTableVisual extends NoteVisual {
  const NoteTableVisual({
    required super.title,
    super.caption,
    super.explanation,
    required this.columns,
    required this.rows,
  });
  final List<String> columns;
  final List<List<String>> rows;
}

class NoteFormulaVisual extends NoteVisual {
  const NoteFormulaVisual({
    required super.title,
    super.caption,
    super.explanation,
    required this.expression,
    this.variables = const [],
  });
  final String expression;
  final List<({String symbol, String meaning, String unit})> variables;
}

/// Unknown kind, newer schema or broken data: shown as a small notice.
class NoteVisualInvalid extends NoteVisual {
  const NoteVisualInvalid({required super.title, required this.reason});
  final String reason;
}
