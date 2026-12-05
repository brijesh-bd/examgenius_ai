import 'dart:async';
import 'dart:convert';

import 'package:examgenius_ai/app.dart';
import 'package:examgenius_ai/core/network/api_client.dart';
import 'package:examgenius_ai/core/services/preferences_service.dart';
import 'package:examgenius_ai/features/study_notes/data/mock_study_notes_repository.dart';
import 'package:examgenius_ai/features/study_notes/domain/study_note.dart';
import 'package:examgenius_ai/features/study_notes/presentation/providers/study_notes_providers.dart';
import 'package:examgenius_ai/features/study_notes/presentation/screens/notes_studio_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fails the next generation with a server error code (e.g. AI_OVERLOADED).
class _FailOnce extends MockStudyNotesRepository {
  _FailOnce(this.error) : super(latency: const Duration(milliseconds: 20));

  Object? error;
  final requests = <NotesRequest>[];

  @override
  Future<StudyNote> generate(NotesRequest request) async {
    requests.add(request);
    if (error case final e?) {
      error = null;
      throw e;
    }
    return super.generate(request);
  }
}

/// Streams one partial, then waits for [gate] before finishing.
class _Gated extends MockStudyNotesRepository {
  _Gated(this.gate) : super(latency: Duration.zero);

  final Future<void> gate;

  @override
  Stream<NotesStreamEvent> generateStream(
    NotesRequest request, {
    bool regenerate = false,
  }) async* {
    yield const NotesStatus(NotesStage.generating);
    yield const NotesPartial(NoteContent(overview: 'Partial overview so far'));
    await gate;
    final note = await generate(request);
    yield NotesDone(note, 'ai');
  }
}

/// Protocol 2 script: each stream call plays its list — events are yielded,
/// a Future is awaited (a gate the test opens), an Object is thrown.
class _Scripted extends MockStudyNotesRepository {
  _Scripted(this.scripts) : super(latency: Duration.zero);

  final List<List<Object>> scripts;
  int calls = 0;

  @override
  Stream<NotesStreamEvent> generateStream(
    NotesRequest request, {
    bool regenerate = false,
  }) async* {
    final script = scripts[calls++];
    for (final step in script) {
      if (step is NotesStreamEvent) {
        yield step;
      } else if (step is Future) {
        await step;
      } else if (step == #done) {
        yield NotesDone(await generate(request), 'ai');
      } else {
        throw step;
      }
    }
  }
}

/// Streams "generating" and then stays open; records when the app cancels.
class _Endless extends MockStudyNotesRepository {
  _Endless() : super(latency: Duration.zero);

  bool cancelled = false;

  @override
  Stream<NotesStreamEvent> generateStream(
    NotesRequest request, {
    bool regenerate = false,
  }) {
    late final StreamController<NotesStreamEvent> c;
    c = StreamController<NotesStreamEvent>(
      onListen: () => c.add(const NotesStatus(NotesStage.generating)),
      onCancel: () => cancelled = true,
    );
    return c.stream;
  }
}

Map<String, dynamic> _section(int i, {bool diagram = false}) => {
  'level': i == 0 ? 1 : 2,
  'heading': 'Live section $i',
  'body': List.filled(
    6,
    'Sentence $i explains the process in some detail.',
  ).join(' '),
  if (diagram)
    'visuals': [
      {
        'kind': 'diagram',
        'v': 2,
        'title': 'Figure: States',
        'nodes': [
          {'id': 'ready', 'label': 'Ready'},
          {'id': 'running', 'label': 'Running'},
        ],
        'edges': [
          {'from': 'ready', 'to': 'running', 'label': 'Dispatch'},
          {'from': 'running', 'to': 'ready', 'label': 'Interrupt'},
        ],
      },
    ],
};

ScrollPosition _liveScroll(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byKey(const Key('noteDocument')),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position;

Future<void> _pump(WidgetTester tester, MockStudyNotesRepository repo) async {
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
  await tester.tap(find.text('AI Study Notes'));
  await tester.pumpAndSettle();
}

Finder get _list => find.descendant(
  of: find.byType(NotesStudioScreen),
  matching: find.byType(ListView),
);

bool _selected(WidgetTester tester, String key) =>
    tester.widget<ChoiceChip>(find.byKey(ValueKey(key))).selected;

Future<void> _pickPercentage(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('subject_quant')));
  await tester.pumpAndSettle();
  await tester.dragUntilVisible(
    find.text('Percentage').hitTestable(),
    _list,
    const Offset(0, -150),
  );
  // Chapter → topic → subtopic only open (navigation); the final-level
  // subtopic is the one selectable item.
  for (final label in [
    'Percentage',
    'Percentage Change',
    'Increase and Decrease',
    'Successive Percentage Change',
  ]) {
    await tester.dragUntilVisible(
      find.text(label).hitTestable(),
      _list,
      const Offset(0, -100),
    );
    await tester.tap(find.text(label).hitTestable());
    await tester.pumpAndSettle();
  }
}

void main() {
  test('complete request: coverage flag, no sections, exam level', () {
    const r = NotesRequest.complete(
      examId: 'rrb_ntpc',
      topicId: 'rm.percentage',
      language: 'hi',
    );
    expect(r.toJson(), {
      'examId': 'rrb_ntpc',
      'nodeId': 'rm.percentage',
      'language': 'hi',
      'level': 'exam',
      'coverage': 'complete',
    });
  });

  testWidgets('dropped connection: resumes once with the same request — no '
      'second generation, note saved once', (tester) async {
    final repo = MockStudyNotesRepository(latency: Duration.zero)
      ..dropNextStream = true;
    await _pump(tester, repo);
    await _pickPercentage(tester);
    await tester.tap(find.text('Generate complete notes'));
    await tester.pumpAndSettle();
    expect(repo.streamCalls, 2, reason: 'one automatic resume');
    expect(repo.saved, hasLength(1), reason: 'the resume found the saved note');
    expect(find.text('Saved to your Library'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5)); // snackbar timer
  });

  testWidgets('notes appear while being written; real stage text', (
    tester,
  ) async {
    final gate = Completer<void>();
    final repo = _Gated(gate.future);
    await _pump(tester, repo);
    await _pickPercentage(tester);
    await tester.tap(find.text('Generate complete notes'));
    await tester.pump();
    await tester.pump();
    // Partial content is on screen before the notes are finished.
    expect(find.byKey(const Key('liveNotes')), findsOneWidget);
    expect(find.text('Partial overview so far'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('generationStage'))).data,
      'Writing your notes · 1 parts so far',
    );
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Saved to your Library'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('protocol 2: sections appear one by one with their figures; '
      'the reading position is kept; a button offers the new section', (
    tester,
  ) async {
    final g1 = Completer<void>();
    final g2 = Completer<void>();
    final g3 = Completer<void>();
    final repo = _Scripted([
      [
        const NotesStatus(NotesStage.generating),
        const NotesBlock('overview', 0, 'Live overview text'),
        const NotesDraft(0, {
          'level': 1,
          'heading': 'Live section 0',
          'body': 'First finished paragraph.',
        }),
        g1.future,
        NotesBlock('explanation', 0, _section(0, diagram: true)),
        for (var i = 1; i < 4; i++) NotesBlock('explanation', i, _section(i)),
        g2.future,
        for (var i = 4; i < 9; i++) NotesBlock('explanation', i, _section(i)),
        g3.future,
        #done,
      ],
    ]);
    await _pump(tester, repo);
    await _pickPercentage(tester);
    await tester.tap(find.text('Generate complete notes'));
    await tester.pump();
    await tester.pump();
    // Readable before the notes are finished: overview + the draft paragraph.
    expect(find.text('Live overview text'), findsOneWidget);
    expect(find.text('First finished paragraph.'), findsOneWidget);
    expect(find.byKey(const Key('liveWriting')), findsOneWidget);

    g1.complete();
    await tester.pump();
    await tester.pump();
    // The completed section replaced its draft (no duplicate) with its figure.
    expect(find.text('Live section 0'), findsOneWidget);
    expect(find.text('First finished paragraph.'), findsNothing);
    expect(find.byKey(const ValueKey('note-diagram')), findsOneWidget);
    expect(find.text('Overview so far'), findsNothing);

    // The student scrolls up to read; more sections arrive below.
    final pos = _liveScroll(tester);
    pos.jumpTo(120);
    await tester.pump();
    g2.complete();
    await tester.pump();
    await tester.pump();
    expect(
      find.text('Live overview text'),
      findsOneWidget,
      reason: 'never cleared',
    );
    expect(_liveScroll(tester).pixels, 120, reason: 'reading position kept');
    expect(find.byKey(const Key('liveNewSection')), findsOneWidget);
    await tester.tap(find.byKey(const Key('liveNewSection')));
    // The "Writing…" spinner never settles while generating: pump the scroll.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(_liveScroll(tester).pixels, greaterThan(120));
    expect(find.byKey(const Key('liveNewSection')), findsNothing);

    g3.complete();
    await tester.pumpAndSettle();
    expect(find.text('Saved to your Library'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('network drop mid-stream: content stays; the resume replays '
      'blocks without duplicates and finishes', (tester) async {
    final gate = Completer<void>();
    final repo = _Scripted([
      [
        const NotesStatus(NotesStage.generating),
        const NotesBlock('overview', 0, 'Live overview text'),
        NotesBlock('explanation', 0, _section(0)),
        const ApiException('Connection lost', isNetwork: true),
      ],
      [
        const NotesStatus(NotesStage.generating, joined: true),
        const NotesBlock('overview', 0, 'Live overview text'),
        NotesBlock('explanation', 0, _section(0)),
        NotesBlock('explanation', 1, _section(1)),
        gate.future,
        #done,
      ],
    ]);
    await _pump(tester, repo);
    await _pickPercentage(tester);
    await tester.tap(find.text('Generate complete notes'));
    for (var i = 0; i < 6; i++) {
      await tester.pump();
    }
    expect(repo.calls, 2, reason: 'one automatic resume, same request');
    expect(
      find.text('Live section 0'),
      findsOneWidget,
      reason: 'replayed, not duplicated',
    );
    expect(find.text('Live section 1'), findsOneWidget);
    expect(find.text('Live overview text'), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Saved to your Library'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('category chips → exams of that category; a new category clears '
      'the exam, subject and topic', (tester) async {
    await _pump(tester, MockStudyNotesRepository(latency: Duration.zero));
    expect(_selected(tester, 'cat_railway'), isTrue);
    expect(_selected(tester, 'exam_rrb_ntpc'), isTrue);
    await _pickPercentage(tester);
    expect(find.byKey(const Key('topicOverview')), findsOneWidget);

    await tester.dragUntilVisible(
      find.byKey(const ValueKey('cat_banking')).hitTestable(),
      _list,
      const Offset(0, 300),
    );
    await tester.tap(find.byKey(const ValueKey('cat_banking')));
    await tester.pumpAndSettle();
    expect(_selected(tester, 'cat_banking'), isTrue);
    expect(find.byKey(const ValueKey('exam_ibps_po')), findsOneWidget);
    expect(find.byKey(const ValueKey('exam_rrb_ntpc')), findsNothing);
    expect(find.text('Subject'), findsNothing, reason: 'no exam chosen yet');
    expect(find.byKey(const Key('topicOverview')), findsNothing);
    expect(
      find.text('Select one final-level subtopic to generate notes'),
      findsOneWidget,
    );
  });

  testWidgets('overview failure never blocks generating the notes', (
    tester,
  ) async {
    final repo = MockStudyNotesRepository(latency: Duration.zero)
      ..failNextSummary = const ApiException('busy', statusCode: 503);
    await _pump(tester, repo);
    await _pickPercentage(tester);
    await tester.dragUntilVisible(
      find.textContaining('could not be loaded').hitTestable(),
      _list,
      const Offset(0, -200),
    );
    expect(
      find.text(
        'The overview could not be loaded. You can still generate the notes.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Generate complete notes'));
    await tester.pumpAndSettle();
    expect(repo.saved, hasLength(1));
    await tester.pump(const Duration(seconds: 5)); // snackbar timer
  });

  testWidgets('closing the screen while notes are generating cancels the '
      'stream at once (no open connection left behind)', (tester) async {
    final repo = _Endless();
    await _pump(tester, repo);
    await _pickPercentage(tester);
    await tester.tap(find.text('Generate complete notes'));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('generationStage')), findsOneWidget);
    expect(repo.cancelled, isFalse);
    // The whole screen (and its providers) goes away.
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(repo.cancelled, isTrue);
  });

  testWidgets('overloaded AI: specific message, selection kept, retry works', (
    tester,
  ) async {
    final repo = _FailOnce(
      const ApiException('overloaded', statusCode: 503, code: 'AI_OVERLOADED'),
    );
    await _pump(tester, repo);
    await _pickPercentage(tester);
    await tester.tap(find.text('Generate complete notes'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'The AI model is overloaded right now (high demand). '
        'Please try again in a minute.',
      ),
      findsOneWidget,
    );
    expect(repo.saved, isEmpty);

    // Retry: same request object (same idempotency key on the server).
    await tester.tap(find.text('Generate complete notes'));
    await tester.pumpAndSettle();
    expect(repo.saved, hasLength(1));
    expect(identical(repo.requests[0], repo.requests[1]), isTrue);
    expect(repo.requests.last.complete, isTrue);
    expect(find.text('Saved to your Library'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5)); // snackbar timer
  });
}
