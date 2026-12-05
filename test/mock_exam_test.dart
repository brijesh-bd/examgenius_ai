// Full-length CBT exam controller: server clock, sectional windows, palette
// states, autosave / offline retry, expiry auto-submit, idempotent submit.
import 'package:examgenius_ai/core/network/api_client.dart';
import 'package:examgenius_ai/features/mock_test/domain/mock_test_models.dart';
import 'package:examgenius_ai/features/mock_test/presentation/providers/mock_exam_controller.dart';
import 'package:examgenius_ai/features/mock_test/presentation/providers/mock_test_providers.dart';
import 'package:examgenius_ai/features/practice_test/domain/practice_models.dart';
import 'package:examgenius_ai/features/practice_test/domain/practice_result.dart';
import 'package:examgenius_ai/features/practice_test/presentation/providers/practice_providers.dart';
import 'package:examgenius_ai/features/question_generator/domain/generated_question.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Stopwatch driven by fake_async time (monotonic, like the real one).
class _FakeStopwatch implements Stopwatch {
  _FakeStopwatch(this._now);
  final Duration Function() _now;
  Duration? _startedAt;

  @override
  void start() => _startedAt ??= _now();
  @override
  Duration get elapsed => _startedAt == null ? Duration.zero : _now() - _startedAt!;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Repo implements MockTestRepository {
  final saves = <TestProgress>[];
  Object? failWith;

  @override
  Future<void> saveProgress(String sessionId, TestProgress progress) async {
    if (failWith != null) throw failWith!;
    saves.add(progress);
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Practice implements PracticeRepository {
  final submits = <PracticeSubmission>[];
  Object? failWith;

  @override
  Future<PracticeResult> submit(PracticeSubmission s) async {
    submits.add(s);
    if (failWith != null) throw failWith!;
    return PracticeResult(
      resultId: 'r1',
      sessionId: s.sessionId,
      examName: 'SSC CGL',
      subjects: const [],
      topics: const [],
      difficulty: Difficulty.medium,
      total: 4,
      correct: 0,
      incorrect: 0,
      unattempted: 4,
      score: 0,
      maxScore: 8,
      accuracy: 0,
      timeTaken: s.timeTaken,
      completedAt: DateTime(2026, 12, 4),
      reviews: const [],
      topicStats: const [],
      mockKind: 'full',
    );
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// 4 questions in 2 sections (A: q0,q1 · B: q2,q3); 20 min total.
PracticeSession _session({
  bool sectional = false,
  int remainingSeconds = 1200,
  TestProgress? progress,
}) {
  final now = DateTime.utc(2026, 12, 4, 10);
  return PracticeSession(
    sessionId: 's1',
    setId: 'set1',
    examId: 'ssc_cgl',
    examName: 'SSC CGL',
    subjects: const ['A', 'B'],
    topics: const ['t'],
    difficulty: Difficulty.medium,
    requestedCount: 4,
    timeLimit: const Duration(minutes: 20),
    progress: progress,
    clock: MockClock(
      startedAt: now.subtract(Duration(seconds: 1200 - remainingSeconds)),
      endsAt: now.add(Duration(seconds: remainingSeconds)),
      serverNow: now,
      remainingSeconds: remainingSeconds,
    ),
    mock: MockInfo(
      kind: MockKind.full,
      totalMarks: 8,
      sectionalTiming: sectional,
      sections: [
        MockSection(name: 'A', questions: 2, minutes: sectional ? 10 : null),
        MockSection(name: 'B', questions: 2, minutes: sectional ? 10 : null),
      ],
    ),
    questions: [
      for (var i = 0; i < 4; i++)
        PracticeQuestion(
          id: 'q$i',
          topicId: 't',
          topicName: 'T',
          text: 'Q$i',
          options: const ['a', 'b', 'c', 'd'],
          marks: 2,
          negative: 0.5,
        ),
    ],
  );
}

({ProviderContainer c, _Repo repo, _Practice practice}) _setup(FakeAsync async) {
  final repo = _Repo();
  final practice = _Practice();
  final c = ProviderContainer(
    overrides: [
      mockTestRepositoryProvider.overrideWithValue(repo),
      practiceRepositoryProvider.overrideWithValue(practice),
      examStopwatchProvider.overrideWithValue(() => _FakeStopwatch(() => async.elapsed)),
    ],
  );
  return (c: c, repo: repo, practice: practice);
}

void main() {
  test('palette states: not visited → not answered → answered → marked (+answered)', () {
    fakeAsync((async) {
      final t = _setup(async);
      final s = _session();
      final sub = t.c.listen(mockExamProvider(s), (_, _) {});
      final ctl = t.c.read(mockExamProvider(s).notifier);
      var st = t.c.read(mockExamProvider(s));
      expect(st.statusAt(0), CbtStatus.notAnswered); // opened = visited
      expect(st.statusAt(1), CbtStatus.notVisited);

      ctl.select(2);
      expect(t.c.read(mockExamProvider(s)).statusAt(0), CbtStatus.answered);
      ctl.toggleMark();
      expect(t.c.read(mockExamProvider(s)).statusAt(0), CbtStatus.answeredMarked);
      ctl.clearResponse();
      st = t.c.read(mockExamProvider(s));
      expect(st.statusAt(0), CbtStatus.marked, reason: 'clear keeps the review mark');
      expect(st.selected, isNull);

      ctl.saveAndNext();
      st = t.c.read(mockExamProvider(s));
      expect(st.current, 1);
      expect(st.statusAt(1), CbtStatus.notAnswered);
      ctl.goTo(3);
      ctl.next(); // last question: stays
      expect(t.c.read(mockExamProvider(s)).current, 3);
      sub.close();
      t.c.dispose();
    });
  });

  test('countdown comes from the server clock (restored after app restart)', () {
    fakeAsync((async) {
      final t = _setup(async);
      // Reopened with 5 min left on the server; saved client time is ignored.
      final s = _session(
        remainingSeconds: 300,
        progress: const TestProgress(remainingSeconds: 1100, current: 2, answers: {'q0': 1}),
      );
      final sub = t.c.listen(mockExamProvider(s), (_, _) {});
      var st = t.c.read(mockExamProvider(s));
      expect(st.remaining, const Duration(minutes: 5));
      expect(st.current, 2, reason: 'resumes at the saved question');
      expect(st.answers, {'q0': 1});
      async.elapse(const Duration(seconds: 61));
      st = t.c.read(mockExamProvider(s));
      expect(st.remaining, const Duration(seconds: 239));
      sub.close();
      t.c.dispose();
    });
  });

  test('time over → automatic submit without confirmation, once', () {
    fakeAsync((async) {
      final t = _setup(async);
      final s = _session(remainingSeconds: 3);
      final sub = t.c.listen(mockExamProvider(s), (_, _) {});
      t.c.read(mockExamProvider(s).notifier).select(1);
      async.elapse(const Duration(seconds: 5));
      final st = t.c.read(mockExamProvider(s));
      expect(st.timeUp, isTrue);
      expect(st.result, isNotNull);
      expect(t.practice.submits, hasLength(1));
      expect(t.practice.submits.single.autoSubmitted, isTrue);
      expect(t.practice.submits.single.answers, {'q0': 1});
      // The last answers were saved first.
      expect(t.repo.saves.last.answers, {'q0': 1});
      // No more changes after submission.
      t.c.read(mockExamProvider(s).notifier).select(3);
      expect(t.c.read(mockExamProvider(s)).answers, {'q0': 1});
      sub.close();
      t.c.dispose();
    });
  });

  test('opened after the deadline → submitted straight away', () {
    fakeAsync((async) {
      final t = _setup(async);
      final s = _session(remainingSeconds: 0);
      final sub = t.c.listen(mockExamProvider(s), (_, _) {});
      async.flushMicrotasks();
      async.elapse(const Duration(milliseconds: 10));
      expect(t.practice.submits, hasLength(1));
      expect(t.practice.submits.single.autoSubmitted, isTrue);
      sub.close();
      t.c.dispose();
    });
  });

  test('official sectional timing: only the open section; next opens when time is over', () {
    fakeAsync((async) {
      final t = _setup(async);
      final s = _session(sectional: true);
      final sub = t.c.listen(mockExamProvider(s), (_, _) {});
      final ctl = t.c.read(mockExamProvider(s).notifier);
      var st = t.c.read(mockExamProvider(s));
      expect(st.sectionIndex, 0);
      expect(st.sectionRemaining, const Duration(minutes: 10));
      ctl.goTo(2); // section B not open yet
      expect(t.c.read(mockExamProvider(s)).current, 0);
      ctl.goTo(1);
      ctl.next(); // end of section A
      expect(t.c.read(mockExamProvider(s)).current, 1);
      ctl.select(0);

      async.elapse(const Duration(minutes: 10, seconds: 1));
      st = t.c.read(mockExamProvider(s));
      expect(st.sectionIndex, 1);
      expect(st.current, 2, reason: 'moved to the first question of section B');
      ctl.goTo(1); // section A is closed
      expect(t.c.read(mockExamProvider(s)).current, 2);
      expect(t.repo.saves, isNotEmpty, reason: 'saved when the section changed');
      sub.close();
      t.c.dispose();
    });
  });

  test('overall timer: free navigation across sections', () {
    fakeAsync((async) {
      final t = _setup(async);
      final s = _session();
      final sub = t.c.listen(mockExamProvider(s), (_, _) {});
      t.c.read(mockExamProvider(s).notifier).goTo(3);
      expect(t.c.read(mockExamProvider(s)).current, 3);
      expect(t.c.read(mockExamProvider(s)).sectionIndex, isNull);
      sub.close();
      t.c.dispose();
    });
  });

  test('autosave is debounced; offline failures are kept and retried', () {
    fakeAsync((async) {
      final t = _setup(async);
      final s = _session();
      final sub = t.c.listen(mockExamProvider(s), (_, _) {});
      final ctl = t.c.read(mockExamProvider(s).notifier);
      ctl.select(1);
      ctl.select(2);
      async.elapse(const Duration(milliseconds: 1600));
      expect(t.repo.saves, hasLength(1), reason: 'one save for a burst of changes');
      expect(t.repo.saves.single.answers, {'q0': 2});

      t.repo.failWith = const ApiException('offline', isNetwork: true);
      ctl.toggleMark();
      async.elapse(const Duration(milliseconds: 1600));
      expect(t.c.read(mockExamProvider(s)).saveFailed, isTrue);
      expect(t.c.read(mockExamProvider(s)).marked, {'q0'}, reason: 'never discarded');

      t.repo.failWith = null;
      async.elapse(const Duration(seconds: 6));
      expect(t.c.read(mockExamProvider(s)).saveFailed, isFalse);
      expect(t.repo.saves.last.marked, {'q0'});
      sub.close();
      t.c.dispose();
    });
  });

  test('server says MOCK_EXPIRED on save → submit what the server saved', () {
    fakeAsync((async) {
      final t = _setup(async);
      final s = _session();
      final sub = t.c.listen(mockExamProvider(s), (_, _) {});
      t.repo.failWith = const ApiException('time over', statusCode: 409, code: 'MOCK_EXPIRED');
      t.c.read(mockExamProvider(s).notifier).select(1);
      async.elapse(const Duration(seconds: 2));
      expect(t.c.read(mockExamProvider(s)).timeUp, isTrue);
      expect(t.practice.submits.single.autoSubmitted, isTrue);
      sub.close();
      t.c.dispose();
    });
  });

  test('double submit sends one request; a failed submit can be retried', () {
    fakeAsync((async) {
      final t = _setup(async);
      final s = _session();
      final sub = t.c.listen(mockExamProvider(s), (_, _) {});
      final ctl = t.c.read(mockExamProvider(s).notifier);
      t.practice.failWith = const ApiException('down', isNetwork: true);
      ctl.submit();
      ctl.submit();
      async.flushMicrotasks();
      expect(t.practice.submits, hasLength(1));
      expect(t.c.read(mockExamProvider(s)).submitError, isNotNull);
      expect(t.c.read(mockExamProvider(s)).result, isNull);

      t.practice.failWith = null;
      ctl.submit();
      async.flushMicrotasks();
      expect(t.practice.submits, hasLength(2));
      expect(t.c.read(mockExamProvider(s)).result, isNotNull);
      ctl.submit();
      async.flushMicrotasks();
      expect(t.practice.submits, hasLength(2), reason: 'no submit after a result');
      sub.close();
      t.c.dispose();
    });
  });
}
