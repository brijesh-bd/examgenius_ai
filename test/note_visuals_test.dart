import 'package:examgenius_ai/features/study_notes/domain/study_note.dart';
import 'package:examgenius_ai/features/study_notes/presentation/widgets/note_visuals.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Notes prompt v3: heading levels, charts and diagram specifications.
void main() {
  final content = NoteContent.fromJson({
    'overview': 'Data interpretation',
    'explanation': [
      {'level': 1, 'heading': 'Motion', 'body': 'a'},
      {'level': 2, 'heading': 'Speed', 'body': 'b'},
      {'heading': 'Old note', 'body': 'c'},
      {'level': 7, 'heading': 'Too deep', 'body': 'd'},
    ],
    'charts': [
      {
        'type': 'bar',
        'title': 'Sales by year',
        'unit': 'units',
        'labels': ['2021', '2022', '2023'],
        'values': [120, 150, 90],
        'caption': 'Illustrative data',
      },
      {
        'type': 'pie',
        'title': 'Expenses',
        'unit': '%',
        'labels': ['Rent', 'Food'],
        'values': [60, 40],
        'caption': '',
      },
      {
        'type': 'bar',
        'title': 'Broken',
        'labels': ['a', 'b'],
        'values': [1],
      },
    ],
    'diagrams': [
      {
        'title': 'Human eye',
        'kind': 'labelled diagram',
        'parts': [
          {'label': 'Cornea', 'description': 'refracts light'},
          {'label': 'Retina', 'description': 'image forms here'},
        ],
        'explanation': 'Read from front to back.',
      },
    ],
  });

  test(
    'fromJson: levels clamped, mismatched charts dropped, old notes = 1',
    () {
      expect(content.explanation.map((e) => e.level), [1, 2, 1, 3]);
      expect(content.charts.map((c) => c.title), ['Sales by year', 'Expenses']);
      expect(content.charts[1].type, NoteChartType.pie);
      expect(content.diagrams.single.parts.map((p) => p.label), [
        'Cornea',
        'Retina',
      ]);
      // Notes saved before v3 have none of these blocks.
      final old = NoteContent.fromJson({'overview': 'x'});
      expect(old.charts, isEmpty);
      expect(old.diagrams, isEmpty);
    },
  );

  testWidgets('charts and diagram specs render with their data', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                for (final c in content.charts) NoteChartView(c),
                for (final d in content.diagrams) NoteDiagramView(d),
                const NoteLevelHeading('Motion'),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('Sales by year'), findsOneWidget);
    expect(find.text('Illustrative data'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('2022: 150 units')), findsOneWidget);
    // Pie legend shows value and share.
    expect(find.text('60 % (60.0%)'), findsOneWidget);
    expect(find.text('Human eye'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Read from front to back.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
