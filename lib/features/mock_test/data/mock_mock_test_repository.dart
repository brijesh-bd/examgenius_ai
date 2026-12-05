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
    this.sectionalTiming = false,
    this.failAnalysis = false,
    this.publishedPapers = true,
  });

  /// One admin-published paper on the pattern (false = none published yet).
  final bool publishedPapers;

  /// Paper id sent with each full-length start (null = on-the-fly).
  final List<String?> startedPapers = [];

  /// Papers an admin unpublished after the list was loaded (start → PAPER_UNAVAILABLE).
  final Set<String> unpublishedPapers = {};

  final Duration latency;

  /// Full-length pattern with official section timers (10 min per section).
  final bool sectionalTiming;

  /// Simulates the analysis endpoint being unavailable.
  final bool failAnalysis;

  /// Every full-length test started (for tests: start count / duplicates).
  final List<String> started = [];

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
          sectionalTiming: sectionalTiming,
          sourceTitle: 'Official notice 2026',
          examYear: '2026',
          verifiedOn: '2026-12-04',
          sourceNote: 'Official notice 2026, para 13.8.',
          papers: [
            if (publishedPapers)
              const MockPaper(
                id: 'paper_1',
                title: 'Mock Exam Tier-I — Mock 1',
                totalQuestions: 20,
                totalMarks: 40,
                durationMinutes: 20,
                language: 'en',
              ),
          ],
          sections: [
            for (final s in subjects)
              PatternSection(
                name: s.name,
                subjectId: s.id,
                questions: 10,
                marksPerQuestion: 2,
                negativePerQuestion: 0.5,
                minutes: sectionalTiming ? 10 : null,
                available: s.available.total,
              ),
          ],
        ),
      ],
    );
  }

  /// A full-length session like the backend's: sections in pattern order,
  /// per-question marking, a server clock and no answers.
  PracticeSession _fullSession(MockDashboard dash, MockStartRequest r) {
    final p = dash.patterns.first;
    final now = DateTime.now();
    final limit = Duration(minutes: p.durationMinutes!);
    final id = 'mock_${_seq++}';
    started.add(id);
    startedPapers.add(r.paperId);
    return PracticeSession(
      sessionId: id,
      setId: 'mockset_$_seq',
      examId: r.examId,
      examName: dash.examName,
      subjects: [for (final s in p.sections) s.name],
      topics: const ['quant.percentage', 'reasoning.series'],
      difficulty: Difficulty.medium,
      requestedCount: p.totalQuestions!,
      timeLimit: limit,
      questionSource: QuestionSource.bank,
      clock: MockClock(
        startedAt: now,
        endsAt: now.add(limit),
        serverNow: now,
        remainingSeconds: limit.inSeconds,
        sectionIndex: sectionalTiming ? 0 : null,
      ),
      mock: MockInfo(
        kind: MockKind.full,
        patternId: p.id,
        stage: p.stage,
        sectionalTiming: sectionalTiming,
        patternVersion: 1,
        language: r.language,
        totalMarks: p.totalMarks!,
        sections: [
          for (final s in p.sections)
            MockSection(
              name: s.name,
              subjectId: s.subjectId,
              questions: s.questions,
              minutes: s.minutes,
              marksPerQuestion: s.marksPerQuestion,
              negativePerQuestion: s.negativePerQuestion,
            ),
        ],
      ),
      questions: [
        for (final (si, s) in p.sections.indexed)
          for (var i = 0; i < s.questions; i++)
            PracticeQuestion(
              id: 'q${si}_$i',
              topicId: si == 0 ? 'quant.percentage' : 'reasoning.series',
              topicName: si == 0 ? 'Percentage' : 'Series',
              subjectName: s.name,
              section: s.name,
              text: '${s.name} question ${i + 1}?',
              options: const ['Option A', 'Option B', 'Option C', 'Option D'],
              marks: s.marksPerQuestion,
              negative: s.negativePerQuestion,
            ),
      ],
    );
  }

  @override
  Future<MockAnalysis> analysis(String resultId) async {
    await Future<void>.delayed(latency);
    if (failAnalysis) {
      throw ApiException('Service unavailable', statusCode: 503);
    }
    return const MockAnalysis(
      negativeMarks: 1,
      accuracy: 50,
      attemptRate: 20,
      timeUsedPct: 30,
      subjects: [
        SubjectAnalysis(
          subjectId: 'quant',
          subjectName: 'Quantitative Aptitude',
          total: 10,
          attempted: 4,
          correct: 2,
          incorrect: 2,
          accuracy: 50,
          score: 3,
          maxScore: 20,
        ),
      ],
      weakSubjects: ['quant'],
      strongSubjects: [],
      recommendations: [
        RevisionRecommendation(
          topicId: 'quant.percentage',
          topicName: 'Percentage',
          subjectId: 'quant',
          subjectName: 'Quantitative Aptitude',
          incorrect: 2,
          attempted: 4,
          accuracy: 50,
        ),
      ],
      insights: [AnalysisInsight('LOW_ACCURACY', 50)],
      examId: 'ssc_cgl',
    );
  }

  @override
  Future<PracticeSession> start(MockStartRequest r) async {
    await Future<void>.delayed(latency);
    if (unpublishedPapers.contains(r.paperId)) {
      throw const ApiException(
        'This mock test is not available any more.',
        statusCode: 404,
        code: 'PAPER_UNAVAILABLE',
      );
    }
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
    if (r.kind == MockKind.full) return _fullSession(dash, r);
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
