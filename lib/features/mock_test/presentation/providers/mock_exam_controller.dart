import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../practice_test/domain/practice_models.dart';
import '../../../practice_test/domain/practice_result.dart';
import '../../../practice_test/presentation/providers/practice_providers.dart';
import 'mock_test_providers.dart';

/// CBT palette states (labelled + symbol in the UI, never colour alone).
enum CbtStatus { notVisited, notAnswered, answered, marked, answeredMarked }

/// Monotonic elapsed-time source of the exam clock. Overridden in tests.
final examStopwatchProvider = Provider<Stopwatch Function()>(
  (_) => Stopwatch.new,
);

/// Question index range of one section: [start, end).
typedef SectionRange = ({int start, int end});

@immutable
class MockExamState {
  const MockExamState({
    required this.session,
    required this.current,
    required this.answers,
    required this.marked,
    required this.visited,
    required this.remaining,
    this.sectionIndex,
    this.sectionRemaining,
    this.timeUp = false,
    this.submitting = false,
    this.result,
    this.submitError,
    this.saveFailed = false,
    this.closed = false,
  });

  final PracticeSession session;
  final int current;
  final Map<String, int> answers;
  final Set<String> marked;
  final Set<String> visited;

  /// Whole-test time left (server deadline).
  final Duration remaining;

  /// Sectional-timed tests: the open section and its time left.
  final int? sectionIndex;
  final Duration? sectionRemaining;

  final bool timeUp;
  final bool submitting;
  final PracticeResult? result;
  final Object? submitError;

  /// Last autosave did not reach the server (offline); retried automatically.
  final bool saveFailed;

  /// The server says this test is already submitted / closed.
  final bool closed;

  int get total => session.questions.length;
  PracticeQuestion get question => session.questions[current];
  int? get selected => answers[question.id];
  bool get isMarked => marked.contains(question.id);
  bool get locked => submitting || result != null || closed;

  int get answeredCount => answers.length;
  int get markedCount => marked.length;
  int get notVisitedCount =>
      session.questions.where((q) => !visited.contains(q.id)).length;
  int get notAnsweredCount => total - answeredCount - notVisitedCount;

  CbtStatus statusAt(int i) {
    final id = session.questions[i].id;
    final answered = answers.containsKey(id);
    if (marked.contains(id)) {
      return answered ? CbtStatus.answeredMarked : CbtStatus.marked;
    }
    if (answered) return CbtStatus.answered;
    return visited.contains(id) ? CbtStatus.notAnswered : CbtStatus.notVisited;
  }

  MockExamState copyWith({
    int? current,
    Map<String, int>? answers,
    Set<String>? marked,
    Set<String>? visited,
    Duration? remaining,
    int? sectionIndex,
    Duration? sectionRemaining,
    bool? timeUp,
    bool? submitting,
    PracticeResult? result,
    Object? submitError,
    bool clearError = false,
    bool? saveFailed,
    bool? closed,
  }) => MockExamState(
    session: session,
    current: current ?? this.current,
    answers: answers ?? this.answers,
    marked: marked ?? this.marked,
    visited: visited ?? this.visited,
    remaining: remaining ?? this.remaining,
    sectionIndex: sectionIndex ?? this.sectionIndex,
    sectionRemaining: sectionRemaining ?? this.sectionRemaining,
    timeUp: timeUp ?? this.timeUp,
    submitting: submitting ?? this.submitting,
    result: result ?? this.result,
    submitError: clearError ? null : (submitError ?? this.submitError),
    saveFailed: saveFailed ?? this.saveFailed,
    closed: closed ?? this.closed,
  );
}

/// Full-length CBT exam: navigation, palette state, server-owned clock,
/// optional official section timers, autosave and (auto) submit.
///
/// The backend is authoritative: it refuses saves after the deadline, freezes
/// closed sections and scores only what it saved. This controller mirrors
/// those rules so the student sees the same thing the server enforces.
class MockExamController extends Notifier<MockExamState> {
  MockExamController(this.session);

  final PracticeSession session;
  late final Stopwatch _clock;
  Timer? _ticker;
  Timer? _debounce;
  Timer? _retry;
  bool _dirty = false;
  Future<void>? _saving;

  /// Server-time anchor: elapsed exam time when this session JSON was made.
  late final Duration _elapsedAtLoad;
  late final Duration _limit;
  late final List<SectionRange> _ranges;
  late final List<Duration> _sectionEnds;

  static const _debounceDelay = Duration(milliseconds: 1500);

  @override
  MockExamState build() {
    _clock = ref.read(examStopwatchProvider)()..start();
    ref.onDispose(() {
      _ticker?.cancel();
      _retry?.cancel();
      if (_debounce?.isActive ?? false) {
        _debounce!.cancel();
        _send(); // leaving mid-test: save once more so it can be resumed
      }
    });

    final c = session.clock;
    _limit = session.timeLimit ?? Duration.zero;
    if (c != null) {
      _elapsedAtLoad = _limit - Duration(seconds: c.remainingSeconds);
    } else {
      // Older sessions without a server clock: resume from the saved time left.
      final left = session.progress?.remainingSeconds;
      _elapsedAtLoad = left == null
          ? Duration.zero
          : _limit - Duration(seconds: left);
    }

    var start = 0;
    _ranges = [];
    for (final s in session.mock?.sections ?? const <MockSection>[]) {
      final end = (start + s.questions).clamp(0, session.questions.length);
      _ranges.add((start: start, end: end));
      start = end;
    }
    if (_ranges.isEmpty || start < session.questions.length) {
      _ranges
        ..clear()
        ..add((start: 0, end: session.questions.length));
    }
    var acc = Duration.zero;
    _sectionEnds = [
      for (final s in session.mock?.sections ?? const <MockSection>[])
        acc += Duration(minutes: s.minutes ?? 0),
    ];

    final saved = session.progress;
    final ids = session.questions.map((q) => q.id).toSet();
    final timing = _timing();
    var current = (saved?.current ?? 0).clamp(0, session.questions.length - 1);
    if (timing.section != null) {
      final r = _ranges[timing.section!];
      if (current < r.start || current >= r.end) current = r.start;
    }
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    final initial = MockExamState(
      session: session,
      current: current,
      answers: {
        for (final e in (saved?.answers ?? const <String, int>{}).entries)
          if (ids.contains(e.key)) e.key: e.value,
      },
      marked: (saved?.marked ?? const <String>{}).intersection(ids),
      visited: {
        ...(saved?.visited ?? const <String>{}).intersection(ids),
        if (session.questions.isNotEmpty) session.questions[current].id,
      },
      remaining: timing.remaining,
      sectionIndex: timing.section,
      sectionRemaining: timing.sectionRemaining,
      timeUp: timing.remaining == Duration.zero,
    );
    // Opened after the deadline (e.g. app closed during the test): finish it.
    if (initial.timeUp) Future.microtask(() => submit(auto: true));
    return initial;
  }

  bool get sectional =>
      (session.mock?.sectionalTiming ?? false) &&
      _sectionEnds.length == _ranges.length &&
      _sectionEnds.isNotEmpty;

  /// The open section's question range (whole test when not sectional).
  SectionRange get openRange => sectional && state.sectionIndex != null
      ? _ranges[state.sectionIndex!]
      : (start: 0, end: session.questions.length);

  List<SectionRange> get sectionRanges => List.unmodifiable(_ranges);

  ({Duration remaining, int? section, Duration? sectionRemaining}) _timing() {
    final elapsed = _elapsedAtLoad + _clock.elapsed;
    var remaining = _limit - elapsed;
    if (remaining < Duration.zero) remaining = Duration.zero;
    if (!sectional) {
      return (remaining: remaining, section: null, sectionRemaining: null);
    }
    var i = _sectionEnds.indexWhere((end) => elapsed < end);
    if (i == -1) i = _sectionEnds.length - 1;
    var left = _sectionEnds[i] - elapsed;
    if (left < Duration.zero) left = Duration.zero;
    return (remaining: remaining, section: i, sectionRemaining: left);
  }

  void _tick() {
    if (state.locked || state.timeUp) return;
    final t = _timing();
    final sectionChanged = t.section != null && t.section != state.sectionIndex;
    if (sectionChanged) {
      // Section time over: the next section opens; the closed one is frozen.
      final first = _ranges[t.section!].start;
      state = state.copyWith(
        remaining: t.remaining,
        sectionIndex: t.section,
        sectionRemaining: t.sectionRemaining,
        current: first,
        visited: {...state.visited, session.questions[first].id},
      );
      saveNow();
    } else {
      state = state.copyWith(
        remaining: t.remaining,
        sectionRemaining: t.sectionRemaining,
      );
    }
    if (t.remaining == Duration.zero) {
      _ticker?.cancel();
      state = state.copyWith(timeUp: true);
      submit(auto: true); // official time is over: no confirmation
    } else if (t.remaining.inSeconds % 30 == 0 && _dirty) {
      saveNow();
    }
  }

  // ── Answer & navigation ────────────────────────────────────────────────

  bool _editable(int index) {
    if (state.locked || state.timeUp) return false;
    final r = openRange;
    return index >= r.start && index < r.end;
  }

  void select(int option) {
    if (!_editable(state.current)) return;
    state = state.copyWith(
      answers: {...state.answers, state.question.id: option},
    );
    _changed();
  }

  /// Removes the answer; the review mark stays as it is.
  void clearResponse() {
    if (!_editable(state.current) || state.selected == null) return;
    state = state.copyWith(
      answers: {...state.answers}..remove(state.question.id),
    );
    _changed();
  }

  /// Marks / unmarks the current question for review; the answer is kept.
  void toggleMark() {
    if (!_editable(state.current)) return;
    final id = state.question.id;
    final marked = {...state.marked};
    if (!marked.remove(id)) marked.add(id);
    state = state.copyWith(marked: marked);
    _changed();
  }

  bool get canGoPrevious => state.current > openRange.start;
  bool get canGoNext => state.current < openRange.end - 1;

  /// Moves to [index] inside the open section (the whole test when not sectional).
  void goTo(int index) {
    if (!_editable(index)) return;
    state = state.copyWith(
      current: index,
      visited: {...state.visited, session.questions[index].id},
    );
    _changed();
  }

  void previous() {
    if (canGoPrevious) goTo(state.current - 1);
  }

  void next() {
    if (canGoNext) goTo(state.current + 1);
  }

  /// Saves at once (no debounce), then moves on.
  void saveAndNext() {
    if (state.locked) return;
    next();
    saveNow();
  }

  // ── Autosave ───────────────────────────────────────────────────────────

  void _changed() {
    _dirty = true;
    _debounce?.cancel();
    _debounce = Timer(_debounceDelay, saveNow);
  }

  /// Sends the latest state now (also called when the app goes to background).
  Future<void> saveNow() {
    _debounce?.cancel();
    if (!_dirty || state.result != null || state.closed) {
      return _saving ?? Future.value();
    }
    return _send();
  }

  Future<void> _send() {
    final prev = _saving ?? Future<void>.value();
    final next = prev.then((_) async {
      if (!_dirty) return;
      _dirty = false;
      final st = state;
      try {
        await ref
            .read(mockTestRepositoryProvider)
            .saveProgress(
              session.sessionId,
              TestProgress(
                answers: st.answers,
                marked: st.marked,
                visited: st.visited,
                current: st.current,
                remainingSeconds: st.remaining.inSeconds,
              ),
            );
        _retry?.cancel();
        if (ref.mounted && state.saveFailed) {
          state = state.copyWith(saveFailed: false);
        }
      } on ApiException catch (e) {
        if (!ref.mounted) return;
        if (e.code == 'MOCK_EXPIRED') {
          // The server says time is over: submit what it saved.
          state = state.copyWith(timeUp: true);
          unawaited(submit(auto: true));
        } else if (e.code == 'MOCK_CLOSED') {
          state = state.copyWith(closed: true);
        } else {
          _failed();
        }
      } on Object {
        if (ref.mounted) _failed();
      }
    });
    _saving = next;
    return next;
  }

  void _failed() {
    _dirty = true; // keep the answers; try again shortly
    state = state.copyWith(saveFailed: true);
    _retry?.cancel();
    _retry = Timer(const Duration(seconds: 5), saveNow);
  }

  // ── Submit ─────────────────────────────────────────────────────────────

  /// Final submission (manual after confirmation, or automatic at time-out).
  /// Idempotent on the server; ignored here while one is in flight.
  Future<void> submit({bool auto = false}) async {
    if (state.submitting || state.result != null) return;
    _ticker?.cancel();
    state = state.copyWith(submitting: true, clearError: true);
    // Make sure the server has the latest answers first (best effort: if the
    // network is down the submit below fails too and the student can retry).
    try {
      await saveNow();
    } on Object {
      // handled by the submit attempt
    }
    final elapsed = _elapsedAtLoad + _clock.elapsed;
    try {
      final result = await ref
          .read(practiceRepositoryProvider)
          .submit(
            PracticeSubmission(
              sessionId: session.sessionId,
              answers: state.answers,
              timeTaken: elapsed > _limit && _limit > Duration.zero
                  ? _limit
                  : elapsed,
              autoSubmitted: auto,
            ),
          );
      if (!ref.mounted) return;
      _retry?.cancel();
      state = state.copyWith(
        submitting: false,
        result: result,
        saveFailed: false,
      );
      ref.read(libraryRevisionProvider.notifier).bump();
    } on Object catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(submitting: false, submitError: e);
      if (!state.timeUp) {
        _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
      }
    }
  }
}

final mockExamProvider = NotifierProvider.autoDispose
    .family<MockExamController, MockExamState, PracticeSession>(
      MockExamController.new,
    );
