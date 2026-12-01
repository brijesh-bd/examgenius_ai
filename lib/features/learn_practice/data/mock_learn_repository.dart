import '../../../core/network/api_client.dart';
import '../../mock_test/domain/mock_test_models.dart' show ReportReason;
import '../domain/learn_models.dart';

/// In-app learning practice (tests / USE_MOCK_BACKEND): a small fixed pool per
/// chapter, unseen first, same error codes as the server.
class MockLearnRepository implements LearnRepository {
  MockLearnRepository({this.latency = const Duration(milliseconds: 120)});
  final Duration latency;

  static const _subjects = [
    LearnSubject(
      id: 'quant',
      name: 'Mathematics',
      available: 6,
      topics: [
        LearnTopic(id: 'percentage', name: 'Percentage', available: 3),
        LearnTopic(id: 'average', name: 'Average', available: 3),
      ],
    ),
  ];
  final Map<String, ({String topicId, String q, List<String> o, int a})> _bank =
      {
        for (var i = 0; i < 6; i++)
          'b$i': (
            topicId: i < 3 ? 'percentage' : 'average',
            q: 'Sample question ${i + 1}: what is ${(i + 1) * 10}% of 200?',
            o: ['${(i + 1) * 20}', '${(i + 1) * 10}', '${(i + 1) * 30}', '5'],
            a: 0,
          ),
      };
  final Set<String> _attempted = {};
  final Set<String> _wrong = {};
  final Set<String> _marked = {};
  final Map<String, (List<String> ids, Map<String, LearnFeedback> fb)>
  _sessions = {};
  var _seq = 0;

  @override
  Future<LearnOptions> options(
    String examId,
    String language, {
    String? stage,
  }) async {
    await Future<void>.delayed(latency);
    return LearnOptions(examId: examId, subjects: _subjects);
  }

  @override
  Future<LearnPerformance> performance(String examId) async {
    await Future<void>.delayed(latency);
    final fb = _sessions.values.expand((s) => s.$2.values).toList();
    return LearnPerformance(
      attempts: fb.length,
      correct: fb.where((f) => f.correct).length,
      bookmarked: _marked.length,
    );
  }

  @override
  Future<LearnSession> start(LearnStartRequest r) async {
    await Future<void>.delayed(latency);
    Iterable<String> pool;
    switch (r.mode) {
      case LearnMode.wrong:
        pool = _wrong;
      case LearnMode.bookmarked:
        pool = _marked;
      case LearnMode.weak:
        throw const ApiException(
          'No weak topics yet.',
          statusCode: 409,
          code: 'NO_WEAK_TOPICS',
        );
      case LearnMode.chapter:
        pool = _bank.keys.where((k) => r.topicIds.contains(_bank[k]!.topicId));
      case LearnMode.subject || LearnMode.mixed:
        pool = _bank.keys;
    }
    final all = pool.toList();
    if (all.isEmpty) {
      throw const ApiException(
        'Nothing to practise yet.',
        statusCode: 409,
        code: 'LEARN_EMPTY',
      );
    }
    final revise = r.mode == LearnMode.wrong || r.mode == LearnMode.bookmarked;
    var ids = revise ? all : all.where((k) => !_attempted.contains(k)).toList();
    if (ids.isEmpty && r.allowRepeat) ids = all;
    if (ids.isEmpty) {
      throw const ApiException(
        'All attempted.',
        statusCode: 409,
        code: 'UNSEEN_EXHAUSTED',
      );
    }
    ids = ids.take(r.count).toList();
    final id = 'learn-${_seq++}';
    _sessions[id] = (ids, {});
    return _session(id, shortBy: r.count - ids.length);
  }

  LearnSession _session(String id, {int shortBy = 0}) {
    final (ids, fb) = _sessions[id]!;
    return LearnSession(
      sessionId: id,
      examName: 'Sample exam',
      mode: LearnMode.chapter,
      questions: [
        for (final k in ids)
          LearnQuestion(
            id: k,
            question: _bank[k]!.q,
            options: _bank[k]!.o,
            topicName: _bank[k]!.topicId,
          ),
      ],
      feedback: Map.of(fb),
      bookmarks: {...ids.where(_marked.contains)},
      shortBy: shortBy,
    );
  }

  @override
  Future<LearnSession> resume(String sessionId) async {
    await Future<void>.delayed(latency);
    return _session(sessionId);
  }

  @override
  Future<LearnFeedback> answer(
    String sessionId,
    String questionId,
    int index,
  ) async {
    await Future<void>.delayed(latency);
    final fb = _sessions[sessionId]!.$2;
    final b = _bank[questionId]!;
    return fb[questionId] ??= () {
      _attempted.add(questionId);
      final ok = index == b.a;
      ok ? _wrong.remove(questionId) : _wrong.add(questionId);
      return LearnFeedback(
        questionId: questionId,
        selectedIndex: index,
        correct: ok,
        correctIndex: b.a,
        explanation: 'x% of 200 = 200 × x ÷ 100.',
        steps: const ['Write x% as x/100', 'Multiply by 200'],
      );
    }();
  }

  @override
  Future<void> setBookmark(
    String sessionId,
    String questionId,
    bool value,
  ) async {
    await Future<void>.delayed(latency);
    value ? _marked.add(questionId) : _marked.remove(questionId);
  }

  @override
  Future<void> finish(String sessionId) => Future<void>.delayed(latency);

  @override
  Future<void> report(
    String sessionId,
    String questionId,
    ReportReason reason,
  ) => Future<void>.delayed(latency);
}
