import 'dart:ui';

import 'package:examgenius_ai/core/theme/app_theme.dart';
import 'package:examgenius_ai/features/study_notes/domain/live_note.dart';
import 'package:examgenius_ai/features/study_notes/domain/study_note.dart';
import 'package:examgenius_ai/features/study_notes/presentation/widgets/diagram_layout.dart';
import 'package:examgenius_ai/features/study_notes/presentation/widgets/note_visual_renderers.dart';
import 'package:examgenius_ai/l10n/app_localizations.dart';
import 'package:flutter/material.dart' hide Size, Rect, Offset;
import 'package:flutter/material.dart' as m show Size;
import 'package:flutter_test/flutter_test.dart';

import 'note_visual_fixtures.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool dark = false,
  double width = 320,
  double scale = 1,
}) async {
  tester.view.physicalSize = m.Size(width, 1600) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: dark ? AppTheme.dark : AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(
          size: m.Size(width, 1600),
          textScaler: TextScaler.linear(scale),
        ),
        child: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: child,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

DiagramLayout _layoutOf(Map<String, dynamic> json, {bool? ltr}) {
  final d = NoteVisual.parse(json) as NoteNodeDiagram;
  return DiagramLayout.compute(
    ids: [for (final n in d.nodes) n.id],
    sizes: {for (final n in d.nodes) n.id: const Size(110, 44)},
    edges: [for (final e in d.edges) (e.from, e.to)],
    leftToRight: ltr ?? d.leftToRight,
    groupOf: {for (final n in d.nodes) n.id: n.group},
  );
}

void main() {
  group('NoteVisual model (schema v2)', () {
    test('every kind parses into its own type', () {
      expect(NoteVisual.parse(processStates), isA<NoteNodeDiagram>());
      final flow = NoteVisual.parse(pageFault) as NoteNodeDiagram;
      expect(flow.isFlowchart, isTrue);
      expect(
        flow.nodes.firstWhere((n) => n.role == 'decision').shape,
        NodeShape.diamond,
      );
      expect(
        flow.nodes.firstWhere((n) => n.role == 'start').shape,
        NodeShape.stadium,
      );
      final osi = NoteVisual.parse(osiModel) as NoteNodeDiagram;
      expect(osi.groups, {
        'upper': 'Upper layers (host)',
        'lower': 'Lower layers (network)',
      });
      expect(
        (NoteVisual.parse(compilerPhases) as NoteNodeDiagram).leftToRight,
        isTrue,
      );
      expect(
        (NoteVisual.parse(
          compilerPhases,
        ) as NoteNodeDiagram).edges.last.direction,
        EdgeDirection.both,
      );
      expect(NoteVisual.parse(vtGraph), isA<NoteXYGraph>());
      expect(NoteVisual.parse(tatFormula), isA<NoteFormulaVisual>());
      expect(NoteVisual.parse(tcpUdp), isA<NoteTableVisual>());
      final chart = NoteVisual.parse(burstChart) as NoteChartVisual;
      expect(chart.chart.values, [24, 3, 3]);
      expect(chart.illustrative, isTrue);
    });

    test(
      'broken, unknown and newer-version figures fall back, never guess',
      () {
        expect(NoteVisual.parse(broken), isA<NoteVisualInvalid>());
        expect(
          NoteVisual.parse({...processStates, 'v': 9}),
          isA<NoteVisualInvalid>(),
        );
        expect(
          NoteVisual.parse({'kind': 'hologram', 'title': 'x'}),
          isA<NoteVisualInvalid>(),
        );
        expect(
          NoteVisual.parse({...processStates, 'edges': []}),
          isA<NoteVisualInvalid>(),
        );
        expect(
          NoteVisual.parse({
            ...vtGraph,
            'curves': [
              {
                'points': [
                  {'x': 1, 'y': 'a'},
                  {'x': 2, 'y': 3},
                ],
              },
            ],
          }),
          isA<NoteVisualInvalid>(),
        );
        expect(NoteVisual.parse('image.png'), isA<NoteVisualInvalid>());
      },
    );

    test('note content: section figures parsed; saved v5 notes unchanged', () {
      final c = NoteContent.fromJson({
        'overview': 'o',
        'explanation': [
          {
            'level': 1,
            'heading': 'Process States',
            'body': 'b',
            'visuals': [processStates, broken],
          },
          {'level': 2, 'heading': 'Old section', 'body': 'b'},
        ],
      });
      expect(c.explanation[0].visuals.map((v) => v.runtimeType).toList(), [
        NoteNodeDiagram,
        NoteVisualInvalid,
      ]);
      expect(c.explanation[1].visuals, isEmpty);
    });
  });

  group('DiagramLayout', () {
    test(
      'no overlaps; forward edges point down; cycles become side routes',
      () {
        final l = _layoutOf(processStates);
        expect(l.overlapFree, isTrue);
        final d = NoteVisual.parse(processStates) as NoteNodeDiagram;
        for (final r in l.routes) {
          final e = d.edges[r.index];
          if (!r.curved) {
            expect(
              r.to.top,
              greaterThanOrEqualTo(r.from.bottom),
              reason: '${e.from}→${e.to}',
            );
          }
        }
        // running → ready and waiting → ready go back up: routed beside the boxes.
        for (final pair in [('running', 'ready'), ('waiting', 'ready')]) {
          final i = d.edges.indexWhere(
            (e) => e.from == pair.$1 && e.to == pair.$2,
          );
          expect(l.routes[i].curved, isTrue, reason: '$pair');
          expect(l.routes[i].lane, isNotNull);
        }
      },
    );

    test('edges that skip layers never pass behind other boxes', () {
      final l = _layoutOf(pageFault);
      final d = NoteVisual.parse(pageFault) as NoteNodeDiagram;
      final hit = d.edges.indexWhere((e) => e.label == 'Hit');
      final route = l.routes[hit];
      expect(route.curved, isTrue);
      // The lane lies outside every box it runs past.
      for (final r in l.rects.values) {
        if (r.top < route.to.top && r.bottom > route.from.bottom) {
          expect(route.lane!, anyOf(greaterThan(r.right), lessThan(r.left)));
        }
      }
      // Two routes beside the same layers get different lanes.
      final yes = l.routes[d.edges.indexWhere((e) => e.label == 'Yes')];
      expect(yes.lane, isNot(route.lane));
    });

    test('layers stack top to bottom; left_to_right flips the axis; groups wrap members', () {
      final osi = _layoutOf(osiModel);
      expect(osi.rects['l7']!.top, lessThan(osi.rects['l1']!.top));
      expect(
        osi.groupRects['upper']!.contains(osi.rects['l6']!.center),
        isTrue,
      );
      expect(
        osi.groupRects['lower']!.contains(osi.rects['l2']!.center),
        isTrue,
      );
      final ltr = _layoutOf(compilerPhases);
      expect(ltr.rects['src']!.left, lessThan(ltr.rects['cg']!.left));
      expect(ltr.overlapFree, isTrue);
    });

    test('a long diagram (24 nodes) lays out without overlaps', () {
      final nodes = [
        for (var i = 0; i < 24; i++) {'id': 'n$i', 'label': 'Step $i'},
      ];
      final edges = [
        for (var i = 0; i < 23; i++) {'from': 'n$i', 'to': 'n${i + 1}'},
        {'from': 'n23', 'to': 'n0', 'label': 'repeat'},
        {'from': 'n3', 'to': 'n12', 'label': 'skip'},
      ];
      final l = _layoutOf({
        'kind': 'diagram',
        'title': 'Long',
        'nodes': nodes,
        'edges': edges,
      });
      expect(l.overlapFree, isTrue);
      expect(l.routes.where((r) => r.curved), hasLength(2));
    });
  });

  group('NoteVisualView renders on a 320 dp phone', () {
    for (final (name, json, key) in [
      ('diagram', processStates, 'note-diagram'),
      ('flowchart', pageFault, 'note-flowchart'),
      ('grouped diagram', osiModel, 'note-diagram'),
      ('left-to-right diagram', compilerPhases, 'note-diagram'),
      ('Hindi diagram', hindiStates, 'note-diagram'),
      ('graph', vtGraph, 'note-graph'),
      ('formula', tatFormula, 'note-formula'),
      ('table', tcpUdp, 'note-table'),
      ('chart', burstChart, 'visual-bar'),
      ('invalid', broken, 'note-visual-invalid'),
    ]) {
      for (final dark in [false, true]) {
        testWidgets('$name (${dark ? 'dark' : 'light'})', (tester) async {
          await _pump(
            tester,
            NoteVisualView(NoteVisual.parse(json)),
            dark: dark,
          );
          expect(
            tester.takeException(),
            isNull,
            reason: 'no overflow / errors',
          );
          expect(find.byKey(ValueKey(key)), findsOneWidget);
        });
      }
    }

    testWidgets(
      'diagrams draw real nodes with their labels; edges in the semantics',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, NoteVisualView(NoteVisual.parse(processStates)));
        for (final id in ['new', 'ready', 'running', 'waiting', 'terminated']) {
          expect(find.byKey(ValueKey('note-node-$id')), findsOneWidget);
        }
        expect(find.text('Waiting for CPU'), findsOneWidget);
        expect(
          find.text('Five-state process model'),
          findsOneWidget,
          reason: 'caption',
        );
        expect(
          find.bySemanticsLabel(
            RegExp(r'New → Ready \(Admitted\).*Running → Ready \(Interrupt\)'),
          ),
          findsOneWidget,
        );
        handle.dispose();
      },
    );

    testWidgets('Hindi labels render inside the boxes', (tester) async {
      await _pump(tester, NoteVisualView(NoteVisual.parse(hindiStates)));
      expect(find.text('तैयार (Ready)'), findsOneWidget);
      expect(find.text('CPU की प्रतीक्षा'), findsOneWidget);
      expect(find.text('चित्र 5: प्रक्रिया अवस्था आरेख'), findsOneWidget);
    });

    testWidgets(
      'large text and a long pipeline: still no overflow; zoom opens',
      (tester) async {
        await _pump(
          tester,
          NoteVisualView(NoteVisual.parse(compilerPhases)),
          scale: 1.3,
        );
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const ValueKey('note-diagram-zoom')));
        await tester.pumpAndSettle();
        expect(find.byType(InteractiveViewer), findsOneWidget);
      },
    );

    testWidgets('illustrative chart data is labelled as such', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, NoteVisualView(NoteVisual.parse(burstChart)));
      expect(find.byKey(const ValueKey('note-illustrative')), findsOneWidget);
      // Values are painted on the chart; the accessible summary lists them.
      expect(find.bySemanticsLabel(RegExp(r'P1 24, P2 3, P3 3')), findsOneWidget);
      handle.dispose();
    });
  });

  group('LiveNoteAssembler', () {
    test('blocks by position: replay never duplicates; draft replaced; reset clears', () {
      final a = LiveNoteAssembler();
      expect(a.apply(const NotesBlock('overview', 0, 'Intro')), isTrue);
      expect(
        a.apply(
          const NotesDraft(0, {
            'level': 1,
            'heading': 'Process States',
            'body': 'Para one.',
          }),
        ),
        isTrue,
      );
      expect(a.content().explanation.single.body, 'Para one.');
      expect(a.writing, isTrue);
      final s0 = {
        'level': 1,
        'heading': 'Process States',
        'body': 'Para one.\n\nPara two.',
        'visuals': [processStates],
      };
      expect(a.apply(NotesBlock('explanation', 0, s0)), isTrue);
      expect(a.writing, isFalse);
      expect(
        a.content().explanation.single.visuals.single,
        isA<NoteNodeDiagram>(),
      );
      // A replay after reconnecting: same blocks again → nothing changes.
      expect(a.apply(const NotesBlock('overview', 0, 'Intro')), isFalse);
      expect(a.apply(NotesBlock('explanation', 0, s0)), isFalse);
      expect(a.content().explanation, hasLength(1));
      // A late draft for a finished section is ignored.
      expect(
        a.apply(const NotesDraft(0, {'heading': 'x', 'body': 'y'})),
        isFalse,
      );
      expect(
        a.apply(
          const NotesBlock('explanation', 1, {
            'level': 2,
            'heading': 'प्रक्रिया',
            'body': 'हिंदी पाठ।',
          }),
        ),
        isTrue,
      );
      expect(a.content().explanation.map((p) => p.heading), [
        'Process States',
        'प्रक्रिया',
      ]);
      expect(a.sections, 2);
      expect(a.apply(const NotesReset()), isTrue);
      expect(a.isEmpty, isTrue);
    });
  });
}
