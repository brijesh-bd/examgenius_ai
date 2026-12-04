import 'package:flutter/foundation.dart';

import '../../library/domain/library_models.dart';
import '../../practice_test/domain/practice_models.dart';

/// Approved shared-bank questions for a scope (`{ total, easy, medium, hard }`).
@immutable
class QuestionCount {
  const QuestionCount({
    this.total = 0,
    this.easy = 0,
    this.medium = 0,
    this.hard = 0,
  });

  final int total;
  final int easy;
  final int medium;
  final int hard;

  /// Usable questions for a difficulty choice ('mixed' = any level).
  int forLevel(MockDifficulty d) => switch (d) {
    MockDifficulty.mixed => total,
    MockDifficulty.easy => easy,
    MockDifficulty.medium => medium,
    MockDifficulty.hard => hard,
  };

  QuestionCount operator +(QuestionCount o) => QuestionCount(
    total: total + o.total,
    easy: easy + o.easy,
    medium: medium + o.medium,
    hard: hard + o.hard,
  );

  factory QuestionCount.fromJson(Map<String, dynamic> j) => QuestionCount(
    total: (j['total'] as num? ?? 0).toInt(),
    easy: (j['easy'] as num? ?? 0).toInt(),
    medium: (j['medium'] as num? ?? 0).toInt(),
    hard: (j['hard'] as num? ?? 0).toInt(),
  );
}

enum MockDifficulty { mixed, easy, medium, hard }

@immutable
class MockChapter {
  const MockChapter({
    required this.id,
    required this.name,
    required this.available,
  });

  final String id;
  final String name;
  final QuestionCount available;

  factory MockChapter.fromJson(Map<String, dynamic> j) => MockChapter(
    id: j['id'] as String,
    name: j['name'] as String,
    available: QuestionCount.fromJson(j['available'] as Map<String, dynamic>),
  );
}

@immutable
class MockSubject {
  const MockSubject({
    required this.id,
    required this.name,
    required this.available,
    required this.chapters,
  });

  final String id;
  final String name;
  final QuestionCount available;
  final List<MockChapter> chapters;

  factory MockSubject.fromJson(Map<String, dynamic> j) => MockSubject(
    id: j['id'] as String,
    name: j['name'] as String,
    available: QuestionCount.fromJson(j['available'] as Map<String, dynamic>),
    chapters: [
      for (final c in j['chapters'] as List<dynamic>)
        MockChapter.fromJson(c as Map<String, dynamic>),
    ],
  );
}

@immutable
class PatternSection {
  const PatternSection({
    required this.name,
    required this.questions,
    required this.marksPerQuestion,
    required this.negativePerQuestion,
    required this.available,
    this.subjectId,
    this.minutes,
  });

  final String name;
  final String? subjectId;
  final int questions;
  final double marksPerQuestion;
  final double negativePerQuestion;
  final int? minutes;

  /// Approved questions in this section's subject.
  final int available;

  bool get enough => available >= questions;

  factory PatternSection.fromJson(Map<String, dynamic> j) => PatternSection(
    name: j['name'] as String,
    subjectId: j['subjectId'] as String?,
    questions: (j['questions'] as num).toInt(),
    marksPerQuestion: (j['marksPerQuestion'] as num).toDouble(),
    negativePerQuestion: (j['negativePerQuestion'] as num).toDouble(),
    minutes: (j['minutes'] as num?)?.toInt(),
    available: (j['available'] as num? ?? 0).toInt(),
  );
}

/// A full-length exam pattern from the official notification.
@immutable
class ExamPattern {
  const ExamPattern({
    required this.id,
    required this.stage,
    required this.available,
    required this.sections,
    this.durationMinutes,
    this.totalQuestions,
    this.totalMarks,
    this.unavailableReason,
    this.sourceNote = '',
    this.sourceTitle,
    this.sourceUrls = const [],
    this.examYear,
    this.verifiedOn,
    this.version = 1,
    this.sectionalTiming = false,
    this.languages = const ['en', 'hi'],
    this.papers = const [],
  });

  /// Published papers of this stage (Mock Paper Bank), with my attempt status.
  final List<MockPaper> papers;

  /// Official document the figures were read from (null when unverified).
  final String? sourceTitle;
  final List<String> sourceUrls;
  final String? examYear;

  /// ISO date the figures were last checked against the official document.
  final String? verifiedOn;
  final int version;

  /// Official separate section timers.
  final bool sectionalTiming;
  final List<String> languages;

  final String id;
  final String stage;
  final int? durationMinutes;
  final int? totalQuestions;
  final double? totalMarks;
  final List<PatternSection> sections;

  /// Verified and every section maps to a subject.
  final bool available;

  /// NOT_VERIFIED | NO_SECTIONS | UNMAPPED_SECTION.
  final String? unavailableReason;
  final String sourceNote;

  /// Enough approved questions for every section.
  bool get ready => available && sections.every((s) => s.enough);

  factory ExamPattern.fromJson(Map<String, dynamic> j) => ExamPattern(
    id: j['id'] as String,
    stage: j['stage'] as String,
    available: j['available'] as bool? ?? false,
    unavailableReason: j['unavailableReason'] as String?,
    durationMinutes: (j['durationMinutes'] as num?)?.toInt(),
    totalQuestions: (j['totalQuestions'] as num?)?.toInt(),
    totalMarks: (j['totalMarks'] as num?)?.toDouble(),
    sourceNote:
        ((j['source'] as Map<String, dynamic>?)?['note'] as String?) ?? '',
    sourceTitle: (j['source'] as Map<String, dynamic>?)?['title'] as String?,
    sourceUrls:
        ((j['source'] as Map<String, dynamic>?)?['urls'] as List<dynamic>? ??
                const [])
            .cast<String>(),
    examYear: (j['source'] as Map<String, dynamic>?)?['examYear'] as String?,
    verifiedOn:
        (j['source'] as Map<String, dynamic>?)?['verifiedOn'] as String?,
    version: (j['version'] as num? ?? 1).toInt(),
    sectionalTiming: j['sectionalTiming'] as bool? ?? false,
    languages: (j['languages'] as List<dynamic>? ?? const ['en', 'hi'])
        .cast<String>(),
    sections: [
      for (final s in j['sections'] as List<dynamic>? ?? const [])
        PatternSection.fromJson(s as Map<String, dynamic>),
    ],
    papers: [
      for (final x in j['papers'] as List<dynamic>? ?? const [])
        MockPaper.fromJson(x as Map<String, dynamic>),
    ],
  );
}

/// My latest attempt at a published paper.
enum PaperAttemptStatus {
  notAttempted,
  inProgress,
  expired,
  completed;

  static PaperAttemptStatus fromJson(String? v) => switch (v) {
    'in_progress' => inProgress,
    'expired' => expired,
    'completed' => completed,
    _ => notAttempted,
  };
}

/// A published full-length paper (no questions — those arrive on start).
@immutable
class MockPaper {
  const MockPaper({
    required this.id,
    required this.title,
    required this.totalQuestions,
    required this.durationMinutes,
    required this.language,
    this.totalMarks,
    this.version = 1,
    this.status = PaperAttemptStatus.notAttempted,
    this.attempts = 0,
    this.sessionId,
    this.resultId,
  });

  final String id;
  final String title;
  final int totalQuestions;
  final double? totalMarks;
  final int durationMinutes;
  final String language;
  final int version;
  final PaperAttemptStatus status;
  final int attempts;

  /// Latest attempt (resume / auto-submit) and its result, when any.
  final String? sessionId;
  final String? resultId;

  factory MockPaper.fromJson(Map<String, dynamic> j) {
    final a = j['attempt'] as Map<String, dynamic>? ?? const {};
    return MockPaper(
      id: j['id'] as String,
      title: j['title'] as String? ?? '',
      totalQuestions: (j['totalQuestions'] as num? ?? 0).toInt(),
      totalMarks: (j['totalMarks'] as num?)?.toDouble(),
      durationMinutes: (j['durationMinutes'] as num? ?? 0).toInt(),
      language: j['language'] as String? ?? 'en',
      version: (j['version'] as num? ?? 1).toInt(),
      status: PaperAttemptStatus.fromJson(a['status'] as String?),
      attempts: (a['attempts'] as num? ?? 0).toInt(),
      sessionId: a['sessionId'] as String?,
      resultId: a['resultId'] as String?,
    );
  }
}

/// `GET /mock/dashboard`.
@immutable
class MockDashboard {
  const MockDashboard({
    required this.examId,
    required this.examName,
    required this.categoryId,
    required this.patterns,
    required this.subjects,
    required this.totalAvailable,
    this.activeSessionId,
    this.recent = const [],
    this.recentTotal = 0,
    this.minCount = 5,
    this.maxCount = 200,
  });

  final String examId;
  final String examName;
  final String categoryId;
  final List<ExamPattern> patterns;
  final List<MockSubject> subjects;
  final int totalAvailable;

  /// An unfinished mock test that can be resumed.
  final String? activeSessionId;
  final List<LibrarySet> recent;
  final int recentTotal;
  final int minCount;
  final int maxCount;

  factory MockDashboard.fromJson(Map<String, dynamic> j) {
    final limits = j['limits'] as Map<String, dynamic>? ?? const {};
    return MockDashboard(
      examId: j['examId'] as String,
      examName: j['examName'] as String,
      categoryId: j['categoryId'] as String? ?? '',
      patterns: [
        for (final p in j['patterns'] as List<dynamic>)
          ExamPattern.fromJson(p as Map<String, dynamic>),
      ],
      subjects: [
        for (final s in j['subjects'] as List<dynamic>)
          MockSubject.fromJson(s as Map<String, dynamic>),
      ],
      totalAvailable: (j['totalAvailable'] as num? ?? 0).toInt(),
      activeSessionId: j['activeSessionId'] as String?,
      recent: [
        for (final s in j['recent'] as List<dynamic>? ?? const [])
          LibrarySet.fromJson(s as Map<String, dynamic>),
      ],
      recentTotal: (j['recentTotal'] as num? ?? 0).toInt(),
      minCount: (limits['minCount'] as num? ?? 5).toInt(),
      maxCount: (limits['maxCount'] as num? ?? 200).toInt(),
    );
  }
}

/// Body of `POST /mock/start`.
@immutable
class MockStartRequest {
  const MockStartRequest({
    required this.examId,
    required this.kind,
    required this.language,
    this.patternId,
    this.paperId,
    this.subjectIds = const [],
    this.topicIds = const [],
    this.difficulty = MockDifficulty.mixed,
    this.count,
    this.durationMinutes,
    this.acceptAvailable = false,
  });

  final String examId;
  final MockKind kind;
  final String language;
  final String? patternId;

  /// Published paper to attempt (Mock Paper Bank).
  final String? paperId;
  final List<String> subjectIds;
  final List<String> topicIds;
  final MockDifficulty difficulty;
  final int? count;
  final int? durationMinutes;

  /// Start with the questions available when fewer than [count] exist.
  final bool acceptAvailable;

  MockStartRequest withAcceptAvailable() => MockStartRequest(
    examId: examId,
    kind: kind,
    language: language,
    patternId: patternId,
    paperId: paperId,
    subjectIds: subjectIds,
    topicIds: topicIds,
    difficulty: difficulty,
    count: count,
    durationMinutes: durationMinutes,
    acceptAvailable: true,
  );

  Map<String, dynamic> toJson() => {
    'examId': examId,
    'kind': kind.name,
    'language': language,
    'patternId': ?patternId,
    'paperId': ?paperId,
    'subjectIds': subjectIds,
    'topicIds': topicIds,
    'difficulty': difficulty.name,
    'count': ?count,
    'durationMinutes': ?durationMinutes,
    'acceptAvailable': acceptAvailable,
  };
}

/// Why a question is reported (backend REPORT_REASONS).
enum ReportReason {
  wrongAnswer,
  unclear,
  wrongLanguage,
  wrongTopic,
  duplicate,
  other,
}

extension ReportReasonJson on ReportReason {
  String get json => switch (this) {
    ReportReason.wrongAnswer => 'wrong_answer',
    ReportReason.unclear => 'unclear',
    ReportReason.wrongLanguage => 'wrong_language',
    ReportReason.wrongTopic => 'wrong_topic',
    ReportReason.duplicate => 'duplicate',
    ReportReason.other => 'other',
  };
}

/// Mock-test backend contract. Submit / results / retake reuse the practice
/// and Library repositories.
/// One subject's figures in [MockAnalysis].
@immutable
class SubjectAnalysis {
  const SubjectAnalysis({
    required this.subjectId,
    required this.subjectName,
    required this.total,
    required this.attempted,
    required this.correct,
    required this.incorrect,
    required this.accuracy,
    required this.score,
    required this.maxScore,
  });

  final String subjectId;
  final String subjectName;
  final int total;
  final int attempted;
  final int correct;
  final int incorrect;
  final double accuracy;
  final double score;
  final double maxScore;

  int get unattempted => total - attempted;

  factory SubjectAnalysis.fromJson(Map<String, dynamic> j) => SubjectAnalysis(
    subjectId: j['subjectId'] as String? ?? '',
    subjectName: j['subjectName'] as String? ?? '',
    total: (j['total'] as num? ?? 0).toInt(),
    attempted: (j['attempted'] as num? ?? 0).toInt(),
    correct: (j['correct'] as num? ?? 0).toInt(),
    incorrect: (j['incorrect'] as num? ?? 0).toInt(),
    accuracy: (j['accuracy'] as num? ?? 0).toDouble(),
    score: (j['score'] as num? ?? 0).toDouble(),
    maxScore: (j['maxScore'] as num? ?? 0).toDouble(),
  );
}

/// A weak topic to revise, from the student's own wrong answers.
@immutable
class RevisionRecommendation {
  const RevisionRecommendation({
    required this.topicId,
    required this.topicName,
    required this.incorrect,
    required this.attempted,
    required this.accuracy,
    this.subjectId,
    this.subjectName,
  });

  final String topicId;
  final String topicName;
  final String? subjectId;
  final String? subjectName;
  final int incorrect;
  final int attempted;
  final double accuracy;

  factory RevisionRecommendation.fromJson(Map<String, dynamic> j) =>
      RevisionRecommendation(
        topicId: j['topicId'] as String,
        topicName: j['topicName'] as String? ?? j['topicId'] as String,
        subjectId: j['subjectId'] as String?,
        subjectName: j['subjectName'] as String?,
        incorrect: (j['incorrect'] as num? ?? 0).toInt(),
        attempted: (j['attempted'] as num? ?? 0).toInt(),
        accuracy: (j['accuracy'] as num? ?? 0).toDouble(),
      );
}

/// A rule-based observation (`code` + optional number), localized in the app.
@immutable
class AnalysisInsight {
  const AnalysisInsight(this.code, [this.value]);
  final String code;
  final double? value;

  factory AnalysisInsight.fromJson(Map<String, dynamic> j) =>
      AnalysisInsight(j['code'] as String, (j['value'] as num?)?.toDouble());
}

/// `GET /mock/results/:resultId/analysis` — built only from this attempt.
@immutable
class MockAnalysis {
  const MockAnalysis({
    required this.negativeMarks,
    required this.accuracy,
    required this.attemptRate,
    required this.subjects,
    required this.weakSubjects,
    required this.strongSubjects,
    required this.recommendations,
    required this.insights,
    this.timeUsedPct,
    this.aiSummary,
    this.aiTips = const [],
    this.examId,
  });

  /// Exam of the attempt (for Quick Revision / notes links).
  final String? examId;

  final double negativeMarks;
  final double accuracy;
  final double attemptRate;
  final double? timeUsedPct;
  final List<SubjectAnalysis> subjects;
  final List<String> weakSubjects;
  final List<String> strongSubjects;
  final List<RevisionRecommendation> recommendations;
  final List<AnalysisInsight> insights;

  /// Present only when the server's AI wrote a summary (else rule-based only).
  final String? aiSummary;
  final List<String> aiTips;

  factory MockAnalysis.fromJson(Map<String, dynamic> j) {
    final overall = j['overall'] as Map<String, dynamic>? ?? const {};
    final ai = j['ai'] as Map<String, dynamic>?;
    List<T> list<T>(String key, T Function(Map<String, dynamic>) f) => [
      for (final x in j[key] as List<dynamic>? ?? const [])
        f(x as Map<String, dynamic>),
    ];
    return MockAnalysis(
      negativeMarks: (j['negativeMarks'] as num? ?? 0).toDouble(),
      accuracy: (overall['accuracy'] as num? ?? 0).toDouble(),
      attemptRate: (overall['attemptRate'] as num? ?? 0).toDouble(),
      timeUsedPct: (overall['timeUsedPct'] as num?)?.toDouble(),
      subjects: list('subjects', SubjectAnalysis.fromJson),
      weakSubjects: (j['weakSubjects'] as List<dynamic>? ?? const [])
          .cast<String>(),
      strongSubjects: (j['strongSubjects'] as List<dynamic>? ?? const [])
          .cast<String>(),
      recommendations: list('recommendations', RevisionRecommendation.fromJson),
      insights: list('insights', AnalysisInsight.fromJson),
      aiSummary: ai?['summary'] as String?,
      aiTips: (ai?['tips'] as List<dynamic>? ?? const []).cast<String>(),
      examId: j['examId'] as String?,
    );
  }
}

abstract interface class MockTestRepository {
  Future<MockDashboard> dashboard(String examId, String language);

  /// Post-submit analysis + revision recommendations of one mock result.
  Future<MockAnalysis> analysis(String resultId);
  Future<PracticeSession> start(MockStartRequest request);
  Future<PracticeSession> resume(String sessionId);
  Future<void> saveProgress(String sessionId, TestProgress progress);
  Future<void> report({
    required String sessionId,
    required String questionId,
    required ReportReason reason,
  });
}
