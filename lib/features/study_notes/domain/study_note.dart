/// AI Study Notes — matches the backend contract (`/api/v1/notes…`).
library;

import '../../question_generator/domain/concept_hierarchy.dart';
import '../../library/domain/library_models.dart' show LibraryFacets;
import 'learning_path.dart';
import 'note_visual.dart';

export 'note_visual.dart';
import 'notes_library.dart';

/// How deep the explanation goes. Wire values: basic / exam / advanced.
enum NoteLevel {
  basic('basic'),
  examStandard('exam'),
  advanced('advanced');

  const NoteLevel(this.wire);
  final String wire;

  static NoteLevel fromWire(String? v) =>
      values.firstWhere((l) => l.wire == v, orElse: () => examStandard);
}

/// Sections the student can switch on or off before generating.
enum NoteSection {
  explanation('explanation', true),
  definitions('definitions', true),
  examples('examples', true),
  stepByStep('stepByStep', true),
  diagrams('diagrams', true),
  graphs('graphs', false),
  formulas('formulas', true),
  tips('tips', true),
  mistakes('mistakes', true),
  keyPoints('keyPoints', true),
  revision('revision', true),
  mcqs('mcqs', true);

  const NoteSection(this.wire, this.onByDefault);
  final String wire;
  final bool onByDefault;

  static Set<NoteSection> get defaults =>
      values.where((s) => s.onByDefault).toSet();
}

/// Notes styles: shared Standard Notes, or a personalised copy.
const kNoteVariants = [
  'standard',
  'short',
  'detailed',
  'exam_focused',
  'important_questions',
  'quick_revision',
];

/// The single selected final-level subtopic of a syllabus tree, with its
/// hierarchy (sent as `selection`; the server validates it against the path).
/// [subtopicId] is the leaf; [topicId] is its topic-level ancestor (the leaf
/// itself when the leaf is a topic); null when the leaf is a chapter.
class NotesLeaf {
  const NotesLeaf({
    required this.subjectId,
    required this.chapterId,
    required this.subtopicId,
    this.topicId,
  });

  /// From a root-first syllabus path (chapter … leaf).
  factory NotesLeaf.fromPath(String subjectId, List<String> path) => NotesLeaf(
    subjectId: subjectId,
    chapterId: path.first,
    topicId: path.length > 1 ? path[1] : null,
    subtopicId: path.last,
  );

  final String subjectId;
  final String chapterId;
  final String? topicId;
  final String subtopicId;

  Map<String, dynamic> toJson() => {
    'subjectId': subjectId,
    'chapterId': chapterId,
    'topicId': topicId,
    'subtopicId': subtopicId,
  };
}

/// What the student asked for on the Create Notes screen.
class NotesRequest {
  const NotesRequest({
    required this.examId,
    required this.topicId,
    required this.language,
    required this.level,
    required this.sections,
    this.complete = false,
    this.variant = 'standard',
  }) : leaf = null;

  /// Complete topic coverage (redesigned AI Study Notes): no difficulty or
  /// section choice; the server writes every section for the whole topic.
  const NotesRequest.complete({
    required this.examId,
    required this.topicId,
    required this.language,
    this.variant = 'standard',
    this.leaf,
  }) : level = NoteLevel.examStandard,
       sections = const {},
       complete = true;

  /// The ONE selected final-level subtopic and its hierarchy (tree subjects).
  /// The server checks it is a leaf on exactly this path.
  final NotesLeaf? leaf;

  final String examId;
  final String topicId;
  final String language;
  final NoteLevel level;
  final Set<NoteSection> sections;
  final bool complete;

  /// 'standard' = shared Standard Notes; otherwise the student's own
  /// personalised copy ([kNoteVariants]); never overwrites the shared notes.
  final String variant;

  Map<String, dynamic> toJson() => {
    if (variant != 'standard') 'variant': variant,
    'examId': examId,
    // Hierarchical-syllabus nodes (any subject) go by their exact node id.
    if (isConceptNode(topicId)) 'nodeId': topicId else 'topicId': topicId,
    'language': language,
    'level': level.wire,
    if (leaf != null) 'selection': leaf!.toJson(),
    if (complete)
      'coverage': 'complete'
    else
      'sections': [
        for (final s in NoteSection.values)
          if (sections.contains(s)) s.wire,
      ],
  };
}

/// What the notes stream reports (no invented percentages: only real stages).
enum NotesStage { checking, generating, saving }

sealed class NotesStreamEvent {
  const NotesStreamEvent();
}

class NotesStatus extends NotesStreamEvent {
  const NotesStatus(this.stage, {this.joined = false});
  final NotesStage stage;

  /// Another student started the same topic: this request shares it.
  final bool joined;
}

/// Everything readable so far (grows; never saved by itself).
class NotesPartial extends NotesStreamEvent {
  const NotesPartial(this.content);
  final NoteContent content;
}

/// `source`: saved (already in the Library), cache (shared notes),
/// ai (new), joined (shared generation).
class NotesDone extends NotesStreamEvent {
  const NotesDone(this.note, this.source);
  final StudyNote note;
  final String source;
}

/// Protocol 2: one completed, server-validated piece of the notes being
/// written (the overview, an explanation section with its figures, a
/// concept, a table …). `index` is its position inside `key`.
class NotesBlock extends NotesStreamEvent {
  const NotesBlock(this.key, this.index, this.item);
  final String key;
  final int index;
  final Object? item;
}

/// The explanation section being written: heading + finished paragraphs
/// only. Replaced by its [NotesBlock] when complete.
class NotesDraft extends NotesStreamEvent {
  const NotesDraft(this.index, this.item);
  final int index;
  final Map<String, dynamic> item;
}

/// The AI restarted its answer: drop what was shown.
class NotesReset extends NotesStreamEvent {
  const NotesReset();
}

/// Short overview of a selected topic, shown before generating full notes
/// (`POST /notes/topic-summary`; shared and cached on the server).
class TopicSummary {
  const TopicSummary({
    required this.covers,
    this.keyConcepts = const [],
    this.definitions = const [],
    this.formulas = const [],
    this.principles = const [],
    this.examFocus = const [],
  });

  final String covers;
  final List<String> keyConcepts;
  final List<({String term, String definition})> definitions;
  final List<({String name, String expression})> formulas;
  final List<String> principles;
  final List<String> examFocus;

  factory TopicSummary.fromJson(Map<String, dynamic> j) {
    final s = j['summary'] as Map<String, dynamic>? ?? j;
    List<String> strs(Object? v) =>
        (v as List<dynamic>? ?? const []).map((e) => '$e').toList();
    return TopicSummary(
      covers: s['covers'] as String? ?? '',
      keyConcepts: strs(s['keyConcepts']),
      definitions: [
        for (final d
            in (s['definitions'] as List<dynamic>? ?? const [])
                .whereType<Map<String, dynamic>>())
          (
            term: d['term'] as String? ?? '',
            definition: d['definition'] as String? ?? '',
          ),
      ],
      formulas: [
        for (final f
            in (s['formulas'] as List<dynamic>? ?? const [])
                .whereType<Map<String, dynamic>>())
          (
            name: f['name'] as String? ?? '',
            expression: f['expression'] as String? ?? '',
          ),
      ],
      principles: strs(s['principles']),
      examFocus: strs(s['examFocus']),
    );
  }
}

// ── Content (contentVersion 1) ──────────────────────────────────────────────

List<T> _list<T>(Object? v, T Function(Map<String, dynamic>) f) =>
    (v as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(f)
        .toList();

List<String> _strings(Object? v) =>
    (v as List<dynamic>? ?? const []).map((e) => '$e').toList();

String _s(Object? v) => v is String ? v : '';

class NoteParagraph {
  const NoteParagraph(
    this.heading,
    this.body, {
    this.level = 1,
    this.visuals = const [],
  });
  final String heading;
  final String body;

  /// 1 = major topic, 2 = subtopic, 3 = smaller concept (older notes: 1).
  final int level;

  /// Figures of this section (schema v2): diagrams, flowcharts, charts,
  /// graphs, tables, formulas — drawn where the section explains them.
  final List<NoteVisual> visuals;
}

class NoteConcept {
  const NoteConcept(this.term, this.definition);
  final String term;
  final String definition;
}

class NoteExample {
  const NoteExample({
    required this.title,
    required this.problem,
    required this.steps,
    required this.answer,
  });
  final String title;
  final String problem;
  final List<String> steps;
  final String answer;
}

class NoteFlowchart {
  const NoteFlowchart(this.title, this.steps);
  final String title;
  final List<String> steps;
}

class NotePoint {
  const NotePoint(this.x, this.y);
  final double x;
  final double y;
}

class NoteGraph {
  const NoteGraph({
    required this.title,
    required this.xLabel,
    required this.yLabel,
    required this.points,
    required this.caption,
  });
  final String title;
  final String xLabel;
  final String yLabel;
  final List<NotePoint> points;
  final String caption;
}

enum NoteChartType { bar, pie, line }

/// Numeric chart drawn by the app (bar / pie / line over categories).
class NoteChart {
  const NoteChart({
    required this.type,
    required this.title,
    required this.unit,
    required this.labels,
    required this.values,
    required this.caption,
  });
  final NoteChartType type;
  final String title;
  final String unit;
  final List<String> labels;
  final List<double> values;
  final String caption;
}

/// A labelled diagram the app cannot draw as a picture: its title, kind,
/// labelled parts (in reading order) and how to read it.
class NoteDiagram {
  const NoteDiagram({
    required this.title,
    required this.kind,
    required this.parts,
    required this.explanation,
  });
  final String title;
  final String kind;
  final List<({String label, String description})> parts;
  final String explanation;
}

class NoteFormula {
  const NoteFormula(this.name, this.expression, this.meaning);
  final String name;
  final String expression;
  final String meaning;
}

class NoteTable {
  const NoteTable(this.title, this.headers, this.rows);
  final String title;
  final List<String> headers;
  final List<List<String>> rows;
}

class NoteCode {
  const NoteCode(this.language, this.code, this.caption);
  final String language;
  final String code;
  final String caption;
}

/// A practice MCQ inside study notes. The answer is part of the notes, but
/// the screen keeps it hidden until the student taps "Show answer".
class NoteMcq {
  const NoteMcq({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

/// A "What to Study Next" entry. [id] is a real syllabus topic/unit id
/// (set by the server); older notes have a name only and are not tappable.
class NoteNextTopic {
  const NoteNextTopic(this.name, {this.id});
  final String? id;
  final String name;

  static NoteNextTopic? fromJson(Object? v) => switch (v) {
    String s when s.trim().isNotEmpty => NoteNextTopic(s),
    {'name': final String name} when name.trim().isNotEmpty => NoteNextTopic(
      name,
      id: (v as Map)['id'] as String?,
    ),
    _ => null,
  };
}

/// Dated event (history / GK timelines).
class NoteTimelineEvent {
  const NoteTimelineEvent(this.period, this.event);
  final String period;
  final String event;
}

/// SQL query with sample input and its exact expected output.
class NoteSql {
  const NoteSql({
    required this.query,
    this.input = '',
    this.headers = const [],
    this.rows = const [],
    this.explanation = '',
  });
  final String query;
  final String input;
  final List<String> headers;
  final List<List<String>> rows;
  final String explanation;
}

class NoteDerivation {
  const NoteDerivation(this.formula, this.steps);
  final String formula;
  final List<String> steps;
}

/// Practice exercise (English and similar) with its answer.
class NotePractice {
  const NotePractice(this.question, this.answer);
  final String question;
  final String answer;
}

class NoteContent {
  const NoteContent({
    required this.overview,
    this.explanation = const [],
    this.concepts = const [],
    this.examples = const [],
    this.flowcharts = const [],
    this.graphs = const [],
    this.charts = const [],
    this.diagrams = const [],
    this.formulas = const [],
    this.tables = const [],
    this.codeExamples = const [],
    this.tips = const [],
    this.mistakes = const [],
    this.keyPoints = const [],
    this.quickRevision = const [],
    this.mcqs = const [],
    this.nextTopics = const [],
    this.objectives = const [],
    this.timeline = const [],
    this.keyFacts = const [],
    this.relatedConcepts = const [],
    this.furtherLearning = const [],
    this.sqlExamples = const [],
    this.derivations = const [],
    this.practice = const [],
  });

  final String overview;

  // Section notes (schema v2); empty for older notes.
  final List<String> objectives;
  final List<NoteTimelineEvent> timeline;
  final List<String> keyFacts;
  final List<String> relatedConcepts;
  final List<String> furtherLearning;
  final List<NoteSql> sqlExamples;
  final List<NoteDerivation> derivations;
  final List<NotePractice> practice;
  final List<NoteParagraph> explanation;
  final List<NoteConcept> concepts;
  final List<NoteExample> examples;
  final List<NoteFlowchart> flowcharts;
  final List<NoteGraph> graphs;
  final List<NoteChart> charts;
  final List<NoteDiagram> diagrams;
  final List<NoteFormula> formulas;
  final List<NoteTable> tables;
  final List<NoteCode> codeExamples;
  final List<String> tips;
  final List<String> mistakes;
  final List<String> keyPoints;
  final List<String> quickRevision;
  final List<NoteMcq> mcqs;
  final List<NoteNextTopic> nextTopics;

  factory NoteContent.fromJson(Map<String, dynamic> j) => NoteContent(
    overview: _s(j['overview']),
    explanation: _list(
      j['explanation'],
      (m) => NoteParagraph(
        _s(m['heading']),
        _s(m['body']),
        level: ((m['level'] as num?)?.toInt() ?? 1).clamp(1, 3),
        visuals: [
          for (final v in (m['visuals'] as List?) ?? const [])
            NoteVisual.parse(v),
        ],
      ),
    ),
    concepts: _list(
      j['concepts'],
      (m) => NoteConcept(_s(m['term']), _s(m['definition'])),
    ),
    examples: _list(
      j['examples'],
      (m) => NoteExample(
        title: _s(m['title']),
        problem: _s(m['problem']),
        steps: _strings(m['steps']),
        answer: _s(m['answer']),
      ),
    ),
    flowcharts: _list(
      j['flowcharts'],
      (m) => NoteFlowchart(_s(m['title']), _strings(m['steps'])),
    ),
    graphs: _list(
      j['graphs'],
      (m) => NoteGraph(
        title: _s(m['title']),
        xLabel: _s(m['xLabel']),
        yLabel: _s(m['yLabel']),
        points: _list(
          m['points'],
          (p) => NotePoint(
            (p['x'] as num? ?? 0).toDouble(),
            (p['y'] as num? ?? 0).toDouble(),
          ),
        ),
        caption: _s(m['caption']),
      ),
    ),
    charts: [
      for (final m in _list(j['charts'], (m) => m))
        if ((m['labels'] as List<dynamic>? ?? const []).length ==
                (m['values'] as List<dynamic>? ?? const []).length &&
            (m['labels'] as List<dynamic>? ?? const []).length >= 2)
          NoteChart(
            type: NoteChartType.values.firstWhere(
              (t) => t.name == m['type'],
              orElse: () => NoteChartType.bar,
            ),
            title: _s(m['title']),
            unit: _s(m['unit']),
            labels: _strings(m['labels']),
            values: [
              for (final v in m['values'] as List<dynamic>)
                (v as num? ?? 0).toDouble(),
            ],
            caption: _s(m['caption']),
          ),
    ],
    diagrams: _list(
      j['diagrams'],
      (m) => NoteDiagram(
        title: _s(m['title']),
        kind: _s(m['kind']),
        parts: _list(
          m['parts'],
          (p) => (label: _s(p['label']), description: _s(p['description'])),
        ),
        explanation: _s(m['explanation']),
      ),
    ),
    formulas: _list(
      j['formulas'],
      (m) => NoteFormula(_s(m['name']), _s(m['expression']), _s(m['meaning'])),
    ),
    tables: _list(
      j['tables'],
      (m) => NoteTable(
        _s(m['title']),
        _strings(m['headers']),
        (m['rows'] as List<dynamic>? ?? const []).map(_strings).toList(),
      ),
    ),
    codeExamples: _list(
      j['codeExamples'],
      (m) => NoteCode(_s(m['language']), _s(m['code']), _s(m['caption'])),
    ),
    tips: _strings(j['tips']),
    mistakes: _strings(j['mistakes']),
    keyPoints: _strings(j['keyPoints']),
    quickRevision: _strings(j['quickRevision']),
    mcqs: _list(
      j['mcqs'],
      (m) => NoteMcq(
        question: _s(m['question']),
        options: _strings(m['options']),
        correctIndex: (m['correctIndex'] as num? ?? 0).toInt(),
        explanation: _s(m['explanation']),
      ),
    ),
    nextTopics: [
      for (final v in j['nextTopics'] as List<dynamic>? ?? const [])
        ?NoteNextTopic.fromJson(v),
    ],
    objectives: _strings(j['objectives']),
    timeline: _list(
      j['timeline'],
      (m) => NoteTimelineEvent(_s(m['period']), _s(m['event'])),
    ),
    keyFacts: _strings(j['keyFacts']),
    relatedConcepts: _strings(j['relatedConcepts']),
    furtherLearning: _strings(j['furtherLearning']),
    sqlExamples: _list(j['sqlExamples'], (m) {
      final out = m['output'] is Map<String, dynamic>
          ? m['output'] as Map<String, dynamic>
          : const <String, dynamic>{};
      return NoteSql(
        query: _s(m['query']),
        input: _s(m['input']),
        headers: _strings(out['headers']),
        rows: (out['rows'] as List<dynamic>? ?? const [])
            .map(_strings)
            .toList(),
        explanation: _s(m['explanation']),
      );
    }),
    derivations: _list(
      j['derivations'],
      (m) => NoteDerivation(_s(m['formula']), _strings(m['steps'])),
    ),
    practice: _list(
      j['practice'],
      (m) => NotePractice(_s(m['question']), _s(m['answer'])),
    ),
  );
}

/// A saved note. [content] is null in list results (the list omits it).
class StudyNote {
  const StudyNote({
    required this.id,
    required this.category,
    required this.examId,
    required this.examName,
    required this.subjectId,
    required this.subjectName,
    required this.topicId,
    required this.topicName,
    required this.language,
    required this.level,
    required this.createdAt,
    this.content,
    this.model,
    this.contentVersion = 1,
    this.bookmarked = false,
    this.personalNote = '',
    this.parentTopicId,
    this.parentTopicName,
    this.unitName,
  });

  /// Set when the note is for one unit of a broad topic.
  final String? parentTopicId;
  final String? parentTopicName;
  final String? unitName;

  final String id;
  final String category;
  final String examId;
  final String examName;
  final String subjectId;
  final String subjectName;
  final String topicId;
  final String topicName;
  final String language;
  final NoteLevel level;
  final DateTime createdAt;
  final NoteContent? content;
  final String? model;
  final int contentVersion;
  final bool bookmarked;
  final String personalNote;

  /// Only the student's own fields change after creation.
  StudyNote copyWith({bool? bookmarked, String? personalNote}) => StudyNote(
    id: id,
    category: category,
    examId: examId,
    examName: examName,
    subjectId: subjectId,
    subjectName: subjectName,
    topicId: topicId,
    topicName: topicName,
    language: language,
    level: level,
    createdAt: createdAt,
    content: content,
    model: model,
    contentVersion: contentVersion,
    bookmarked: bookmarked ?? this.bookmarked,
    personalNote: personalNote ?? this.personalNote,
    parentTopicId: parentTopicId,
    parentTopicName: parentTopicName,
    unitName: unitName,
  );

  factory StudyNote.fromJson(Map<String, dynamic> j) => StudyNote(
    id: j['id'] as String,
    category: j['category'] as String,
    examId: j['examId'] as String,
    examName: _s(j['examName']),
    subjectId: _s(j['subjectId']),
    subjectName: _s(j['subjectName']),
    topicId: j['topicId'] as String,
    topicName: _s(j['topicName']),
    language: _s(j['language']),
    level: NoteLevel.fromWire(j['explanationLevel'] as String?),
    createdAt:
        DateTime.tryParse(_s(j['createdAt']))?.toLocal() ?? DateTime.now(),
    content: j['content'] is Map<String, dynamic>
        ? NoteContent.fromJson(j['content'] as Map<String, dynamic>)
        : null,
    model: j['generationModel'] as String?,
    contentVersion: (j['contentVersion'] as num? ?? 1).toInt(),
    bookmarked: j['bookmarked'] == true,
    personalNote: _s(j['personalNote']),
    parentTopicId: j['parentTopicId'] as String?,
    parentTopicName: j['parentTopicName'] as String?,
    unitName: j['unitName'] as String?,
  );
}

abstract interface class StudyNotesRepository {
  /// Generates and saves a note. Completes only after the server stored it.
  Future<StudyNote> generate(NotesRequest request);

  Future<StudyNote> fetch(String id);

  /// One page of a category's notes (list items carry no content).
  Future<NotesPage> list(String category, NotesFilter filter, {int page = 1});

  /// Exams / subjects / topics present in a category's notes.
  Future<LibraryFacets> facets(String category);

  /// Note counts per category.
  Future<NotesSummary> summary();

  /// Changes bookmark / personal note; returns the note as the server saved it.
  Future<StudyNote> update(String id, {bool? bookmarked, String? personalNote});

  /// Completes only after the server deleted the note.
  Future<void> delete(String id);

  /// Complete notes as a live stream (`POST /notes/generate/stream`):
  /// saved / cached notes arrive at once; otherwise the readable part of the
  /// notes grows until [NotesDone]. Calling again with the same [request]
  /// resumes: the server returns the saved note or rejoins the generation.
  Stream<NotesStreamEvent> generateStream(
    NotesRequest request, {
    bool regenerate = false,
  });

  /// What a topic (syllabus node or flat topic id) covers, before notes.
  Future<TopicSummary> topicSummary({
    required String examId,
    required String targetId,
    required String language,
  });

  /// Syllabus node ids of one exam × subject that have SAVED notes
  /// (`GET /notes/progress/:examId/:subjectId`); progress is derived from
  /// the tree (a note on a parent covers its sub-tree).
  Future<Set<String>> notedNodes(String examId, String subjectId);

  /// Ordered topics/units of one subject with this student's progress.
  Future<LearningPath> learningPath(String examId, String subjectId);

  /// Marks a path item completed or not; returns the updated path.
  Future<LearningPath> setCompleted(
    String examId,
    String itemId, {
    required bool completed,
  });
}
