import 'package:examgenius_ai/core/theme/app_theme.dart';
import 'package:examgenius_ai/features/practice_test/domain/practice_models.dart';
import 'package:examgenius_ai/features/practice_test/domain/practice_result.dart';
import 'package:examgenius_ai/features/practice_test/presentation/widgets/practice_question_card.dart';
import 'package:examgenius_ai/features/practice_test/presentation/widgets/question_visual_renderer.dart';
import 'package:examgenius_ai/features/practice_test/presentation/widgets/review_question_card.dart';
import 'package:examgenius_ai/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Same JSON the backend sends (services/questionVisual.js).
const fixtures = <String, Map<String, dynamic>>{
  'bar': {
    'type': 'bar',
    'title': 'Annual Sales',
    'xAxisLabel': 'Year',
    'yAxisLabel': 'Sales (lakh)',
    'categories': ['2022', '2023', '2024', '2025'],
    'series': [
      {
        'name': 'Sales',
        'data': [120, 150, 135, 180],
      },
    ],
  },
  'grouped_bar': {
    'type': 'grouped_bar',
    'title': 'Production',
    'categories': ['Plant A', 'Plant B', 'Plant C'],
    'series': [
      {
        'name': '2024',
        'data': [40, 55, 30],
      },
      {
        'name': '2025',
        'data': [45, 60, 35],
      },
    ],
  },
  'stacked_bar': {
    'type': 'stacked_bar',
    'title': 'Students',
    'categories': ['School X', 'School Y'],
    'series': [
      {
        'name': 'Boys',
        'data': [300, 250],
      },
      {
        'name': 'Girls',
        'data': [200, 275],
      },
    ],
  },
  'line': {
    'type': 'line',
    'title': 'Profit',
    'unit': '₹ crore',
    'categories': ['Q1', 'Q2', 'Q3'],
    'series': [
      {
        'name': 'Profit',
        'data': [12.5, 18, 15],
      },
    ],
  },
  'pie': {
    'type': 'pie',
    'title': 'Budget share',
    'unit': '%',
    'categories': ['Food', 'Rent', 'Travel', 'Other'],
    'series': [
      {
        'name': 'Share',
        'data': [40, 30, 20, 10],
      },
    ],
  },
  'doughnut': {
    'type': 'doughnut',
    'title': 'Votes',
    'categories': ['Party P', 'Party Q'],
    'series': [
      {
        'name': 'Votes',
        'data': [620, 380],
      },
    ],
  },
  'data_table': {
    'type': 'data_table',
    'title': 'Exports (₹ crore)',
    'columns': ['Year', 'Rice', 'Wheat'],
    'rows': [
      ['2023', '450', '300'],
      ['2024', '520', '310'],
    ],
  },
};

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double width = 320,
  ThemeData? theme,
  double textScale = 1,
}) async {
  tester.view.physicalSize = Size(width, 900) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(
          size: Size(width, 900),
          textScaler: TextScaler.linear(textScale),
        ),
        child: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('QuestionVisual model', () {
    test('parses every supported type and round-trips through toJson', () {
      for (final MapEntry(key: name, value: json) in fixtures.entries) {
        final v = QuestionVisual.tryParse(json);
        expect(v, isNotNull, reason: name);
        final again = QuestionVisual.tryParse(v!.toJson());
        expect(again!.toJson(), v.toJson(), reason: name);
      }
      final bar = QuestionVisual.tryParse(fixtures['bar'])!;
      expect(bar.values, [120, 150, 135, 180]);
      expect(bar.xAxisLabel, 'Year');
      final table = QuestionVisual.tryParse({
        ...fixtures['data_table']!,
        'rows': [
          {
            'cells': ['2023', '450', '300'],
          },
        ],
      });
      expect(table!.rows.single, ['2023', '450', '300']);
    });

    test(
      'malformed data is rejected (null), never drawn with guessed values',
      () {
        Map<String, dynamic> bar(List<Object> data) => {
          ...fixtures['bar']!,
          'series': [
            {'name': 'S', 'data': data},
          ],
        };
        expect(
          QuestionVisual.tryParse(bar([1, 2, 3])),
          isNull,
          reason: 'short',
        );
        expect(QuestionVisual.tryParse(bar([1, 'x', 3, 4])), isNull);
        expect(
          QuestionVisual.tryParse({
            ...fixtures['pie']!,
            'series': [
              {
                'name': 'S',
                'data': [50, -5, 30, 25],
              },
            ],
          }),
          isNull,
        );
        expect(
          QuestionVisual.tryParse({
            ...fixtures['data_table']!,
            'rows': [
              ['2023', '450'],
            ],
          }),
          isNull,
        );
        expect(
          QuestionVisual.tryParse({'type': 'radar', 'title': 'x'}),
          isNull,
        );
        expect(QuestionVisual.tryParse('a picture'), isNull);
        expect(QuestionVisual.tryParse(null), isNull);
      },
    );

    test(
      'question and review JSON carry the visual; legacy JSON still parses',
      () {
        final q = PracticeQuestion.fromJson({
          'id': 'q1',
          'topicId': 't',
          'topicName': 'DI',
          'question': 'Study the bar graph.',
          'options': ['a', 'b', 'c', 'd'],
          'visual': fixtures['bar'],
        });
        expect(q.visual!.title, 'Annual Sales');
        expect(q.visualBroken, isFalse);
        final legacy = PracticeQuestion.fromJson({
          'id': 'q2',
          'topicId': 't',
          'topicName': 'Maths',
          'question': 'What is 2 + 2?',
          'options': ['4', '3', '5', '6'],
        });
        expect(legacy.visual, isNull);
        expect(legacy.visualBroken, isFalse);
        final broken = PracticeQuestion.fromJson({
          'id': 'q3',
          'topicId': 't',
          'topicName': 'DI',
          'question': 'Study the graph.',
          'options': ['a', 'b', 'c', 'd'],
          'visual': {'type': 'bar', 'title': 'x'},
        });
        expect(broken.visual, isNull);
        expect(broken.visualBroken, isTrue);

        final r = QuestionReview.fromJson({
          'questionId': 'q1',
          'topicId': 't',
          'topicName': 'DI',
          'question': 'Study the bar graph.',
          'options': ['a', 'b', 'c', 'd'],
          'correctIndex': 0,
          'explanation': '180 - 120 = 60',
          'visual': fixtures['bar'],
        });
        expect(r.visual!.toJson(), q.visual!.toJson());
        // Cached results keep the chart.
        expect(
          QuestionReview.fromJson(r.toJson()).visual!.toJson(),
          q.visual!.toJson(),
        );
      },
    );
  });

  group('QuestionVisualRenderer', () {
    for (final MapEntry(key: name, value: json) in fixtures.entries) {
      for (final (label, theme) in [('light', false), ('dark', true)]) {
        testWidgets('$name renders on a 320 dp screen ($label theme)', (
          tester,
        ) async {
          final v = QuestionVisual.tryParse(json)!;
          await _pump(
            tester,
            QuestionVisualRenderer(visual: v),
            theme: theme ? AppTheme.dark : AppTheme.light,
          );
          expect(
            tester.takeException(),
            isNull,
            reason: 'no overflow / errors',
          );
          expect(find.byKey(ValueKey('visual-${v.type.name}')), findsOneWidget);
          expect(find.text(v.title), findsOneWidget);
          if (v.isTable) {
            expect(find.text('Rice'), findsOneWidget);
            expect(find.text('520'), findsOneWidget);
          } else {
            expect(find.byKey(const ValueKey('visual-chart')), findsOneWidget);
          }
        });
      }
    }

    testWidgets('legends: series names, pie values and percentages', (
      tester,
    ) async {
      await _pump(
        tester,
        Column(
          children: [
            QuestionVisualRenderer(
              visual: QuestionVisual.tryParse(fixtures['grouped_bar']),
            ),
            QuestionVisualRenderer(
              visual: QuestionVisual.tryParse(fixtures['pie']),
            ),
            QuestionVisualRenderer(
              visual: QuestionVisual.tryParse(fixtures['line']),
            ),
          ],
        ),
      );
      expect(find.text('2024'), findsOneWidget);
      expect(find.text('2025'), findsOneWidget);
      expect(find.text('Food: 40%'), findsOneWidget);
      expect(
        find.text('Party P: 620 (62.0%)'),
        findsNothing,
        reason: 'not in this group',
      );
      expect(find.text('Values in ₹ crore'), findsOneWidget);
    });

    testWidgets(
      'stacked bars and multi-line charts also list exact values; simple bars do not',
      (tester) async {
        final multiLine = QuestionVisual.tryParse({
          'type': 'line',
          'title': 'Imports vs exports',
          'xAxisLabel': 'Year',
          'categories': ['2022', '2023', '2024'],
          'series': [
            {
              'name': 'Imports',
              'data': [210, 245, 230],
            },
            {
              'name': 'Exports',
              'data': [190, 205, 260],
            },
          ],
        });
        await _pump(
          tester,
          Column(
            children: [
              QuestionVisualRenderer(
                visual: QuestionVisual.tryParse(fixtures['stacked_bar']),
              ),
              QuestionVisualRenderer(visual: multiLine),
              QuestionVisualRenderer(
                visual: QuestionVisual.tryParse(fixtures['bar']),
              ),
            ],
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.byKey(const ValueKey('visual-values')), findsNWidgets(2));
        // Every segment / point value is readable as text.
        for (final t in ['300', '200', '250', '275', '210', '245', '260']) {
          expect(find.text(t), findsWidgets, reason: t);
        }
      },
    );

    testWidgets('axis labels are shown', (tester) async {
      await _pump(
        tester,
        QuestionVisualRenderer(
          visual: QuestionVisual.tryParse(fixtures['bar']),
        ),
      );
      expect(find.text('Year'), findsOneWidget);
      expect(find.text('Sales (lakh)'), findsOneWidget);
    });

    testWidgets(
      'many categories on a small screen scroll inside the chart (no overflow)',
      (tester) async {
        final wide = QuestionVisual.tryParse({
          'type': 'grouped_bar',
          'title': 'Monthly output of three plants',
          'categories': [
            for (final m in [
              'January',
              'February',
              'March',
              'April',
              'May',
              'June',
              'July',
              'August',
              'September',
              'October',
              'November',
              'December',
            ])
              m,
          ],
          'series': [
            for (final p in ['A', 'B', 'C'])
              {
                'name': 'Plant $p',
                'data': [for (var i = 0; i < 12; i++) 100 + i * 7],
              },
          ],
        });
        await _pump(
          tester,
          QuestionVisualRenderer(visual: wide),
          width: 320,
          textScale: 1.3,
        );
        expect(tester.takeException(), isNull);
        expect(find.byKey(const ValueKey('visual-scroll')), findsOneWidget);
      },
    );

    testWidgets('wide tables scroll sideways with large text', (tester) async {
      final table = QuestionVisual.tryParse({
        'type': 'data_table',
        'title': 'State-wise production (lakh tonnes)',
        'columns': [
          'State',
          'Rice 2023',
          'Rice 2024',
          'Wheat 2023',
          'Wheat 2024',
          'Pulses 2024',
        ],
        'rows': [
          ['Uttar Pradesh', '154.5', '160.2', '338.0', '345.1', '24.9'],
          ['West Bengal', '146.2', '150.8', '6.1', '6.3', '4.4'],
        ],
      });
      await _pump(
        tester,
        QuestionVisualRenderer(visual: table),
        width: 320,
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('visual-table')), findsOneWidget);
      expect(find.text('Uttar Pradesh'), findsOneWidget);
    });

    testWidgets('broken data shows a notice; no data shows nothing', (
      tester,
    ) async {
      await _pump(
        tester,
        const Column(
          children: [
            QuestionVisualRenderer(visual: null, broken: true),
            QuestionVisualRenderer(visual: null),
          ],
        ),
      );
      expect(find.byKey(const ValueKey('visual-unavailable')), findsOneWidget);
      expect(find.textContaining('could not be shown'), findsOneWidget);
    });

    testWidgets('screen readers get every value', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        QuestionVisualRenderer(
          visual: QuestionVisual.tryParse(fixtures['bar']),
        ),
      );
      expect(
        find.bySemanticsLabel(
          RegExp(r'Bar chart: Annual Sales\. Sales: 2022 120, 2023 150'),
        ),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  testWidgets(
    'the test card (practice + full-length CBT) and the review card show the same chart with one renderer',
    (tester) async {
      final q = PracticeQuestion.fromJson({
        'id': 'q1',
        'topicId': 't',
        'topicName': 'Data Interpretation',
        'question': 'Study the bar graph. By what percent did sales rise?',
        'options': ['50%', '40%', '45%', '60%'],
        'visual': fixtures['bar'],
      });
      final r = QuestionReview.fromJson({
        'questionId': 'q1',
        'topicId': 't',
        'topicName': 'Data Interpretation',
        'question': q.text,
        'options': q.options,
        'correctIndex': 0,
        'selectedIndex': 1,
        'explanation': 'Sales rose from 120 to 180: 60 / 120 = 50%.',
        'visual': fixtures['bar'],
      });
      await _pump(
        tester,
        Column(
          children: [
            PracticeQuestionCard(
              question: q,
              number: 1,
              selected: null,
              onSelect: (_) {},
            ),
            ReviewQuestionCard(review: r, number: 1),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(QuestionVisualRenderer), findsNWidgets(2));
      expect(find.text('Annual Sales'), findsNWidgets(2));
      final shown = tester
          .widgetList<QuestionVisualRenderer>(
            find.byType(QuestionVisualRenderer),
          )
          .map((w) => w.visual!.toJson())
          .toList();
      expect(shown[0], shown[1], reason: 'review = what the student saw');
      // The chart sits between the question and the options.
      final qy = tester.getTopLeft(find.text(q.text).first).dy;
      final cy = tester
          .getTopLeft(find.byKey(const ValueKey('visual-bar')).first)
          .dy;
      final oy = tester.getTopLeft(find.text('50%').first).dy;
      expect(qy < cy && cy < oy, isTrue);
      // The answer key matches the chart: (180 − 120) / 120 = 50 %.
      final d = r.visual!.series.first.data;
      expect(
        r.options[r.correctIndex],
        '${((d[3] - d[0]) / d[0] * 100).round()}%',
      );
    },
  );

  testWidgets('legacy text-only question: no chart, card unchanged', (
    tester,
  ) async {
    final q = PracticeQuestion.fromJson({
      'id': 'q2',
      'topicId': 't',
      'topicName': 'Maths',
      'question': 'What is 2 + 2?',
      'options': ['4', '3', '5', '6'],
    });
    await _pump(
      tester,
      PracticeQuestionCard(
        question: q,
        number: 2,
        selected: 0,
        onSelect: (_) {},
      ),
    );
    expect(find.byType(QuestionVisualRenderer), findsNothing);
    expect(find.text('What is 2 + 2?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
