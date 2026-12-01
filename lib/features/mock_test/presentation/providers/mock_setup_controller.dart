import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../library/presentation/providers/library_providers.dart';
import '../../../practice_test/domain/practice_models.dart';
import '../../domain/mock_test_models.dart';
import 'mock_test_providers.dart';

/// Choices on the Subject / Chapter / Custom setup screen.
@immutable
class MockSetup {
  const MockSetup({
    required this.kind,
    this.subjectIds = const [],
    this.topicIds = const [],
    this.difficulty = MockDifficulty.mixed,
    this.count = 25,
    this.durationMinutes = 25,
  });

  final MockKind kind;
  final List<String> subjectIds;
  final List<String> topicIds;
  final MockDifficulty difficulty;
  final int count;
  final int durationMinutes;

  MockSetup copyWith({
    List<String>? subjectIds,
    List<String>? topicIds,
    MockDifficulty? difficulty,
    int? count,
    int? durationMinutes,
  }) => MockSetup(
    kind: kind,
    subjectIds: subjectIds ?? this.subjectIds,
    topicIds: topicIds ?? this.topicIds,
    difficulty: difficulty ?? this.difficulty,
    count: count ?? this.count,
    durationMinutes: durationMinutes ?? this.durationMinutes,
  );

  /// Approved questions matching these choices (from the dashboard counts).
  int available(MockDashboard d) {
    final chapters = <MockChapter>[
      for (final s in d.subjects)
        for (final c in s.chapters)
          if (topicIds.contains(c.id) ||
              (topicIds.isEmpty && subjectIds.contains(s.id)) ||
              (kind == MockKind.custom &&
                  subjectIds.contains(s.id) &&
                  !s.chapters.any((x) => topicIds.contains(x.id))))
            c,
    ];
    return chapters
        .fold(const QuestionCount(), (a, c) => a + c.available)
        .forLevel(difficulty);
  }

  /// Enough has been chosen for this kind of test.
  bool get complete => switch (kind) {
    MockKind.subject => subjectIds.length == 1,
    MockKind.chapter => topicIds.length == 1,
    MockKind.custom => subjectIds.isNotEmpty || topicIds.isNotEmpty,
    MockKind.full => true,
  };

  MockStartRequest toRequest(MockScope scope) => MockStartRequest(
    examId: scope.examId,
    kind: kind,
    language: scope.language,
    subjectIds: kind == MockKind.chapter ? const [] : subjectIds,
    topicIds: kind == MockKind.subject ? const [] : topicIds,
    difficulty: difficulty,
    count: count,
    durationMinutes: kind == MockKind.custom ? durationMinutes : null,
  );
}

class MockSetupController extends Notifier<MockSetup> {
  MockSetupController(this.kind);
  final MockKind kind;

  @override
  MockSetup build() => MockSetup(kind: kind);

  /// Subject / chapter tests: one subject; custom: toggles.
  void toggleSubject(String id, MockSubject subject) {
    if (kind == MockKind.custom) {
      final ids = [...state.subjectIds];
      if (!ids.remove(id)) ids.add(id);
      // Unselecting a subject drops its chapters.
      final chapterIds = subject.chapters.map((c) => c.id).toSet();
      state = state.copyWith(
        subjectIds: ids,
        topicIds: ids.contains(id)
            ? state.topicIds
            : state.topicIds.where((t) => !chapterIds.contains(t)).toList(),
      );
    } else {
      state = state.copyWith(subjectIds: [id], topicIds: const []);
    }
  }

  void toggleChapter(String id) {
    if (kind == MockKind.chapter) {
      state = state.copyWith(topicIds: [id]);
      return;
    }
    final ids = [...state.topicIds];
    if (!ids.remove(id)) ids.add(id);
    state = state.copyWith(topicIds: ids);
  }

  void setDifficulty(MockDifficulty d) => state = state.copyWith(difficulty: d);
  void setCount(int n) => state = state.copyWith(count: n);
  void setDuration(int m) => state = state.copyWith(durationMinutes: m);
}

final mockSetupProvider = NotifierProvider.autoDispose
    .family<MockSetupController, MockSetup, MockKind>(MockSetupController.new);

/// Starting a mock test (or resuming one). The screen pushes the test on success.
class MockStartController extends Notifier<AsyncValue<PracticeSession?>> {
  @override
  AsyncValue<PracticeSession?> build() => const AsyncData(null);

  Future<PracticeSession?> start(MockStartRequest request) => _run(
    () => ref.read(mockTestRepositoryProvider).start(request),
    newSet: true,
  );

  Future<PracticeSession?> resume(String sessionId) =>
      _run(() => ref.read(mockTestRepositoryProvider).resume(sessionId));

  Future<PracticeSession?> _run(
    Future<PracticeSession> Function() call, {
    bool newSet = false,
  }) async {
    if (state.isLoading) return null;
    state = const AsyncLoading();
    try {
      final session = await call();
      if (!ref.mounted) return null;
      state = AsyncData(session);
      // A new mock set was saved to the Library.
      if (newSet) ref.read(libraryRevisionProvider.notifier).bump();
      return session;
    } on Object catch (e, st) {
      if (ref.mounted) state = AsyncError(e, st);
      return null;
    }
  }

  void reset() => state = const AsyncData(null);
}

final mockStartProvider =
    NotifierProvider.autoDispose<
      MockStartController,
      AsyncValue<PracticeSession?>
    >(MockStartController.new);
