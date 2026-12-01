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
  });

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
    sections: [
      for (final s in j['sections'] as List<dynamic>? ?? const [])
        PatternSection.fromJson(s as Map<String, dynamic>),
    ],
  );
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
abstract interface class MockTestRepository {
  Future<MockDashboard> dashboard(String examId, String language);
  Future<PracticeSession> start(MockStartRequest request);
  Future<PracticeSession> resume(String sessionId);
  Future<void> saveProgress(String sessionId, TestProgress progress);
  Future<void> report({
    required String sessionId,
    required String questionId,
    required ReportReason reason,
  });
}
