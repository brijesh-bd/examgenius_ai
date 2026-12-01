import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_config.dart';
import '../../../../localization/settings_providers.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../mock_test/domain/mock_test_models.dart' show ReportReason;
import '../../data/api_learn_repository.dart';
import '../../data/mock_learn_repository.dart';
import '../../domain/learn_models.dart';

final learnRepositoryProvider = Provider<LearnRepository>((ref) {
  if (ref.watch(useMockBackendProvider)) return MockLearnRepository();
  return ApiLearnRepository(ref.watch(apiClientProvider));
});

/// Bumped when an answer / bookmark changes the student's history.
class LearnRevision extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final learnRevisionProvider = NotifierProvider<LearnRevision, int>(
  LearnRevision.new,
);

/// Exam, stage (official stages only) and language on the Practice tab.
@immutable
class LearnScope {
  const LearnScope({required this.examId, required this.language, this.stage});
  final String examId;
  final String language;
  final String? stage;

  @override
  bool operator ==(Object other) =>
      other is LearnScope &&
      other.examId == examId &&
      other.language == language &&
      other.stage == stage;
  @override
  int get hashCode => Object.hash(examId, language, stage);
}

class LearnScopeNotifier extends Notifier<LearnScope> {
  @override
  LearnScope build() => LearnScope(
    examId: ref.read(sessionProvider)?.targetExamId ?? 'rrb_ntpc',
    language: ref.read(localeProvider).languageCode == 'hi' ? 'hi' : 'en',
  );

  // A new exam has its own stages: reset the stage.
  void setExam(String id) =>
      state = LearnScope(examId: id, language: state.language);
  void setLanguage(String l) =>
      state = LearnScope(examId: state.examId, language: l, stage: state.stage);
  void setStage(String? s) => state = LearnScope(
    examId: state.examId,
    language: state.language,
    stage: s,
  );
}

final learnScopeProvider = NotifierProvider<LearnScopeNotifier, LearnScope>(
  LearnScopeNotifier.new,
);

final learnOptionsProvider = FutureProvider.autoDispose
    .family<LearnOptions, LearnScope>((ref, s) {
      ref.watch(learnRevisionProvider);
      return ref
          .watch(learnRepositoryProvider)
          .options(s.examId, s.language, stage: s.stage);
    });

final learnPerformanceProvider = FutureProvider.autoDispose
    .family<LearnPerformance, String>((ref, examId) {
      ref.watch(learnRevisionProvider);
      return ref.watch(learnRepositoryProvider).performance(examId);
    });

@immutable
class LearnSessionState {
  const LearnSessionState({
    required this.session,
    this.index = 0,
    this.pending,
    this.busy = false,
    this.error,
  });
  final LearnSession session;
  final int index;

  /// Option picked for the current question, before "Check answer".
  final int? pending;
  final bool busy;
  final Object? error;

  LearnQuestion get question => session.questions[index];
  LearnFeedback? get feedback => session.feedback[question.id];
  bool get isLast => index == session.questions.length - 1;

  LearnSessionState copyWith({
    LearnSession? session,
    int? index,
    int? pending,
    bool clearPending = false,
    bool? busy,
    Object? error,
  }) => LearnSessionState(
    session: session ?? this.session,
    index: index ?? this.index,
    pending: clearPending ? null : (pending ?? this.pending),
    busy: busy ?? this.busy,
    error: error,
  );
}

/// One learning session: answer → feedback, navigation, bookmarks.
class LearnSessionController extends AsyncNotifier<LearnSessionState> {
  LearnSessionController(this.sessionId);
  final String sessionId;

  LearnRepository get _repo => ref.read(learnRepositoryProvider);

  @override
  Future<LearnSessionState> build() async {
    final s = await _repo.resume(sessionId);
    // Resume at the first unanswered question.
    final i = s.questions.indexWhere((q) => !s.feedback.containsKey(q.id));
    return LearnSessionState(session: s, index: i < 0 ? 0 : i);
  }

  void _set(LearnSessionState Function(LearnSessionState) f) {
    final cur = state.value;
    if (cur != null) state = AsyncData(f(cur));
  }

  void pick(int option) =>
      _set((s) => s.feedback != null ? s : s.copyWith(pending: option));

  void goTo(int i) => _set((s) {
    if (i < 0 || i >= s.session.questions.length) return s;
    return s.copyWith(index: i, clearPending: true);
  });

  Future<void> check() async {
    final s = state.value;
    if (s == null || s.busy || s.pending == null || s.feedback != null) return;
    _set((s) => s.copyWith(busy: true));
    try {
      final fb = await _repo.answer(sessionId, s.question.id, s.pending!);
      if (!ref.mounted) return;
      _set(
        (cur) => cur.copyWith(
          busy: false,
          clearPending: true,
          session: cur.session.copyWith(
            feedback: {...cur.session.feedback, fb.questionId: fb},
          ),
        ),
      );
      ref.read(learnRevisionProvider.notifier).bump();
    } on Object catch (e) {
      if (ref.mounted) _set((cur) => cur.copyWith(busy: false, error: e));
    }
  }

  Future<void> toggleBookmark() async {
    final s = state.value;
    if (s == null) return;
    final id = s.question.id;
    final on = !s.session.bookmarks.contains(id);
    final before = s.session.bookmarks;
    // Optimistic; reverted if the server refuses.
    _set(
      (cur) => cur.copyWith(
        session: cur.session.copyWith(
          bookmarks: on ? {...before, id} : ({...before}..remove(id)),
        ),
      ),
    );
    try {
      await _repo.setBookmark(sessionId, id, on);
      if (ref.mounted) ref.read(learnRevisionProvider.notifier).bump();
    } on Object {
      if (ref.mounted) {
        _set(
          (cur) =>
              cur.copyWith(session: cur.session.copyWith(bookmarks: before)),
        );
      }
      rethrow;
    }
  }

  Future<void> report(ReportReason reason) =>
      _repo.report(sessionId, state.requireValue.question.id, reason);

  Future<void> finish() async {
    await _repo.finish(sessionId);
    if (ref.mounted) ref.read(learnRevisionProvider.notifier).bump();
  }
}

final learnSessionProvider = AsyncNotifierProvider.autoDispose
    .family<LearnSessionController, LearnSessionState, String>(
      LearnSessionController.new,
    );

/// Error codes of `/learn/start` that are situations, not failures.
bool isUnseenExhausted(Object e) =>
    e is ApiException && e.code == 'UNSEEN_EXHAUSTED';
