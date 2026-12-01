import '../../../core/network/api_client.dart';
import '../../question_generator/domain/generated_question.dart';
import '../../practice_test/domain/practice_models.dart';
import '../domain/mock_test_models.dart';

/// In-memory mock tests for `flutter test` / USE_MOCK_BACKEND: a small
/// shared bank (two subjects, one verified pattern). Same rules as the
/// backend: never a silently smaller test, no answers in the session.
class MockMockTestRepository implements MockTestRepository {
  MockMockTestRepository({
    this.latency = const Duration(milliseconds: 120),
    this.perChapter = 12,
  });

  final Duration latency;

  /// Approved questions per chapter (per level: a third each).
  final int perChapter;

  final Map<String, TestProgress> saved = {};
  final List<String> reports = [];
  int _seq = 0;

  static const _subjects = {
    'quant': ('Quantitative Aptitude', ['percentage', 'average']),
    'reasoning': ('Reasoning', ['coding_decoding', 'series']),
  };

  QuestionCount get _chapterCount => QuestionCount(
    total: perChapter,
    easy: perChapter ~/ 3,
    medium: perChapter - 2 * (perChapter ~/ 3),
    hard: perChapter ~/ 3,
  );

  @override
  Future<MockDashboard> dashboard(String examId, String language) async {
    await Future<void>.delayed(latency);
    final subjects = [
      for (final MapEntry(key: id, value: (name, chapters))
          in _subjects.entries)
        MockSubject(
          id: id,
          name: name,
          available: QuestionCount(
            total: _chapterCount.total * chapters.length,
            easy: _chapterCount.easy * chapters.length,
            medium: _chapterCount.medium * chapters.length,
            hard: _chapterCount.hard * chapters.length,
          ),
          chapters: [
            for (final c in chapters)
              MockChapter(id: '$id.$c', name: c, available: _chapterCount),
          ],
        ),
    ];
    return MockDashboard(
      examId: examId,
      examName: 'Mock Exam',
      categoryId: 'ssc',
      subjects: subjects,
      totalAvailable: subjects.fold(0, (n, s) => n + s.available.total),
      patterns: [
        ExamPattern(
          id: '$examId:tier_i',
          stage: 'Tier-I',
          available: true,
          durationMinutes: 20,
          totalQuestions: 20,
          totalMarks: 40,
          sections: [
            for (final s in subjects)
              PatternSection(
                name: s.name,
                subjectId: s.id,
                questions: 10,
                marksPerQuestion: 2,
                negativePerQuestion: 0.5,
                available: s.available.total,
              ),
          ],
        ),
      ],
    );
  }

  @override
  Future<PracticeSession> start(MockStartRequest r) async {
    await Future<void>.delayed(latency);
    final dash = await dashboard(r.examId, r.language);
    int available;
    int count;
    if (r.kind == MockKind.full) {
      available = dash.patterns.first.sections.fold(
        0,
        (n, s) => n + s.available,
      );
      count = dash.patterns.first.totalQuestions!;
    } else {
      final chapters = r.topicIds.isNotEmpty
          ? r.topicIds.length
          : r.subjectIds.fold<int>(
              0,
              (n, id) => n + (_subjects[id]?.$2.length ?? 0),
            );
      available = chapters * _chapterCount.forLevel(r.difficulty);
      count = r.count ?? 25;
    }
    if (available < count && !(r.acceptAvailable && r.kind != MockKind.full)) {
      throw ApiException(
        'Only $available approved questions match.',
        statusCode: 409,
        code: 'MOCK_INSUFFICIENT',
        details: {'available': available, 'requested': count},
      );
    }
    final n = available < count ? available : count;
    final topic = r.topicIds.isNotEmpty ? r.topicIds.first : 'quant.percentage';
    return PracticeSession(
      sessionId: 'mock_${_seq++}',
      setId: 'mockset_$_seq',
      examId: r.examId,
      examName: dash.examName,
      subjects: const ['Quantitative Aptitude'],
      topics: [topic],
      difficulty: Difficulty.medium,
      requestedCount: n,
      timeLimit: Duration(minutes: r.durationMinutes ?? n),
      questionSource: QuestionSource.bank,
      mock: MockInfo(
        kind: r.kind,
        totalMarks: n * 2.0,
        sections: [MockSection(name: 'Quantitative Aptitude', questions: n)],
      ),
      questions: [
        for (var i = 0; i < n; i++)
          PracticeQuestion(
            id: 'mq$i',
            topicId: topic,
            topicName: topic,
            subjectName: 'Quantitative Aptitude',
            text: 'Mock question ${i + 1}?',
            options: const ['A', 'B', 'C', 'D'],
            marks: 2,
            negative: 0.5,
          ),
      ],
    );
  }

  @override
  Future<PracticeSession> resume(String sessionId) => start(
    const MockStartRequest(
      examId: 'ssc_cgl',
      kind: MockKind.custom,
      language: 'en',
      subjectIds: ['quant'],
      count: 5,
    ),
  );

  @override
  Future<void> saveProgress(String sessionId, TestProgress progress) async {
    saved[sessionId] = progress;
  }

  @override
  Future<void> report({
    required String sessionId,
    required String questionId,
    required ReportReason reason,
  }) async {
    reports.add('$sessionId/$questionId/${reason.json}');
  }
}
