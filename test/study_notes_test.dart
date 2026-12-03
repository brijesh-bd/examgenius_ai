import 'dart:convert';

import 'package:examgenius_ai/app.dart';
import 'package:examgenius_ai/core/services/preferences_service.dart';
import 'package:examgenius_ai/features/study_notes/data/mock_study_notes_repository.dart';
import 'package:examgenius_ai/features/study_notes/domain/study_note.dart';
import 'package:examgenius_ai/features/study_notes/presentation/providers/study_notes_providers.dart';
import 'package:examgenius_ai/features/study_notes/presentation/screens/notes_studio_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpApp(
  WidgetTester tester,
  MockStudyNotesRepository repo,
) async {
  tester.view.physicalSize = const Size(400, 900) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'onboarding_done': true,
    'session_user': jsonEncode({
      'id': 'u1',
      'name': 'Asha',
      'mobile': '9876543210',
      'email': null,
      'targetExamId': 'rrb_ntpc',
    }),
    'locale_code': 'en',
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        studyNotesRepositoryProvider.overrideWithValue(repo),
      ],
      child: const ExamGeniusApp(),
    ),
  );
  await tester.pump(const Duration(seconds: 2)); // splash
  await tester.pumpAndSettle();
}

/// The notes screen's own list (Home stays mounted underneath).
const _leafA = 'rm.percentage.change.increase_decrease.successive_change';
const _leafB = 'rm.time_work.combined.together.working_together';

Finder get _studioList => find.descendant(
  of: find.byType(NotesStudioScreen),
  matching: find.byType(ListView),
);

/// Home → AI Study Notes (one screen): Railway → RRB NTPC (the student's
/// target, preselected) → Mathematics → Percentage → topic overview.
Future<void> _openCreateNotes(WidgetTester tester) async {
  await tester.tap(find.text('AI Study Notes'));
  await tester.pumpAndSettle();
  // Category and exam chips, the student's exam preselected.
  expect(find.text('Exam category'), findsOneWidget);
  expect(
    tester
        .widget<ChoiceChip>(find.byKey(const ValueKey('cat_railway')))
        .selected,
    isTrue,
  );
  expect(
    tester
        .widget<ChoiceChip>(find.byKey(const ValueKey('exam_rrb_ntpc')))
        .selected,
    isTrue,
  );
  await tester.tap(find.byKey(const ValueKey('subject_quant')));
  await tester.pumpAndSettle();
  // Hierarchical syllabus right here: no Learning Path / concept screens.
  await tester.dragUntilVisible(
    find.text('Percentage').hitTestable(),
    _studioList,
    const Offset(0, -150),
  );
  // A chapter is navigation only: tapping it opens it, selects nothing.
  expect(
    find.byKey(const ValueKey('check_rm.percentage')),
    findsNothing,
    reason: 'chapters have no checkbox',
  );
  await tester.tap(find.text('Percentage'));
  await tester.pumpAndSettle();
  expect(find.text('Topic overview'), findsNothing);
  expect(find.byKey(const Key('selectedLeaf')), findsNothing);
  // Topic and intermediate subtopic have children: navigation only too.
  for (final parent in [
    'rm.percentage.change',
    'rm.percentage.change.increase_decrease',
  ]) {
    expect(find.byKey(ValueKey('check_$parent')), findsNothing, reason: parent);
    await tester.ensureVisible(find.byKey(ValueKey('expand_$parent')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('expand_$parent')));
    await tester.pumpAndSettle();
  }
  // The final-level subtopic is the one selectable item → its overview.
  await tester.ensureVisible(find.byKey(ValueKey('check_$_leafA')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ValueKey('check_$_leafA')));
  await tester.pumpAndSettle();
  expect(find.byKey(const Key('selectedLeaf')), findsOneWidget);
  await tester.dragUntilVisible(
    find.text('Topic overview').hitTestable(),
    _studioList,
    const Offset(0, -200),
  );
  await tester.pumpAndSettle();
  expect(find.text('Topic overview'), findsOneWidget);
  expect(
    find.textContaining('Sample summary (development data)'),
    findsOneWidget,
  );
  // No difficulty or section selectors any more.
  expect(find.text('Exam Standard'), findsNothing);
  expect(find.text('Graphs (where useful)'), findsNothing);
}

void main() {
  test('NoteContent.fromJson reads the backend shape', () {
    final n = StudyNote.fromJson({
      'id': 'n1',
      'category': 'ssc',
      'examId': 'ssc_cgl',
      'examName': 'SSC CGL',
      'subjectId': 'quant',
      'subjectName': 'Quant',
      'topicId': 'quant.percentage',
      'topicName': 'Percentage',
      'language': 'hi',
      'explanationLevel': 'advanced',
      'contentVersion': 1,
      'createdAt': '2026-11-23T10:00:00.000Z',
      'content': {
        'overview': 'o',
        'graphs': [
          {
            'title': 'g',
            'xLabel': 'x',
            'yLabel': 'y',
            'points': [
              {'x': 1, 'y': 2.5},
            ],
            'caption': '',
          },
        ],
        'tables': [
          {
            'title': 't',
            'headers': ['a', 'b'],
            'rows': [
              ['1', '2'],
            ],
          },
        ],
        'mcqs': [
          {
            'question': 'q',
            'options': ['a', 'b', 'c', 'd'],
            'correctIndex': 2,
            'explanation': 'e',
          },
        ],
      },
    });
    expect(n.level, NoteLevel.advanced);
    expect(n.content!.graphs.single.points.single.y, 2.5);
    expect(n.content!.tables.single.rows.single, ['1', '2']);
    expect(n.content!.mcqs.single.correctIndex, 2);
    expect(n.content!.tips, isEmpty);
  });

  test('NotesRequest sends sections in a stable order', () {
    final r = NotesRequest(
      examId: 'rrb_ntpc',
      topicId: 'quant.percentage',
      language: 'en',
      level: NoteLevel.basic,
      sections: {NoteSection.mcqs, NoteSection.explanation},
    );
    expect(r.toJson()['sections'], ['explanation', 'mcqs']);
    expect(r.toJson()['level'], 'basic');
  });

  testWidgets(
    'Home → AI Study Notes → topic → generate → notes with contents',
    (tester) async {
      final repo = MockStudyNotesRepository(
        latency: const Duration(milliseconds: 50),
      );
      await _pumpApp(tester, repo);
      expect(
        find.text('Daily Practice'),
        findsNothing,
      ); // card replaced on Home
      await _openCreateNotes(tester);
      expect(repo.summaryCalls, 1, reason: 'overview only; no notes yet');
      expect(repo.saved, isEmpty);

      await tester.tap(find.text('Generate complete notes'));
      await tester.pump(const Duration(milliseconds: 10));
      // Progress while generating; the selection stays readable.
      expect(find.byKey(const Key('generationProgress')), findsOneWidget);
      await tester.pumpAndSettle();

      expect(repo.saved, hasLength(1));
      expect(
        repo.saved.single.topicId,
        _leafA,
        reason: 'only the selected leaf',
      );
      expect(find.byKey(const Key('noteDocument')), findsOneWidget);
      expect(find.text('Saved to your Library'), findsOneWidget);
      for (final s in [
        'Topic Overview',
        'Detailed Explanation',
        'Formulas & Tables',
      ]) {
        // One continuous page: numbered section headings, nothing to expand.
        expect(find.textContaining(s), findsWidgets);
      }
      expect(find.byIcon(Icons.expand_more_rounded), findsNothing);

      // MCQ answer hidden until asked (older notes; scroll, no contents box).
      await tester.ensureVisible(
        find.textContaining('Important Questions & MCQs').first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Because B1.'), findsNothing);
      await tester.ensureVisible(find.text('Show answer'));
      await tester.tap(find.text('Show answer'));
      await tester.pumpAndSettle();
      expect(find.text('Because B1.'), findsOneWidget);
      // Let the learning-path panel (end of the page) finish loading.
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'single subtopic: one leaf at a time, parents never selectable, notes only for it',
    (tester) async {
      final repo = MockStudyNotesRepository(
        latency: const Duration(milliseconds: 20),
      );
      await _pumpApp(tester, repo);
      await _openCreateNotes(tester); // selects leaf A
      bool checked(String id) =>
          tester.widget<Checkbox>(find.byKey(ValueKey('check_$id'))).value ==
          true;
      // Open Time and Work down to its leaf; no parent has a checkbox.
      await tester.dragUntilVisible(
        find.byKey(const ValueKey('expand_rm.time_work')).hitTestable(),
        _studioList,
        const Offset(0, 150),
      );
      for (final parent in [
        'rm.time_work',
        'rm.time_work.combined',
        'rm.time_work.combined.together',
      ]) {
        expect(find.byKey(ValueKey('check_$parent')), findsNothing);
        await tester.ensureVisible(find.byKey(ValueKey('expand_$parent')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ValueKey('expand_$parent')));
        await tester.pumpAndSettle();
      }
      expect(checked(_leafA), isTrue);
      expect(checked(_leafB), isFalse);

      // Selecting another leaf deselects the first: never two at once.
      await tester.ensureVisible(find.byKey(ValueKey('check_$_leafB')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('check_$_leafB')));
      await tester.pumpAndSettle();
      expect(checked(_leafA), isFalse);
      expect(checked(_leafB), isTrue);
      expect(
        tester
            .widgetList<Checkbox>(find.byType(Checkbox))
            .where((c) => c.value == true),
        hasLength(1),
        reason: 'multiple selections are impossible',
      );
      expect(find.byKey(const Key('selectedLeaf')), findsOneWidget);
      // No batch UI any more.
      expect(find.textContaining('Generate notes for'), findsNothing);
      expect(find.byKey(const Key('notesBatch')), findsNothing);

      await tester.dragUntilVisible(
        find.text('Generate complete notes').hitTestable(),
        _studioList,
        const Offset(0, -150),
      );
      await tester.tap(find.text('Generate complete notes'));
      await tester.pumpAndSettle();
      expect(repo.saved.map((n) => n.topicId), [_leafB]);
      expect(repo.lastRequest?.toJson()['selection'], {
        'subjectId': 'quant',
        'chapterId': 'rm.time_work',
        'topicId': 'rm.time_work.combined',
        'subtopicId': _leafB,
      });
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Clear removes the selection and turns Generate off', (
    tester,
  ) async {
    final repo = MockStudyNotesRepository(
      latency: const Duration(milliseconds: 20),
    );
    await _pumpApp(tester, repo);
    await _openCreateNotes(tester);
    await tester.dragUntilVisible(
      find.text('Clear selection').hitTestable(),
      _studioList,
      const Offset(0, 150),
    );
    await tester.tap(find.text('Clear selection'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('selectedLeaf')), findsNothing);
    expect(
      find.text('Select one final-level subtopic to generate notes'),
      findsOneWidget,
    );
    expect(repo.saved, isEmpty);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('failed generation shows an error and saves nothing', (
    tester,
  ) async {
    final repo = MockStudyNotesRepository(
      latency: const Duration(milliseconds: 50),
      fail: true,
    );
    await _pumpApp(tester, repo);
    await _openCreateNotes(tester);
    await tester.tap(find.text('Generate complete notes'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('generationError')), findsOneWidget);
    expect(find.text('Notes were not generated'), findsOneWidget);
    expect(
      find.text(
        'Nothing was saved and nothing was counted. Your selection is kept.',
      ),
      findsOneWidget,
    );
    // Selection kept: retry is one tap.
    expect(find.text('Generate complete notes'), findsOneWidget);
    expect(find.text('Saved to your Library'), findsNothing);
    expect(find.text('Contents'), findsNothing);
    expect(repo.saved, isEmpty);
  });

  testWidgets(
    "Library: My Study Notes per category, filters, search, open full note",
    (tester) async {
      StudyNote note(
        String id,
        String cat,
        String exam,
        String topic, {
        String lang = "en",
      }) => StudyNote(
        id: id,
        category: cat,
        examId: exam,
        examName: exam.toUpperCase(),
        subjectId: "quant",
        subjectName: "Quant",
        topicId: "quant.$topic",
        topicName: topic,
        language: lang,
        level: NoteLevel.examStandard,
        createdAt: DateTime(2026, 11, 20),
        content: NoteContent(overview: "Overview of $topic."),
      );
      final repo =
          MockStudyNotesRepository(latency: const Duration(milliseconds: 30))
            ..add(note("r1", "railway", "rrb_ntpc", "Railway Topic"))
            ..add(note("s1", "ssc", "ssc_cgl", "Percentage"))
            ..add(note("s2", "ssc", "ssc_cgl", "Ratio", lang: "hi"));
      await _pumpApp(tester, repo);

      await tester.tap(find.text("Library"));
      await tester.pumpAndSettle();
      expect(find.text("My Practice Sets"), findsOneWidget);
      await tester.scrollUntilVisible(find.text("SSC Notes"), 200);
      expect(find.text("My Study Notes"), findsOneWidget);
      expect(find.text("2 notes"), findsOneWidget);
      expect(find.text("1 note"), findsOneWidget);

      await tester.tap(find.text("SSC Notes"));
      await tester.pumpAndSettle();
      expect(find.text("Percentage"), findsOneWidget);
      expect(find.text("Ratio"), findsOneWidget);
      expect(find.text("Railway Topic"), findsNothing); // categories never mix
      expect(find.textContaining("Created"), findsNWidgets(2));

      // Language filter.
      final languageChip = find.widgetWithText(FilterChip, "Language");
      await tester.ensureVisible(languageChip); // filter row scrolls sideways
      await tester.pumpAndSettle();
      await tester.tap(languageChip);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text("हिन्दी"),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text("Ratio"), findsOneWidget);
      expect(find.text("Percentage"), findsNothing);
      await tester.tap(find.text("Clear filters"));
      await tester.pumpAndSettle();

      // Search.
      await tester.enterText(find.byType(TextField), "perc");
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text("Percentage"), findsOneWidget);
      expect(find.text("Ratio"), findsNothing);

      // Open the full note.
      await tester.tap(find.text("Percentage"));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key("noteDocument")), findsOneWidget);
      expect(find.text("Overview of Percentage."), findsOneWidget);
      // Learning path for this note loads in the background (mock syllabus).
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets("Library: empty notes category offers Create notes", (
    tester,
  ) async {
    await _pumpApp(tester, MockStudyNotesRepository(latency: Duration.zero));
    await tester.tap(find.text("Library"));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text("Banking Notes"), 200);
    await tester.tap(find.text("Banking Notes"));
    await tester.pumpAndSettle();
    expect(find.text("No Banking notes yet"), findsOneWidget);
    expect(find.text("Create notes"), findsOneWidget);
  });
}
