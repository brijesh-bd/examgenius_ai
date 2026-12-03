import 'package:flutter/foundation.dart';

List<String> _strings(Object? v) =>
    (v as List<dynamic>? ?? const []).map((e) => e.toString()).toList();
List<Map<String, dynamic>> _maps(Object? v) =>
    (v as List<dynamic>? ?? const []).cast<Map<String, dynamic>>();

/// Revision format chosen by the backend from the subject (and chapter).
enum RevisionKind {
  mathematics,
  reasoning,
  computer,
  physics,
  chemistry,
  biology,
  generalAwareness,
  english,
  general;

  static RevisionKind fromJson(String? v) => switch (v) {
    'mathematics' => mathematics,
    'reasoning' => reasoning,
    'computer' => computer,
    'physics' => physics,
    'chemistry' => chemistry,
    'biology' => biology,
    'general_awareness' => generalAwareness,
    'english' => english,
    _ => general,
  };

  /// Formula-first subjects get the "Formulas" quick-access chip.
  bool get formulaFirst => this == mathematics || this == physics;
}

/// A chapter (or learning unit) in the revision tree.
@immutable
class RevisionNode {
  const RevisionNode({
    required this.id,
    required this.name,
    this.available = false,
    this.bookmarked = false,
    this.revised = false,
    this.units = const [],
  });

  final String id;
  final String name;

  /// A shared, validated copy exists (opens instantly).
  final bool available;
  final bool bookmarked;
  final bool revised;
  final List<RevisionNode> units;

  factory RevisionNode.fromJson(Map<String, dynamic> j) => RevisionNode(
    id: j['id'] as String,
    name: j['name'] as String,
    available: j['available'] as bool? ?? false,
    bookmarked: j['bookmarked'] as bool? ?? false,
    revised: j['revised'] as bool? ?? false,
    units: [for (final u in _maps(j['units'])) RevisionNode.fromJson(u)],
  );
}

@immutable
class RevisionSubject {
  const RevisionSubject({
    required this.id,
    required this.name,
    required this.kind,
    required this.chapters,
  });

  final String id;
  final String name;
  final RevisionKind kind;
  final List<RevisionNode> chapters;

  int get revisedCount => chapters.where((c) => c.revised).length;

  factory RevisionSubject.fromJson(Map<String, dynamic> j) => RevisionSubject(
    id: j['id'] as String,
    name: j['name'] as String,
    kind: RevisionKind.fromJson(j['kind'] as String?),
    chapters: [for (final c in _maps(j['chapters'])) RevisionNode.fromJson(c)],
  );
}

/// A student's revision entry (recent / Library / bookmarks).
@immutable
class RevisionEntry {
  const RevisionEntry({
    required this.examId,
    required this.examName,
    required this.itemId,
    required this.chapter,
    required this.language,
    this.subjectName,
    this.category,
    this.bookmarked = false,
    this.revised = false,
    this.viewedAt,
  });

  final String examId;
  final String examName;
  final String itemId;
  final String chapter;
  final String language;
  final String? subjectName;
  final String? category;
  final bool bookmarked;
  final bool revised;
  final DateTime? viewedAt;

  RevisionKey get key =>
      RevisionKey(examId: examId, itemId: itemId, language: language);

  factory RevisionEntry.fromJson(Map<String, dynamic> j) => RevisionEntry(
    examId: j['examId'] as String,
    examName: j['examName'] as String? ?? j['examId'] as String,
    itemId: j['itemId'] as String,
    chapter: j['chapter'] as String? ?? j['itemId'] as String,
    language: j['language'] as String? ?? 'en',
    subjectName: j['subjectName'] as String?,
    category: j['category'] as String?,
    bookmarked: j['bookmarked'] as bool? ?? false,
    revised: j['revised'] as bool? ?? false,
    viewedAt: j['viewedAt'] == null
        ? null
        : DateTime.parse(j['viewedAt'] as String).toLocal(),
  );
}

/// `GET /revision/tree`.
@immutable
class RevisionTree {
  const RevisionTree({
    required this.examId,
    required this.examName,
    required this.categoryId,
    required this.subjects,
    this.recent = const [],
  });

  final String examId;
  final String examName;
  final String categoryId;
  final List<RevisionSubject> subjects;
  final List<RevisionEntry> recent;

  factory RevisionTree.fromJson(Map<String, dynamic> j) => RevisionTree(
    examId: j['examId'] as String,
    examName: j['examName'] as String,
    categoryId: j['categoryId'] as String? ?? '',
    subjects: [
      for (final s in _maps(j['subjects'])) RevisionSubject.fromJson(s),
    ],
    recent: [for (final r in _maps(j['recent'])) RevisionEntry.fromJson(r)],
  );
}

/// Identifies one revision copy for a student.
@immutable
class RevisionKey {
  const RevisionKey({
    required this.examId,
    required this.itemId,
    required this.language,
    this.title = '',
  });

  final String examId;
  final String itemId;
  final String language;

  /// For the app bar while loading (not part of equality).
  final String title;

  @override
  bool operator ==(Object other) =>
      other is RevisionKey &&
      other.examId == examId &&
      other.itemId == itemId &&
      other.language == language;
  @override
  int get hashCode => Object.hash(examId, itemId, language);
}

@immutable
class RevisionFormula {
  const RevisionFormula({
    required this.name,
    required this.formula,
    required this.meaning,
    required this.symbols,
    required this.exampleProblem,
    required this.exampleSteps,
    required this.exampleAnswer,
    this.group = '',
    this.conditions = '',
    this.shortcut = '',
  });

  final String group;
  final String name;
  final String formula;
  final String meaning;

  /// [unit] = SI unit (physics), empty when not given or dimensionless.
  final List<({String symbol, String meaning, String unit})> symbols;
  final String conditions;
  final String exampleProblem;
  final List<String> exampleSteps;
  final String exampleAnswer;
  final String shortcut;

  factory RevisionFormula.fromJson(Map<String, dynamic> j) {
    final ex = j['example'] as Map<String, dynamic>? ?? const {};
    return RevisionFormula(
      group: j['group'] as String? ?? '',
      name: j['name'] as String? ?? '',
      formula: j['formula'] as String? ?? '',
      meaning: j['meaning'] as String? ?? '',
      symbols: [
        for (final s in _maps(j['symbols']))
          (
            symbol: s['symbol'] as String? ?? '',
            meaning: s['meaning'] as String? ?? '',
            unit: s['unit'] as String? ?? '',
          ),
      ],
      conditions: j['conditions'] as String? ?? '',
      exampleProblem: ex['problem'] as String? ?? '',
      exampleSteps: _strings(ex['steps']),
      exampleAnswer: ex['answer'] as String? ?? '',
      shortcut: j['shortcut'] as String? ?? '',
    );
  }
}

@immutable
class RevisionExample {
  const RevisionExample(this.title, this.problem, this.steps, this.answer);
  final String title;
  final String problem;
  final List<String> steps;
  final String answer;
}

@immutable
class RevisionQuizItem {
  const RevisionQuizItem(
    this.question,
    this.options,
    this.correctIndex,
    this.explanation,
  );
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

@immutable
class RevisionTableData {
  const RevisionTableData(this.title, this.headers, this.rows);
  final String title;
  final List<String> headers;
  final List<List<String>> rows;
}

/// The validated revision content (only non-empty parts are shown).
@immutable
class RevisionContent {
  const RevisionContent({
    required this.overview,
    this.asOf = '',
    this.definitions = const [],
    this.concepts = const [],
    this.formulas = const [],
    this.reactions = const [],
    this.examples = const [],
    this.facts = const [],
    this.timeline = const [],
    this.vocabulary = const [],
    this.tables = const [],
    this.tricks = const [],
    this.confusions = const [],
    this.mistakes = const [],
    this.examPoints = const [],
    this.lastMinute = const [],
    this.quiz = const [],
    this.diagramTitle,
    this.diagramParts = const [],
  });

  final String overview;

  /// Reference date of time-sensitive facts ("March 2025"); empty when none.
  final String asOf;
  final List<({String term, String definition})> definitions;

  /// [correct] / [incorrect]: example sentences for grammar rules (v2+; empty otherwise).
  final List<({String heading, String body, String correct, String incorrect})>
  concepts;
  final List<RevisionFormula> formulas;
  final List<({String equation, String note})> reactions;
  final List<RevisionExample> examples;
  final List<String> facts;
  final List<({String when, String event})> timeline;
  final List<({String word, String meaning})> vocabulary;
  final List<RevisionTableData> tables;
  final List<String> tricks;
  final List<String> confusions;
  final List<String> mistakes;
  final List<String> examPoints;
  final List<String> lastMinute;
  final List<RevisionQuizItem> quiz;
  final String? diagramTitle;
  final List<({String label, String description})> diagramParts;

  factory RevisionContent.fromJson(Map<String, dynamic> j) {
    final d = j['diagram'] as Map<String, dynamic>?;
    return RevisionContent(
      overview: j['overview'] as String? ?? '',
      asOf: j['asOf'] as String? ?? '',
      definitions: [
        for (final m in _maps(j['definitions']))
          (
            term: m['term'] as String? ?? '',
            definition: m['definition'] as String? ?? '',
          ),
      ],
      concepts: [
        for (final m in _maps(j['concepts']))
          (
            heading: m['heading'] as String? ?? '',
            body: m['body'] as String? ?? '',
            correct: m['correct'] as String? ?? '',
            incorrect: m['incorrect'] as String? ?? '',
          ),
      ],
      formulas: [
        for (final m in _maps(j['formulas'])) RevisionFormula.fromJson(m),
      ],
      reactions: [
        for (final m in _maps(j['reactions']))
          (
            equation: m['equation'] as String? ?? '',
            note: m['note'] as String? ?? '',
          ),
      ],
      examples: [
        for (final m in _maps(j['examples']))
          RevisionExample(
            m['title'] as String? ?? '',
            m['problem'] as String? ?? '',
            _strings(m['steps']),
            m['answer'] as String? ?? '',
          ),
      ],
      facts: _strings(j['facts']),
      timeline: [
        for (final m in _maps(j['timeline']))
          (
            when: m['when'] as String? ?? '',
            event: m['event'] as String? ?? '',
          ),
      ],
      vocabulary: [
        for (final m in _maps(j['vocabulary']))
          (
            word: m['word'] as String? ?? '',
            meaning: m['meaning'] as String? ?? '',
          ),
      ],
      tables: [
        for (final m in _maps(j['tables']))
          RevisionTableData(
            m['title'] as String? ?? '',
            _strings(m['headers']),
            [
              for (final r in m['rows'] as List<dynamic>? ?? const [])
                _strings(r),
            ],
          ),
      ],
      tricks: _strings(j['tricks']),
      confusions: _strings(j['confusions']),
      mistakes: _strings(j['mistakes']),
      examPoints: _strings(j['examPoints']),
      lastMinute: _strings(j['lastMinute']),
      quiz: [
        for (final m in _maps(j['quiz']))
          RevisionQuizItem(
            m['question'] as String? ?? '',
            _strings(m['options']),
            (m['correctIndex'] as num? ?? 0).toInt(),
            m['explanation'] as String? ?? '',
          ),
      ],
      diagramTitle: d?['title'] as String?,
      diagramParts: [
        for (final p in _maps(d?['parts']))
          (
            label: p['label'] as String? ?? '',
            description: p['description'] as String? ?? '',
          ),
      ],
    );
  }
}

/// A shared revision copy as the student reads it.
@immutable
class RevisionCopy {
  const RevisionCopy({
    required this.id,
    required this.examId,
    required this.itemId,
    required this.chapter,
    required this.kind,
    required this.language,
    required this.version,
    required this.status,
    required this.content,
    this.subjectName,
    this.bookmarked = false,
    this.revised = false,
    this.source = 'cache',
    this.updatedAt,
    this.outdated = false,
  });

  final String id;
  final String examId;
  final String itemId;
  final String chapter;
  final String? subjectName;
  final RevisionKind kind;
  final String language;
  final int version;

  /// 'published' (automatically validated) or 'approved' (admin reviewed).
  final String status;
  final RevisionContent content;
  final bool bookmarked;
  final bool revised;

  /// 'ai' (just generated) or 'cache' (shared copy).
  final String source;
  final DateTime? updatedAt;

  /// Written by an older revision format; still readable. The student may ask
  /// for the current format (`POST /revision/generate`); never automatic.
  final bool outdated;

  RevisionCopy withFlags({bool? bookmarked, bool? revised}) => RevisionCopy(
    id: id,
    examId: examId,
    itemId: itemId,
    chapter: chapter,
    subjectName: subjectName,
    kind: kind,
    language: language,
    version: version,
    status: status,
    content: content,
    source: source,
    updatedAt: updatedAt,
    outdated: outdated,
    bookmarked: bookmarked ?? this.bookmarked,
    revised: revised ?? this.revised,
  );

  factory RevisionCopy.fromJson(Map<String, dynamic> j) => RevisionCopy(
    id: j['id'] as String,
    examId: j['examId'] as String,
    itemId: j['itemId'] as String,
    chapter: j['chapter'] as String,
    subjectName: j['subjectName'] as String?,
    kind: RevisionKind.fromJson(j['kind'] as String?),
    language: j['language'] as String? ?? 'en',
    version: (j['version'] as num? ?? 1).toInt(),
    status: j['status'] as String? ?? 'published',
    content: RevisionContent.fromJson(j['content'] as Map<String, dynamic>),
    bookmarked: j['bookmarked'] as bool? ?? false,
    revised: j['revised'] as bool? ?? false,
    source: j['source'] as String? ?? 'cache',
    outdated: j['outdated'] as bool? ?? false,
    updatedAt: j['updatedAt'] == null
        ? null
        : DateTime.parse(j['updatedAt'] as String).toLocal(),
  );
}

@immutable
class RevisionSearchHit {
  const RevisionSearchHit({
    required this.itemId,
    required this.name,
    required this.subjectName,
    required this.available,
    this.snippet,
  });

  final String itemId;
  final String name;
  final String subjectName;
  final bool available;
  final String? snippet;

  factory RevisionSearchHit.fromJson(Map<String, dynamic> j) =>
      RevisionSearchHit(
        itemId: j['itemId'] as String,
        name: j['name'] as String? ?? j['itemId'] as String,
        subjectName: j['subjectName'] as String? ?? '',
        available: j['available'] as bool? ?? false,
        snippet: j['snippet'] as String?,
      );
}

/// Quick Revision backend contract.
abstract interface class RevisionRepository {
  Future<RevisionTree> tree(String examId, String language);

  /// The shared copy, or `null` when none has been generated yet.
  Future<RevisionCopy?> content(RevisionKey key);

  /// Shared copy if one exists, else a new validated AI copy.
  Future<RevisionCopy> generate(RevisionKey key);
  Future<RevisionEntry> setFlags(
    RevisionKey key, {
    bool? bookmarked,
    bool? revised,
  });
  Future<List<RevisionSearchHit>> search(
    String examId,
    String language,
    String query,
  );
  Future<Map<String, int>> librarySummary();
  Future<List<RevisionEntry>> library(
    String category, {
    bool bookmarked = false,
  });
}
