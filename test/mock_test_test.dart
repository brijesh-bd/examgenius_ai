import 'dart:convert';

import 'package:examgenius_ai/app.dart';
import 'package:examgenius_ai/core/network/api_client.dart';
import 'package:examgenius_ai/core/routes/app_routes.dart';
import 'package:examgenius_ai/core/services/preferences_service.dart';
import 'package:examgenius_ai/l10n/app_localizations.dart';
import 'package:examgenius_ai/features/mock_test/presentation/screens/mock_test_dashboard_screen.dart';
import 'package:examgenius_ai/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:examgenius_ai/core/theme/app_theme.dart';
import 'package:examgenius_ai/features/library/domain/library_models.dart';
import 'package:examgenius_ai/features/mock_test/data/mock_mock_test_repository.dart';
import 'package:examgenius_ai/features/mock_test/domain/mock_test_models.dart';
import 'package:examgenius_ai/features/mock_test/presentation/providers/mock_setup_controller.dart';
import 'package:examgenius_ai/features/mock_test/presentation/providers/mock_test_providers.dart';
import 'package:examgenius_ai/features/practice_test/domain/practice_models.dart';
import 'package:examgenius_ai/features/practice_test/domain/practice_result.dart';
import 'package:examgenius_ai/features/practice_test/presentation/providers/practice_providers.dart';
import 'package:examgenius_ai/features/question_generator/domain/generated_question.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

PracticeSession _mockSession({TestProgress? progress, int n = 4}) =>
    PracticeSession(
      sessionId: 'm1',
      setId: 'set1',
      examId: 'ssc_cgl',
      examName: 'SSC CGL',
      subjects: const ['Quant'],
      topics: const ['Percentage'],
      difficulty: Difficulty.medium,
      requestedCount: n,
      timeLimit: const Duration(minutes: 10),
      mock: const MockInfo(kind: MockKind.full, sections: [], totalMarks: 8),
      progress: progress,
      questions: [
        for (var i = 0; i < n; i++)
          PracticeQuestion(
            id: 'q$i',
            topicId: 't',
            topicName: 'Percentage',
            text: 'Q$i',
            options: const ['a', 'b', 'c', 'd'],
            marks: 2,
            negative: 0.5,
          ),
      ],
    );

const _dashJson = {
  'examId': 'ssc_cgl',
  'examName': 'SSC CGL',
  'categoryId': 'ssc',
  'totalAvailable': 60,
  'activeSessionId': null,
  'limits': {'minCount': 5, 'maxCount': 200},
  'patterns': [
    {
      'id': 'ssc_cgl:tier_i',
      'stage': 'Tier-I',
      'available': true,
      'durationMinutes': 60,
      'totalQuestions': 100,
      'totalMarks': 200,
      'source': {'note': 'CGL 2026 notice'},
      'sections': [
        {
          'name': 'Reasoning',
          'subjectId': 'reasoning',
          'questions': 25,
          'marksPerQuestion': 2,
          'negativePerQuestion': 0.5,
          'available': 30,
        },
        {
          'name': 'English',
          'subjectId': 'english',
          'questions': 25,
          'marksPerQuestion': 2,
          'negativePerQuestion': 0.5,
          'available': 10,
        },
      ],
    },
  ],
  'subjects': [
    {
      'id': 'reasoning',
      'name': 'Reasoning',
      'available': {'total': 30, 'easy': 10, 'medium': 10, 'hard': 10},
      'chapters': [
        {
          'id': 'reasoning.series',
          'name': 'Series',
          'available': {'total': 20, 'easy': 5, 'medium': 10, 'hard': 5},
        },
        {
          'id': 'reasoning.coding',
          'name': 'Coding',
          'available': {'total': 10, 'easy': 5, 'medium': 0, 'hard': 5},
        },
      ],
    },
    {
      'id': 'english',
      'name': 'English',
      'available': {'total': 10, 'easy': 4, 'medium': 4, 'hard': 2},
      'chapters': [
        {
          'id': 'english.idioms',
          'name': 'Idioms',
          'available': {'total': 10, 'easy': 4, 'medium': 4, 'hard': 2},
        },
      ],
    },
  ],
  'recent': [
    {
      'id': 'set9',
      'category': 'ssc',
      'examId': 'ssc_cgl',
      'examName': 'SSC CGL',
      'subjects': [],
      'topics': [],
      'difficulty': 'mixed',
      'language': 'en',
      'questionCount': 100,
      'createdAt': '2026-11-30T10:00:00.000Z',
      'kind': 'mock',
      'mockKind': 'full',
      'stats': {'attempts': 1, 'latestScore': 18, 'latestMaxScore': 200},
    },
  ],
  'recentTotal': 1,
};

/// Submits are scored "by the backend" — here a fixed result.
class _FakePractice implements PracticeRepository {
  PracticeSubmission? last;
  @override
  Future<PracticeResult> submit(PracticeSubmission s) async {
    last = s;
    return PracticeResult(
      resultId: 'r1',
      sessionId: s.sessionId,
      examName: 'SSC CGL',
      subjects: const ['Quant'],
      topics: const ['Percentage'],
      difficulty: Difficulty.medium,
      total: 4,
      correct: 1,
      incorrect: 0,
      unattempted: 3,
      score: 2,
      maxScore: 8,
      accuracy: 1,
      timeTaken: const Duration(seconds: 30),
      completedAt: DateTime(2026, 12, 1),
      reviews: const [],
      topicStats: const [],
      mockKind: 'full',
      subjectStats: const [
        SubjectStat(
          subjectId: 'quant',
          subjectName: 'Quant',
          total: 4,
          correct: 1,
          incorrect: 0,
          score: 2,
          maxScore: 8,
        ),
      ],
    );
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  group('models', () {
    test('dashboard JSON: patterns, readiness, counts, recent mock sets', () {
      final d = MockDashboard.fromJson(_dashJson);
      final p = d.patterns.single;
      expect(p.available, isTrue);
      expect(p.ready, isFalse, reason: 'English section has 10 of 25');
      expect(p.sections.first.enough, isTrue);
      expect(
        d.subjects.first.chapters.last.available.forLevel(
          MockDifficulty.medium,
        ),
        0,
      );
      expect(d.recent.single.isMock, isTrue);
      expect(d.recent.single.mockKind, 'full');
    });

    test('practice Library sets stay practice sets', () {
      final s = LibrarySet.fromJson({
        'id': 's',
        'category': 'ssc',
        'examId': 'x',
        'examName': 'X',
        'subjects': [],
        'topics': [],
        'difficulty': 'easy',
        'questionCount': 5,
        'createdAt': '2026-11-30T10:00:00.000Z',
      });
      expect(s.isMock, isFalse);
    });

    test('session/result JSON: mock info, progress, per-question marks, subject stats', () {
      final s = PracticeSession.fromJson({
        'sessionId': 's',
        'examId': 'e',
        'examName': 'E',
        'subjects': [],
        'topics': [],
        'difficulty': 'mixed',
        'requestedCount': 1,
        'timeLimitSeconds': 60,
        'mock': {
          'kind': 'chapter',
          'totalMarks': 2,
          'sections': [
            {'name': 'Quant', 'questions': 1},
          ],
        },
        'progress': {
          'answers': {'q': 1},
          'marked': ['q'],
          'visited': ['q'],
          'current': 0,
          'remainingSeconds': 42,
        },
        'questions': [
          {
            'id': 'q',
            'topicId': 't',
            'topicName': 'T',
            'question': '?',
            'options': ['a', 'b'],
            'marks': 2,
            'negative': 0.5,
            'subjectName': 'Quant',
          },
        ],
      });
      expect(s.isMock, isTrue);
      expect(s.mock!.kind, MockKind.chapter);
      expect(s.progress!.remainingSeconds, 42);
      expect(s.questions.single.marks, 2);
      // Older results (no subjectStats) still parse.
      final r = PracticeResult.fromJson({
        'resultId': 'r',
        'sessionId': 's',
        'examName': 'E',
        'subjects': [],
        'topics': [],
        'difficulty': 'easy',
        'total': 1,
        'correct': 1,
        'incorrect': 0,
        'unattempted': 0,
        'score': 1,
        'maxScore': 1,
        'accuracy': 1,
        'timeTakenSeconds': 5,
        'completedAt': '2026-11-30T10:00:00.000Z',
        'reviews': [],
        'topicStats': [],
      });
      expect(r.subjectStats, isEmpty);
      expect(r.mockKind, isNull);
    });
  });

  group('setup selection', () {
    final d = MockDashboard.fromJson(_dashJson);
    test('subject: whole subject; chapter: one chapter; level counts', () {
      const subject = MockSetup(
        kind: MockKind.subject,
        subjectIds: ['reasoning'],
      );
      expect(subject.complete, isTrue);
      expect(subject.available(d), 30);
      const chapter = MockSetup(
        kind: MockKind.chapter,
        subjectIds: ['reasoning'],
        topicIds: ['reasoning.coding'],
        difficulty: MockDifficulty.medium,
      );
      expect(chapter.available(d), 0);
      expect(
        const MockSetup(
          kind: MockKind.chapter,
          subjectIds: ['reasoning'],
        ).complete,
        isFalse,
      );
    });

    test('custom: chosen chapters narrow their subject; other subjects count whole', () {
      const custom = MockSetup(
        kind: MockKind.custom,
        subjectIds: ['reasoning', 'english'],
        topicIds: ['reasoning.series'],
      );
      expect(custom.available(d), 20 + 10);
      final req = custom.toRequest(
        const MockScope(examId: 'ssc_cgl', language: 'hi'),
      );
      expect(req.toJson()['durationMinutes'], 25);
      expect(req.toJson()['language'], 'hi');
    });

    test('controller: subject switch clears chapters; custom unselect drops its chapters', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final p = mockSetupProvider(MockKind.custom);
      c.listen(p, (_, _) {});
      final reasoning = d.subjects.first;
      c.read(p.notifier).toggleSubject('reasoning', reasoning);
      c.read(p.notifier).toggleChapter('reasoning.series');
      expect(c.read(p).topicIds, ['reasoning.series']);
      c.read(p.notifier).toggleSubject('reasoning', reasoning);
      expect(c.read(p).subjectIds, isEmpty);
      expect(c.read(p).topicIds, isEmpty);
    });
  });

  group('test engine (mock mode)', () {
    test('mark for review, visited, submit any time, autosave + resume', () {
      fakeAsync((async) {
        final repo = MockMockTestRepository(latency: Duration.zero);
        final c = ProviderContainer(
          overrides: [mockTestRepositoryProvider.overrideWithValue(repo)],
        );
        final session = _mockSession();
        final p = practiceTestProvider(session);
        c.listen(p, (_, _) {});
        final ctl = c.read(p.notifier);

        expect(
          c.read(p).canSubmit,
          isTrue,
          reason: 'mock tests submit like the real exam',
        );
        expect(c.read(p).isVisited(0), isTrue);
        expect(c.read(p).isVisited(2), isFalse);
        ctl.select(1);
        ctl.toggleMark();
        ctl.goTo(2);
        expect(c.read(p).isMarked(0), isTrue);
        expect(c.read(p).isVisited(2), isTrue);
        async.elapse(const Duration(seconds: 3));
        final saved = repo.saved['m1']!;
        expect(saved.answers, {'q0': 1});
        expect(saved.marked, {'q0'});
        expect(saved.current, 2);
        expect(saved.remainingSeconds, lessThanOrEqualTo(600));
        c.dispose();

        // Resume: restores answers, marks, position and the time left.
        final c2 = ProviderContainer(
          overrides: [mockTestRepositoryProvider.overrideWithValue(repo)],
        );
        final resumed = _mockSession(
          progress: const TestProgress(
            answers: {'q0': 1, 'gone': 3},
            marked: {'q0'},
            visited: {'q0', 'q2'},
            current: 2,
            remainingSeconds: 300,
          ),
        );
        final p2 = practiceTestProvider(resumed);
        c2.listen(p2, (_, _) {});
        final st = c2.read(p2);
        expect(st.answers, {'q0': 1}, reason: 'unknown ids dropped');
        expect(st.current, 2);
        expect(st.remaining, const Duration(seconds: 300));
        expect(st.isMarked(0), isTrue);
        c2.dispose();
      });
    });

    test('practice sets keep the all-answered submit rule', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final s = _mockSession();
      final practice = PracticeSession(
        sessionId: 'p',
        examId: s.examId,
        examName: s.examName,
        subjects: s.subjects,
        topics: s.topics,
        difficulty: s.difficulty,
        requestedCount: s.requestedCount,
        questions: s.questions,
      );
      final p = practiceTestProvider(practice);
      c.listen(p, (_, _) {});
      expect(c.read(p).canSubmit, isFalse);
    });

    test(
      'mock repository: never a silent smaller test; accept available',
      () async {
        final repo = MockMockTestRepository(
          latency: Duration.zero,
          perChapter: 3,
        );
        const req = MockStartRequest(
          examId: 'ssc_cgl',
          kind: MockKind.subject,
          language: 'en',
          subjectIds: ['quant'],
          count: 25,
        );
        await expectLater(
          repo.start(req),
          throwsA(
            isA<ApiException>()
                .having((e) => e.code, 'code', 'MOCK_INSUFFICIENT')
                .having((e) => e.details['available'], 'available', 6),
          ),
        );
        final s = await repo.start(req.withAcceptAvailable());
        expect(s.questions.length, 6);
        await expectLater(
          repo.start(
            const MockStartRequest(
              examId: 'ssc_cgl',
              kind: MockKind.full,
              language: 'en',
              acceptAvailable: true,
            ),
          ),
          throwsA(isA<ApiException>()),
          reason: 'full-length never accepts fewer questions',
        );
      },
    );
  });

  group('screens', () {
    Future<void> pumpAt(
      WidgetTester tester,
      _FakePractice practice, {
      MockMockTestRepository? repo,
    }) async {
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
          'targetExamId': 'ssc_cgl',
        }),
        'locale_code': 'en',
      });
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            practiceRepositoryProvider.overrideWithValue(practice),
            if (repo != null)
              mockTestRepositoryProvider.overrideWithValue(repo),
          ],
          child: const ExamGeniusApp(),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .push(AppRoutes.mockTests);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'no published paper: the prepared-papers message, no Start, no practice prompt',
      (tester) async {
        await pumpAt(
          tester,
          _FakePractice(),
          repo: MockMockTestRepository(publishedPapers: false),
        );
        final empty = find.byKey(const ValueKey('mock-no-papers'));
        await tester.scrollUntilVisible(
          empty,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          find.textContaining(
            'No approved full-length mock test is currently available',
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('mock-paper-start-paper_1')),
          findsNothing,
        );
        expect(find.text('Generate practice questions'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'paper unpublished after the list loaded: clear message, back to the list, no attempt',
      (tester) async {
        final repo = MockMockTestRepository();
        await pumpAt(tester, _FakePractice(), repo: repo);
        repo.unpublishedPapers.add('paper_1');
        final start = find.byKey(const ValueKey('mock-paper-start-paper_1'));
        await tester.scrollUntilVisible(
          start,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(start);
        await tester.pumpAndSettle();
        final startBtn = find.byKey(const ValueKey('mock-start'));
        await tester.scrollUntilVisible(
          startBtn,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        final ack = find.byKey(const ValueKey('mock-ack'));
        await tester.ensureVisible(ack);
        await tester.pumpAndSettle();
        await tester.tap(ack);
        await tester.pumpAndSettle();
        await tester.ensureVisible(startBtn);
        await tester.pumpAndSettle();
        await tester.tap(startBtn);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('mock-start-yes')));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();
        expect(
          find.text(
            'This mock test is no longer available. The list has been refreshed.',
          ),
          findsOneWidget,
        );
        expect(find.text('Exam instructions'), findsNothing);
        expect(repo.started, isEmpty);
        expect(tester.takeException(), isNull);
      },
    );

    test('paper attempt status parses every server state', () {
      MockPaper p(String? s) => MockPaper.fromJson({
        'id': 'x',
        'title': 't',
        'totalQuestions': 1,
        'durationMinutes': 1,
        'attempt': {'status': s, 'sessionId': 's1', 'resultId': null},
      });
      expect(p('in_progress').status, PaperAttemptStatus.inProgress);
      expect(p('expired').status, PaperAttemptStatus.expired);
      expect(p('completed').status, PaperAttemptStatus.completed);
      expect(p(null).status, PaperAttemptStatus.notAttempted);
      expect(p('in_progress').sessionId, 's1');
    });

    testWidgets(
      'full-length only: dashboard → instructions → confirm → CBT → submit summary → scorecard',
      (tester) async {
        final practice = _FakePractice();
        final repo = MockMockTestRepository();
        await pumpAt(tester, practice, repo: repo);

        // Mock Tests offer only full-length exams (no subject / chapter / custom).
        expect(find.text('Full-Length Mock Test'), findsWidgets);
        expect(find.text('Mock Exam · Tier-I'), findsOneWidget);
        expect(find.text('Subject-Wise Test'), findsNothing);
        expect(find.text('Chapter-Wise Test'), findsNothing);
        expect(find.text('Custom Mock Test'), findsNothing);

        // Only admin-published papers can be started.
        expect(find.text('Mock Exam Tier-I — Mock 1'), findsOneWidget);
        expect(find.textContaining('Not attempted'), findsWidgets);
        final start = find.byKey(const ValueKey('mock-paper-start-paper_1'));
        await tester.scrollUntilVisible(
          start,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(start);
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();

        // Instructions: pattern facts; Start needs the acknowledgement.
        expect(find.text('Exam instructions'), findsOneWidget);
        expect(find.byKey(const ValueKey('mock-paper-title')), findsOneWidget);
        expect(find.text('Subject-wise distribution'), findsOneWidget);
        expect(find.text('Correct answer: +2'), findsOneWidget);
        expect(find.text('Wrong answer: −0.5'), findsOneWidget);
        final startBtn = find.byKey(const ValueKey('mock-start'));
        await tester.scrollUntilVisible(
          startBtn,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(startBtn);
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Are you sure you want to start this Full-Length Mock Test?',
          ),
          findsNothing,
        );

        await tester.tap(find.byKey(const ValueKey('mock-ack')));
        await tester.pumpAndSettle();
        await tester.tap(startBtn);
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Are you sure you want to start this Full-Length Mock Test?',
          ),
          findsOneWidget,
        );
        // Cancel keeps the student on the instructions screen (no test created).
        await tester.tap(find.byKey(const ValueKey('mock-start-cancel')));
        await tester.pumpAndSettle();
        expect(find.text('Exam instructions'), findsOneWidget);

        await tester.tap(startBtn);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('mock-start-yes')));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));

        expect(repo.startedPapers, [
          'paper_1',
        ], reason: 'the published paper id is sent');
        // CBT screen: header, progress and server-clock countdown.
        expect(find.text('Question 1 of 20'), findsOneWidget);
        expect(find.textContaining('Time Remaining: 00:'), findsOneWidget);
        expect(find.text('Quantitative Aptitude question 1?'), findsOneWidget);

        await tester.tap(find.text('Option B'));
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('mock-mark')));
        await tester.pump();
        expect(find.text('Unmark Review'), findsOneWidget);
        // Save & Next keeps the answer and moves on.
        await tester.tap(find.byKey(const ValueKey('mock-save-next')));
        await tester.pump();
        expect(find.text('Question 2 of 20'), findsOneWidget);
        await tester.tap(find.text('Option C'));
        await tester.pump();
        // Clear Response removes the answer only.
        await tester.tap(find.byKey(const ValueKey('mock-clear')));
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('mock-previous')));
        await tester.pump();
        expect(find.text('Question 1 of 20'), findsOneWidget);
        expect(find.text('Unmark Review'), findsOneWidget, reason: 'mark kept');

        // Submit: summary + Continue Test returns to the exam.
        await tester.tap(find.byKey(const ValueKey('mock-submit')));
        await tester.pump(const Duration(milliseconds: 400));
        expect(
          find.textContaining('You will not be able to change your answers'),
          findsOneWidget,
        );
        expect(find.text('Not Visited'), findsWidgets);
        await tester.tap(find.byKey(const ValueKey('mock-continue-test')));
        await tester.pump(const Duration(milliseconds: 400));
        expect(practice.last, isNull);

        await tester.tap(find.byKey(const ValueKey('mock-submit')));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.tap(find.byKey(const ValueKey('mock-final-submit')));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        expect(practice.last!.answers, {'q0_0': 1});
        expect(practice.last!.autoSubmitted, isFalse);
        expect(find.byKey(const ValueKey('mock-final-score')), findsOneWidget);
        expect(
          find.text('2 / 8'),
          findsOneWidget,
          reason: 'server score on the mock scorecard',
        );
      },
    );
  });

  // Regression: with an unfinished test, the Resume card used a ListTile
  // whose trailing full-width (theme) button broke layout → blank, frozen
  // page on device. Rendered with the REAL app theme at phone size.
  testWidgets('dashboard with an unfinished test renders under the app theme', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2344);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final json = {..._dashJson, 'activeSessionId': 'active-1'};
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mockScopeProvider.overrideWith(_FixedScope.new),
          examCatalogProvider.overrideWith((ref) async => const []),
          mockDashboardProvider.overrideWith(
            (ref, s) async => MockDashboard.fromJson(json),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MockTestDashboardScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
    expect(find.text('Unfinished mock test'), findsOneWidget);
    expect(find.text('Resume'), findsOneWidget);
    expect(find.text('Full-Length Mock Test'), findsWidgets);
  });
}

class _FixedScope extends MockScopeNotifier {
  @override
  MockScope build() => const MockScope(examId: 'ssc_cgl', language: 'en');
}
