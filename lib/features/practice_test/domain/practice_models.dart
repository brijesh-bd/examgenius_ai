import 'package:flutter/foundation.dart';

import '../../question_generator/domain/generated_question.dart';
import 'practice_result.dart';
import 'question_visual.dart';

export 'question_visual.dart';

/// A question as the student sees it during a test.
///
/// Deliberately has NO correct answer or explanation: the backend keeps the
/// answer key and only reveals it after submission
/// (`POST /api/v1/practice/:sessionId/submit`).
@immutable
class PracticeQuestion {
  const PracticeQuestion({
    required this.id,
    required this.topicId,
    required this.topicName,
    required this.text,
    required this.options,
    this.subjectName,
    this.section,
    this.marks,
    this.negative,
    this.visual,
    this.visualBroken = false,
  });

  final String id;
  final String topicId;
  final String topicName;
  final String text;
  final List<String> options;

  /// Chart / table the question needs (Data Interpretation), else null.
  final QuestionVisual? visual;

  /// The server sent visual data that could not be read: say so, never guess.
  final bool visualBroken;

  /// Mock tests only: subject, pattern section and marking of this question.
  final String? subjectName;
  final String? section;
  final double? marks;
  final double? negative;

  factory PracticeQuestion.fromJson(Map<String, dynamic> json) =>
      PracticeQuestion(
        id: json['id'] as String,
        topicId: json['topicId'] as String,
        topicName: json['topicName'] as String,
        text: json['question'] as String,
        options: (json['options'] as List<dynamic>).cast<String>(),
        subjectName: json['subjectName'] as String?,
        section: json['section'] as String?,
        marks: (json['marks'] as num?)?.toDouble(),
        negative: (json['negative'] as num?)?.toDouble(),
        visual: QuestionVisual.tryParse(json['visual']),
        visualBroken:
            json['visual'] != null &&
            QuestionVisual.tryParse(json['visual']) == null,
      );
}

/// Kinds of mock test (backend `mock.kind`).
enum MockKind {
  full,
  subject,
  chapter,
  custom;

  static MockKind fromJson(String? v) =>
      MockKind.values.firstWhere((k) => k.name == v, orElse: () => custom);
}

/// One section of a mock test (pattern section or subject group).
@immutable
class MockSection {
  const MockSection({
    required this.name,
    required this.questions,
    this.subjectId,
    this.minutes,
    this.marksPerQuestion,
    this.negativePerQuestion,
  });

  final String name;
  final String? subjectId;
  final int questions;
  final int? minutes;

  /// Full-length tests: marking of this section (null for older tests).
  final double? marksPerQuestion;
  final double? negativePerQuestion;

  factory MockSection.fromJson(Map<String, dynamic> json) => MockSection(
    name: json['name'] as String,
    subjectId: json['subjectId'] as String?,
    questions: (json['questions'] as num).toInt(),
    minutes: (json['minutes'] as num?)?.toInt(),
    marksPerQuestion: (json['marksPerQuestion'] as num?)?.toDouble(),
    negativePerQuestion: (json['negativePerQuestion'] as num?)?.toDouble(),
  );
}

/// Server clock of a timed mock test (`session.clock`). The backend owns the
/// deadline; the app only counts down from it with a monotonic stopwatch, so
/// changing the device clock cannot add time.
@immutable
class MockClock {
  const MockClock({
    required this.endsAt,
    required this.serverNow,
    required this.remainingSeconds,
    this.startedAt,
    this.sectionIndex,
  });

  final DateTime? startedAt;
  final DateTime endsAt;

  /// Server time when this session JSON was produced.
  final DateTime serverNow;
  final int remainingSeconds;

  /// Open section of a sectional-timed test (null otherwise).
  final int? sectionIndex;

  static MockClock? fromJson(Map<String, dynamic>? json) {
    if (json == null || json['governed'] != true) return null;
    return MockClock(
      startedAt: DateTime.tryParse(json['startedAt'] as String? ?? ''),
      endsAt: DateTime.parse(json['endsAt'] as String),
      serverNow: DateTime.parse(json['serverNow'] as String),
      remainingSeconds: (json['remainingSeconds'] as num? ?? 0).toInt(),
      sectionIndex: (json['sectionIndex'] as num?)?.toInt(),
    );
  }
}

/// Mock-test details of a session (never contains answers).
@immutable
class MockInfo {
  const MockInfo({
    required this.kind,
    required this.sections,
    required this.totalMarks,
    this.patternId,
    this.difficulty = 'mixed',
    this.stage,
    this.sectionalTiming = false,
    this.patternVersion,
    this.language,
  });

  final MockKind kind;
  final String? patternId;
  final String difficulty;
  final List<MockSection> sections;
  final double totalMarks;

  /// Full-length tests only (null / false for older or non-full tests).
  final String? stage;

  /// Officially separate section timers: sections run in order, one at a time.
  final bool sectionalTiming;
  final int? patternVersion;
  final String? language;

  factory MockInfo.fromJson(Map<String, dynamic> json) => MockInfo(
    kind: MockKind.fromJson(json['kind'] as String?),
    patternId: json['patternId'] as String?,
    difficulty: json['difficulty'] as String? ?? 'mixed',
    stage: json['stage'] as String?,
    sectionalTiming: json['sectionalTiming'] as bool? ?? false,
    patternVersion: (json['patternVersion'] as num?)?.toInt(),
    language: json['language'] as String?,
    totalMarks: (json['totalMarks'] as num? ?? 0).toDouble(),
    sections: (json['sections'] as List<dynamic>? ?? const [])
        .map((s) => MockSection.fromJson(s as Map<String, dynamic>))
        .toList(),
  );
}

/// Autosaved state of a mock test (resume after an interruption).
@immutable
class TestProgress {
  const TestProgress({
    this.answers = const {},
    this.marked = const {},
    this.visited = const {},
    this.current = 0,
    this.remainingSeconds,
  });

  final Map<String, int> answers;
  final Set<String> marked;
  final Set<String> visited;
  final int current;
  final int? remainingSeconds;

  factory TestProgress.fromJson(Map<String, dynamic> json) => TestProgress(
    answers: (json['answers'] as Map<String, dynamic>? ?? const {}).map(
      (k, v) => MapEntry(k, (v as num).toInt()),
    ),
    marked: (json['marked'] as List<dynamic>? ?? const [])
        .cast<String>()
        .toSet(),
    visited: (json['visited'] as List<dynamic>? ?? const [])
        .cast<String>()
        .toSet(),
    current: (json['current'] as num? ?? 0).toInt(),
    remainingSeconds: (json['remainingSeconds'] as num?)?.toInt(),
  );

  Map<String, dynamic> toJson() => {
    'answers': answers,
    'marked': marked.toList(),
    'visited': visited.toList(),
    'current': current,
    'remainingSeconds': remainingSeconds,
  };
}

/// A generated test, returned by `POST /api/v1/questions/generate`.
@immutable
class PracticeSession {
  const PracticeSession({
    required this.sessionId,
    required this.examId,
    required this.examName,
    required this.subjects,
    required this.topics,
    required this.difficulty,
    required this.questions,
    required this.requestedCount,
    this.timeLimit,
    this.isPreview = false,
    this.setId,
    this.questionSource,
    this.mock,
    this.progress,
    this.clock,
  });

  /// Set for mock tests (kind, sections, marking); null for practice.
  final MockInfo? mock;

  /// Server-owned deadline of a timed mock test (null for practice / older tests).
  final MockClock? clock;

  /// Saved state when a mock test is resumed.
  final TestProgress? progress;

  bool get isMock => mock != null;

  /// Where the questions came from (null for retries / older sets).
  final QuestionSource? questionSource;

  final String sessionId;

  /// Library set this test belongs to (`null` for partial retries).
  final String? setId;
  final String examId;
  final String examName;
  final List<String> subjects;
  final List<String> topics;
  final Difficulty difficulty;
  final List<PracticeQuestion> questions;
  final int requestedCount;

  /// `null` = untimed test.
  final Duration? timeLimit;

  /// True while questions come from the bundled sample bank (no live AI).
  final bool isPreview;

  factory PracticeSession.fromJson(Map<String, dynamic> json) =>
      PracticeSession(
        sessionId: json['sessionId'] as String,
        setId: json['setId'] as String?,
        examId: json['examId'] as String,
        examName: json['examName'] as String,
        subjects: (json['subjects'] as List<dynamic>).cast<String>(),
        topics: (json['topics'] as List<dynamic>).cast<String>(),
        difficulty: Difficulty.fromJson(json['difficulty'] as String),
        questions: (json['questions'] as List<dynamic>)
            .map((q) => PracticeQuestion.fromJson(q as Map<String, dynamic>))
            .toList(),
        requestedCount: json['requestedCount'] as int,
        timeLimit: json['timeLimitSeconds'] == null
            ? null
            : Duration(seconds: json['timeLimitSeconds'] as int),
        isPreview: json['isPreview'] as bool? ?? false,
        questionSource: json['questionSource'] == null
            ? null
            : QuestionSource.fromJson(json['questionSource'] as String),
        mock: json['mock'] == null
            ? null
            : MockInfo.fromJson(json['mock'] as Map<String, dynamic>),
        progress: json['progress'] == null
            ? null
            : TestProgress.fromJson(json['progress'] as Map<String, dynamic>),
        clock: MockClock.fromJson(json['clock'] as Map<String, dynamic>?),
      );
}

/// Contract the practice screens depend on. Scoring happens on the backend.
abstract interface class PracticeRepository {
  /// Generates questions for [request] and opens a test session.
  Future<PracticeSession> startSession(GenerationRequest request);

  /// Sends answers for scoring. The backend validates and scores; it must be
  /// idempotent per session so a repeated call returns the same result.
  Future<PracticeResult> submit(PracticeSubmission submission);

  /// Opens a new session with only [questionIds] from an earlier result
  /// (e.g. "Retry Wrong Questions"). The original attempt is left unchanged.
  Future<PracticeSession> retrySession(
    PracticeResult result,
    List<String> questionIds,
  );

  /// Per-topic totals across all of the student's results (`GET /practice/topic-stats`).
  Future<List<TopicStat>> topicStats();
}

/// Where a test's questions come from.
@immutable
sealed class SessionSource {
  const SessionSource();
}

/// Fresh AI generation from the syllabus screen.
final class GenerateSource extends SessionSource {
  const GenerateSource(this.request);
  final GenerationRequest request;

  @override
  bool operator ==(Object other) =>
      other is GenerateSource && other.request == request;
  @override
  int get hashCode => request.hashCode;
}

/// Practice Again on a My Learning Library set: same questions, new attempt.
final class LibrarySetSource extends SessionSource {
  const LibrarySetSource(this.setId, {this.examName = ''});
  final String setId;

  /// For the test screen title only (not part of equality).
  final String examName;

  @override
  bool operator ==(Object other) =>
      other is LibrarySetSource && other.setId == setId;
  @override
  int get hashCode => setId.hashCode;
}

/// A session the backend already created (mock test start or resume).
final class PreparedSource extends SessionSource {
  const PreparedSource(this.session);
  final PracticeSession session;

  @override
  bool operator ==(Object other) =>
      other is PreparedSource && other.session.sessionId == session.sessionId;
  @override
  int get hashCode => session.sessionId.hashCode;
}

/// Re-attempt of selected questions from an earlier result.
final class RetrySource extends SessionSource {
  const RetrySource(this.result, this.questionIds);
  final PracticeResult result;
  final List<String> questionIds;

  @override
  bool operator ==(Object other) =>
      other is RetrySource &&
      other.result.resultId == result.resultId &&
      listEquals(other.questionIds, questionIds);
  @override
  int get hashCode => Object.hash(result.resultId, Object.hashAll(questionIds));
}
