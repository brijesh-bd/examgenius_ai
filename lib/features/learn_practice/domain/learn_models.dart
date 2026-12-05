import 'package:flutter/foundation.dart';

import '../../mock_test/domain/mock_test_models.dart' show ReportReason;
import '../../practice_test/domain/question_visual.dart';

/// Practice = learning mode (`/api/v1/learn/*`): approved shared-bank
/// questions only, unseen first, instant feedback, no timer, no negative marks.
enum LearnMode { chapter, subject, mixed, weak, wrong, bookmarked }

/// Stored difficulty values (labels: Easy / Intermediate / Advanced / Mixed).
const kLearnDifficulties = ['easy', 'medium', 'hard', 'mixed'];

List<T> _list<T>(Object? v, T Function(Map<String, dynamic>) f) => [
  for (final e in (v as List?) ?? const []) f(e as Map<String, dynamic>),
];

@immutable
class LearnStage {
  const LearnStage({
    required this.id,
    required this.name,
    this.verified = true,
  });
  factory LearnStage.fromJson(Map<String, dynamic> j) => LearnStage(
    id: j['id'] as String,
    name: j['name'] as String? ?? j['id'] as String,
    verified: j['verified'] as bool? ?? true,
  );
  final String id;
  final String name;
  final bool verified;
}

@immutable
class LearnTopic {
  const LearnTopic({required this.id, required this.name, this.available = 0});
  factory LearnTopic.fromJson(Map<String, dynamic> j) => LearnTopic(
    id: j['id'] as String,
    name: j['name'] as String? ?? j['id'] as String,
    available: (j['available'] as num?)?.toInt() ?? 0,
  );
  final String id;
  final String name;
  final int available;
}

@immutable
class LearnSubject {
  const LearnSubject({
    required this.id,
    required this.name,
    this.available = 0,
    this.topics = const [],
  });
  factory LearnSubject.fromJson(Map<String, dynamic> j) => LearnSubject(
    id: j['id'] as String,
    name: j['name'] as String? ?? j['id'] as String,
    available: (j['available'] as num?)?.toInt() ?? 0,
    topics: _list(j['topics'], LearnTopic.fromJson),
  );
  final String id;
  final String name;
  final int available;
  final List<LearnTopic> topics;
}

@immutable
class LearnOptions {
  const LearnOptions({
    required this.examId,
    this.stages = const [],
    this.subjects = const [],
  });
  factory LearnOptions.fromJson(Map<String, dynamic> j) => LearnOptions(
    examId: j['examId'] as String,
    stages: _list(j['stages'], LearnStage.fromJson),
    subjects: _list(j['subjects'], LearnSubject.fromJson),
  );
  final String examId;
  final List<LearnStage> stages;
  final List<LearnSubject> subjects;
}

@immutable
class LearnStartRequest {
  const LearnStartRequest({
    required this.examId,
    required this.mode,
    required this.language,
    this.stage,
    this.subjectId,
    this.topicIds = const [],
    this.difficulty = 'mixed',
    this.count = 10,
    this.allowRepeat = false,
  });
  final String examId;
  final LearnMode mode;
  final String language;
  final String? stage;
  final String? subjectId;
  final List<String> topicIds;
  final String difficulty;
  final int count;
  final bool allowRepeat;

  LearnStartRequest withRepeat() => LearnStartRequest(
    examId: examId,
    mode: mode,
    language: language,
    stage: stage,
    subjectId: subjectId,
    topicIds: topicIds,
    difficulty: difficulty,
    count: count,
    allowRepeat: true,
  );

  Map<String, dynamic> toJson() => {
    'examId': examId,
    'mode': mode.name,
    'language': language,
    'stage': ?stage,
    'subjectId': ?subjectId,
    'topicIds': topicIds,
    'difficulty': difficulty,
    'count': count,
    'allowRepeat': allowRepeat,
  };
}

/// In-session question: never carries the answer.
@immutable
class LearnQuestion {
  const LearnQuestion({
    required this.id,
    required this.question,
    required this.options,
    this.topicName = '',
    this.visual,
    this.visualBroken = false,
  });
  factory LearnQuestion.fromJson(Map<String, dynamic> j) => LearnQuestion(
    id: j['id'] as String,
    question: j['question'] as String,
    options: [for (final o in (j['options'] as List)) o as String],
    topicName: j['topicName'] as String? ?? '',
    visual: QuestionVisual.tryParse(j['visual']),
    visualBroken:
        j['visual'] != null && QuestionVisual.tryParse(j['visual']) == null,
  );
  final String id;
  final String question;
  final List<String> options;
  final String topicName;

  /// Chart / table data (Data Interpretation), shared with practice / mocks.
  final QuestionVisual? visual;
  final bool visualBroken;
}

/// Shown only after the student answers.
@immutable
class LearnFeedback {
  const LearnFeedback({
    required this.questionId,
    required this.selectedIndex,
    required this.correct,
    required this.correctIndex,
    this.explanation = '',
    this.steps = const [],
    this.formula,
    this.concept,
    this.tip,
    this.wrongReasons,
  });
  factory LearnFeedback.fromJson(Map<String, dynamic> j) => LearnFeedback(
    questionId: j['questionId'] as String,
    selectedIndex: (j['selectedIndex'] as num).toInt(),
    correct: j['correct'] as bool,
    correctIndex: (j['correctIndex'] as num).toInt(),
    explanation: j['explanation'] as String? ?? '',
    steps: [for (final s in (j['steps'] as List?) ?? const []) '$s'],
    formula: j['formula'] as String?,
    concept: j['concept'] as String?,
    tip: j['tip'] as String?,
    wrongReasons: (j['wrongReasons'] as List?)?.map((e) => '$e').toList(),
  );
  final String questionId;
  final int selectedIndex;
  final bool correct;
  final int correctIndex;
  final String explanation;
  final List<String> steps;
  final String? formula;
  final String? concept;
  final String? tip;
  final List<String>? wrongReasons;
}

@immutable
class LearnSummary {
  const LearnSummary({
    this.total = 0,
    this.attempted = 0,
    this.correct = 0,
    this.incorrect = 0,
  });
  factory LearnSummary.fromJson(Map<String, dynamic> j) => LearnSummary(
    total: (j['total'] as num?)?.toInt() ?? 0,
    attempted: (j['attempted'] as num?)?.toInt() ?? 0,
    correct: (j['correct'] as num?)?.toInt() ?? 0,
    incorrect: (j['incorrect'] as num?)?.toInt() ?? 0,
  );
  final int total;
  final int attempted;
  final int correct;
  final int incorrect;

  /// correct ÷ attempted (null when nothing was attempted).
  double? get accuracy => attempted == 0 ? null : correct / attempted;
}

@immutable
class LearnSession {
  const LearnSession({
    required this.sessionId,
    required this.examName,
    required this.mode,
    required this.questions,
    this.feedback = const {},
    this.bookmarks = const {},
    this.shortBy = 0,
    this.repeats = 0,
  });
  factory LearnSession.fromJson(Map<String, dynamic> j) {
    final learn = (j['learn'] as Map?)?.cast<String, dynamic>() ?? const {};
    final fb = (learn['feedback'] as Map?)?.cast<String, dynamic>() ?? const {};
    return LearnSession(
      sessionId: j['sessionId'] as String,
      examName: j['examName'] as String? ?? '',
      mode: LearnMode.values.firstWhere(
        (m) => m.name == learn['mode'],
        orElse: () => LearnMode.chapter,
      ),
      questions: _list(j['questions'], LearnQuestion.fromJson),
      feedback: {
        for (final e in fb.entries)
          e.key: LearnFeedback.fromJson(
            (e.value as Map).cast<String, dynamic>(),
          ),
      },
      bookmarks: {
        for (final b in (learn['bookmarks'] as List?) ?? const []) '$b',
      },
      shortBy: (j['shortBy'] as num?)?.toInt() ?? 0,
      repeats: (learn['repeats'] as num?)?.toInt() ?? 0,
    );
  }

  final String sessionId;
  final String examName;
  final LearnMode mode;
  final List<LearnQuestion> questions;
  final Map<String, LearnFeedback> feedback;
  final Set<String> bookmarks;
  final int shortBy;
  final int repeats;

  LearnSummary get summary {
    final c = feedback.values.where((f) => f.correct).length;
    return LearnSummary(
      total: questions.length,
      attempted: feedback.length,
      correct: c,
      incorrect: feedback.length - c,
    );
  }

  LearnSession copyWith({
    Map<String, LearnFeedback>? feedback,
    Set<String>? bookmarks,
  }) => LearnSession(
    sessionId: sessionId,
    examName: examName,
    mode: mode,
    questions: questions,
    feedback: feedback ?? this.feedback,
    bookmarks: bookmarks ?? this.bookmarks,
    shortBy: shortBy,
    repeats: repeats,
  );
}

@immutable
class LearnStatRow {
  const LearnStatRow({
    required this.id,
    required this.name,
    this.attempts = 0,
    this.correct = 0,
  });
  factory LearnStatRow.fromJson(Map<String, dynamic> j, String key) =>
      LearnStatRow(
        id: '${j[key]}',
        name: j['name'] as String? ?? '${j[key]}',
        attempts: (j['attempts'] as num?)?.toInt() ?? 0,
        correct: (j['correct'] as num?)?.toInt() ?? 0,
      );
  final String id;
  final String name;
  final int attempts;
  final int correct;
  double? get accuracy => attempts == 0 ? null : correct / attempts;
}

@immutable
class LearnPerformance {
  const LearnPerformance({
    this.attempts = 0,
    this.correct = 0,
    this.subjects = const [],
    this.topics = const [],
    this.difficulties = const [],
    this.weakTopics = const [],
    this.minAttempts = 10,
    this.bookmarked = 0,
    this.frequentlyWrong = 0,
  });
  factory LearnPerformance.fromJson(Map<String, dynamic> j) {
    final total = (j['total'] as Map?)?.cast<String, dynamic>() ?? const {};
    return LearnPerformance(
      attempts: (total['attempts'] as num?)?.toInt() ?? 0,
      correct: (total['correct'] as num?)?.toInt() ?? 0,
      subjects: _list(
        j['subjects'],
        (e) => LearnStatRow.fromJson(e, 'subjectId'),
      ),
      topics: _list(j['topics'], (e) => LearnStatRow.fromJson(e, 'topicId')),
      difficulties: _list(
        j['difficulties'],
        (e) => LearnStatRow.fromJson({
          ...e,
          'name': e['difficulty'],
        }, 'difficulty'),
      ),
      weakTopics: _list(
        j['weakTopics'],
        (e) => LearnTopic(
          id: e['topicId'] as String,
          name: e['name'] as String? ?? '',
        ),
      ),
      minAttempts:
          ((j['weakRule'] as Map?)?['minAttempts'] as num?)?.toInt() ?? 10,
      bookmarked: (j['bookmarked'] as num?)?.toInt() ?? 0,
      frequentlyWrong: (j['frequentlyWrong'] as num?)?.toInt() ?? 0,
    );
  }
  final int attempts;
  final int correct;
  final List<LearnStatRow> subjects;
  final List<LearnStatRow> topics;
  final List<LearnStatRow> difficulties;
  final List<LearnTopic> weakTopics;
  final int minAttempts;
  final int bookmarked;
  final int frequentlyWrong;
  int get incorrect => attempts - correct;
  double? get accuracy => attempts == 0 ? null : correct / attempts;
}

abstract interface class LearnRepository {
  Future<LearnOptions> options(String examId, String language, {String? stage});
  Future<LearnPerformance> performance(String examId);
  Future<LearnSession> start(LearnStartRequest request);
  Future<LearnSession> resume(String sessionId);
  Future<LearnFeedback> answer(String sessionId, String questionId, int index);
  Future<void> setBookmark(String sessionId, String questionId, bool value);
  Future<void> finish(String sessionId);
  Future<void> report(String sessionId, String questionId, ReportReason reason);
}
