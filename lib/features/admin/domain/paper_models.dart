/// Mock Paper Bank admin models. JSON keys = backend `paperBank.js` /
/// `paperRoutes.js`.
library;

import '../../practice_test/domain/question_visual.dart';

int _i(Object? v) => (v as num?)?.toInt() ?? 0;
double? _dn(Object? v) => (v as num?)?.toDouble();
DateTime? _d(Object? v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;
Map<String, dynamic> _m(Object? v) =>
    (v as Map?)?.cast<String, dynamic>() ?? const {};
List<Map<String, dynamic>> _l(Object? v) => [
  for (final x in (v as List?) ?? const []) _m(x),
];

/// failed | pending_review | approved | published | unpublished | rejected.
enum PaperStatus {
  failed,
  pendingReview,
  approved,
  published,
  unpublished,
  rejected;

  String get json => switch (this) {
    pendingReview => 'pending_review',
    _ => name,
  };

  static PaperStatus fromJson(String? v) => switch (v) {
    'pending_review' => pendingReview,
    'approved' => approved,
    'published' => published,
    'unpublished' => unpublished,
    'rejected' => rejected,
    _ => failed,
  };

  /// Questions may still be replaced (never once approved).
  bool get editable =>
      this == failed || this == pendingReview || this == rejected;
}

class ValidationIssue {
  const ValidationIssue({
    required this.code,
    required this.message,
    this.index,
  });
  final String code;
  final String message;

  /// Question index the issue is about, when any.
  final int? index;

  factory ValidationIssue.fromJson(Map<String, dynamic> j) => ValidationIssue(
    code: j['code'] as String? ?? '',
    message: j['message'] as String? ?? '',
    index: (j['index'] as num?)?.toInt(),
  );
}

class PaperSummary {
  const PaperSummary({
    required this.id,
    required this.title,
    required this.examName,
    required this.stage,
    required this.language,
    required this.status,
    required this.totalQuestions,
    required this.durationMinutes,
    this.totalMarks,
    this.version = 1,
    this.validationPassed = false,
    this.errorCount = 0,
    this.warningCount = 0,
    this.aiQuestions = 0,
    this.trigger,
    this.autoPublished = false,
    this.createdAt,
    this.reviewComment,
  });

  final String id;
  final String title;
  final String examName;
  final String stage;
  final String language;
  final PaperStatus status;
  final int totalQuestions;
  final double? totalMarks;
  final int durationMinutes;
  final int version;
  final bool validationPassed;
  final int errorCount;
  final int warningCount;
  final int aiQuestions;
  final String? trigger;
  final bool autoPublished;
  final DateTime? createdAt;
  final String? reviewComment;

  factory PaperSummary.fromJson(Map<String, dynamic> j) {
    final v = _m(j['validation']);
    final o = _m(j['origin']);
    return PaperSummary(
      id: j['id'] as String,
      title: j['title'] as String? ?? '',
      examName: j['examName'] as String? ?? j['examId'] as String? ?? '',
      stage: j['stage'] as String? ?? '',
      language: j['language'] as String? ?? 'en',
      status: PaperStatus.fromJson(j['status'] as String?),
      totalQuestions: _i(j['totalQuestions']),
      totalMarks: _dn(j['totalMarks']),
      durationMinutes: _i(j['durationMinutes']),
      version: _i(j['version']) == 0 ? 1 : _i(j['version']),
      // Summary rows carry counts; full papers carry the lists.
      validationPassed: v['passed'] as bool? ?? false,
      errorCount: v['errors'] is List
          ? (v['errors'] as List).length
          : _i(v['errors']),
      warningCount: v['warnings'] is List
          ? (v['warnings'] as List).length
          : _i(v['warnings']),
      aiQuestions: _i(o['aiQuestions']),
      trigger: o['trigger'] as String?,
      autoPublished: j['autoPublished'] as bool? ?? false,
      createdAt: _d(j['createdAt']),
      reviewComment: j['reviewComment'] as String?,
    );
  }
}

class PaperQuestion {
  const PaperQuestion({
    required this.bankId,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.section,
    required this.subjectName,
    required this.topicName,
    required this.difficulty,
    required this.marks,
    required this.negative,
    this.aiGenerated = false,
    this.visual,
    this.visualBroken = false,
  });

  /// Chart / table of a DI question (what the reviewer checks the key against).
  final QuestionVisual? visual;
  final bool visualBroken;

  final String bankId;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String section;
  final String subjectName;
  final String topicName;
  final String difficulty;
  final double marks;
  final double negative;
  final bool aiGenerated;

  factory PaperQuestion.fromJson(Map<String, dynamic> j) => PaperQuestion(
    bankId: j['bankId'] as String? ?? '',
    question: j['question'] as String? ?? '',
    options: [for (final o in (j['options'] as List?) ?? const []) '$o'],
    correctIndex: _i(j['correctIndex']),
    explanation: j['explanation'] as String? ?? '',
    section: j['section'] as String? ?? '',
    subjectName: j['subjectName'] as String? ?? '',
    topicName: j['topicName'] as String? ?? j['topicId'] as String? ?? '',
    difficulty: j['difficulty'] as String? ?? '',
    marks: _dn(j['marks']) ?? 0,
    negative: _dn(j['negative']) ?? 0,
    aiGenerated: j['aiGenerated'] as bool? ?? false,
    visual: QuestionVisual.tryParse(j['visual']),
    visualBroken:
        j['visual'] != null && QuestionVisual.tryParse(j['visual']) == null,
  );
}

class PaperDetail {
  const PaperDetail({
    required this.summary,
    required this.questions,
    required this.errors,
    required this.warnings,
    this.supersedes,
    this.acknowledgedWarnings = const [],
  });

  final PaperSummary summary;
  final List<PaperQuestion> questions;
  final List<ValidationIssue> errors;
  final List<ValidationIssue> warnings;
  final String? supersedes;

  /// Warning codes a reviewer already accepted (at approval / publication).
  final List<String> acknowledgedWarnings;

  /// Current warnings nobody has accepted yet (what Publish must show).
  List<ValidationIssue> get newWarnings => [
    for (final w in warnings)
      if (!acknowledgedWarnings.contains(w.code)) w,
  ];

  factory PaperDetail.fromJson(Map<String, dynamic> j) {
    final v = _m(j['validation']);
    return PaperDetail(
      summary: PaperSummary.fromJson(j),
      questions: [
        for (final q in _l(j['questions'])) PaperQuestion.fromJson(q),
      ],
      errors: [for (final e in _l(v['errors'])) ValidationIssue.fromJson(e)],
      warnings: [
        for (final e in _l(v['warnings'])) ValidationIssue.fromJson(e),
      ],
      supersedes: j['supersedes'] as String?,
      acknowledgedWarnings: [
        for (final c in (j['acknowledgedWarnings'] as List?) ?? const []) '$c',
      ],
    );
  }
}

class PaperPage {
  const PaperPage({required this.items, required this.total});
  final List<PaperSummary> items;
  final int total;

  factory PaperPage.fromJson(Map<String, dynamic> j) => PaperPage(
    items: [for (final x in _l(j['items'])) PaperSummary.fromJson(x)],
    total: _i(j['total']),
  );
}

class PaperJob {
  const PaperJob({
    required this.id,
    required this.scope,
    required this.language,
    required this.status,
    required this.requested,
    required this.produced,
    required this.trigger,
    this.failedPapers = 0,
    this.aiQuestions = 0,
    this.attempts = 0,
    this.errorCode,
    this.errorMessage,
    this.createdAt,
    this.finishedAt,
    this.patternId,
    this.startedAt,
    this.retryOf,
    this.log = const [],
  });

  final String id;
  final String scope;
  final String? patternId;
  final DateTime? startedAt;

  /// Id of the failed job this one retries.
  final String? retryOf;

  /// Server progress notes (one per paper produced or per failure).
  final List<({DateTime? at, String msg})> log;

  /// Last time the server changed the job.
  DateTime? get updatedAt => finishedAt ?? startedAt ?? createdAt;
  final String language;

  /// queued | running | succeeded | failed.
  final String status;
  final int requested;
  final int produced;
  final String trigger;
  final int failedPapers;
  final int aiQuestions;
  final int attempts;
  final String? errorCode;
  final String? errorMessage;
  final DateTime? createdAt;
  final DateTime? finishedAt;

  factory PaperJob.fromJson(Map<String, dynamic> j) {
    final e = _m(j['error']);
    return PaperJob(
      id: j['id'] as String,
      scope: j['scope'] as String? ?? '',
      language: j['language'] as String? ?? 'en',
      status: j['status'] as String? ?? 'queued',
      requested: _i(j['requested']),
      produced: ((j['produced'] as List?) ?? const []).length,
      trigger: j['trigger'] as String? ?? 'manual',
      failedPapers: _i(j['failedPapers']),
      aiQuestions: _i(j['aiQuestions']),
      attempts: _i(j['attempts']),
      errorCode: e['code'] as String?,
      errorMessage: e['message'] as String?,
      createdAt: _d(j['createdAt']),
      finishedAt: _d(j['finishedAt']),
      patternId: j['patternId'] as String?,
      startedAt: _d(j['startedAt']),
      retryOf: j['retryOf'] as String?,
      log: [
        for (final x in (j['log'] as List?) ?? const [])
          (at: _d(_m(x)['at']), msg: '${_m(x)['msg'] ?? ''}'),
      ],
    );
  }
}

class DifficultyMix {
  const DifficultyMix({this.easy = 0.3, this.medium = 0.5, this.hard = 0.2});
  final double easy;
  final double medium;
  final double hard;

  factory DifficultyMix.fromJson(Map<String, dynamic> j) => DifficultyMix(
    easy: _dn(j['easy']) ?? 0.3,
    medium: _dn(j['medium']) ?? 0.5,
    hard: _dn(j['hard']) ?? 0.2,
  );
  Map<String, dynamic> toJson() => {
    'easy': easy,
    'medium': medium,
    'hard': hard,
  };
}

class ScopeConfig {
  const ScopeConfig({
    this.replenishEnabled = false,
    this.targetInventory = 10,
    this.minInventory = 5,
    this.batchSize = 2,
    this.allowAiTopUp = true,
    this.autoPublish = false,
    this.difficultyMix = const DifficultyMix(),
  });

  final bool replenishEnabled;
  final int targetInventory;
  final int minInventory;
  final int batchSize;
  final bool allowAiTopUp;
  final bool autoPublish;
  final DifficultyMix difficultyMix;

  ScopeConfig copyWith({
    bool? replenishEnabled,
    int? targetInventory,
    int? minInventory,
    int? batchSize,
    bool? allowAiTopUp,
    bool? autoPublish,
  }) => ScopeConfig(
    replenishEnabled: replenishEnabled ?? this.replenishEnabled,
    targetInventory: targetInventory ?? this.targetInventory,
    minInventory: minInventory ?? this.minInventory,
    batchSize: batchSize ?? this.batchSize,
    allowAiTopUp: allowAiTopUp ?? this.allowAiTopUp,
    autoPublish: autoPublish ?? this.autoPublish,
    difficultyMix: difficultyMix,
  );

  factory ScopeConfig.fromJson(Map<String, dynamic> j) => ScopeConfig(
    replenishEnabled: j['replenishEnabled'] as bool? ?? false,
    targetInventory: _i(j['targetInventory']),
    minInventory: _i(j['minInventory']),
    batchSize: _i(j['batchSize']),
    allowAiTopUp: j['allowAiTopUp'] as bool? ?? true,
    autoPublish: j['autoPublish'] as bool? ?? false,
    difficultyMix: DifficultyMix.fromJson(_m(j['difficultyMix'])),
  );

  /// Body for PUT /admin/paper-config (auto-publish only when changed: Super Admin).
  Map<String, dynamic> toJson({bool includeAutoPublish = false}) => {
    'replenishEnabled': replenishEnabled,
    'targetInventory': targetInventory,
    'minInventory': minInventory,
    'batchSize': batchSize,
    'allowAiTopUp': allowAiTopUp,
    if (includeAutoPublish) 'autoPublish': autoPublish,
  };
}

class PaperScope {
  const PaperScope({
    required this.scope,
    required this.examName,
    required this.patternId,
    required this.stage,
    required this.language,
    required this.patternAvailable,
    required this.config,
    required this.inventory,
    this.unavailableReason,
    this.activeJobStatus,
  });

  final String scope;
  final String examName;
  final String patternId;
  final String stage;
  final String language;
  final bool patternAvailable;
  final String? unavailableReason;
  final ScopeConfig config;

  /// Paper count per backend status ('published', 'pending_review', …).
  final Map<String, int> inventory;
  final String? activeJobStatus;

  int count(PaperStatus s) => inventory[s.json] ?? 0;

  factory PaperScope.fromJson(Map<String, dynamic> j) => PaperScope(
    scope: j['scope'] as String,
    examName: j['examName'] as String? ?? '',
    patternId: j['patternId'] as String,
    stage: j['stage'] as String? ?? '',
    language: j['language'] as String? ?? 'en',
    patternAvailable: j['patternAvailable'] as bool? ?? false,
    unavailableReason: j['unavailableReason'] as String?,
    config: ScopeConfig.fromJson(_m(j['config'])),
    inventory: {for (final e in _m(j['inventory']).entries) e.key: _i(e.value)},
    activeJobStatus: _m(j['activeJob'])['status'] as String?,
  );
}

class GlobalPaperConfig {
  const GlobalPaperConfig({
    this.autoPublishDisabled = false,
    this.monthlyAiQuestionBudget = 500,
    this.maxJobAttempts = 3,
  });
  final bool autoPublishDisabled;
  final int monthlyAiQuestionBudget;
  final int maxJobAttempts;

  factory GlobalPaperConfig.fromJson(Map<String, dynamic> j) =>
      GlobalPaperConfig(
        autoPublishDisabled: j['autoPublishDisabled'] as bool? ?? false,
        monthlyAiQuestionBudget: _i(j['monthlyAiQuestionBudget']),
        maxJobAttempts: _i(j['maxJobAttempts']),
      );
}

class PaperConfigOverview {
  const PaperConfigOverview({
    required this.global,
    required this.aiQuestionsThisMonth,
    required this.scopes,
  });
  final GlobalPaperConfig global;
  final int aiQuestionsThisMonth;
  final List<PaperScope> scopes;

  factory PaperConfigOverview.fromJson(Map<String, dynamic> j) =>
      PaperConfigOverview(
        global: GlobalPaperConfig.fromJson(_m(j['global'])),
        aiQuestionsThisMonth: _i(j['aiQuestionsThisMonth']),
        scopes: [for (final s in _l(j['scopes'])) PaperScope.fromJson(s)],
      );
}

class PaperUsage {
  const PaperUsage({
    required this.paperId,
    required this.title,
    required this.attempts,
    required this.completed,
    this.averagePercent,
  });
  final String paperId;
  final String title;
  final int attempts;
  final int completed;
  final double? averagePercent;

  factory PaperUsage.fromJson(Map<String, dynamic> j) => PaperUsage(
    paperId: j['paperId'] as String,
    title: j['title'] as String? ?? '',
    attempts: _i(j['attempts']),
    completed: _i(j['completed']),
    averagePercent: _dn(j['averagePercent']),
  );
}

class PaperStats {
  const PaperStats({
    required this.papers,
    required this.jobs,
    required this.aiQuestionsThisMonth,
    required this.aiBudget,
    required this.topPapers,
  });
  final Map<String, int> papers;
  final Map<String, int> jobs;
  final int aiQuestionsThisMonth;
  final int aiBudget;
  final List<PaperUsage> topPapers;

  factory PaperStats.fromJson(Map<String, dynamic> j) => PaperStats(
    papers: {for (final e in _m(j['papers']).entries) e.key: _i(e.value)},
    jobs: {for (final e in _m(j['jobs']).entries) e.key: _i(e.value)},
    aiQuestionsThisMonth: _i(j['aiQuestionsThisMonth']),
    aiBudget: _i(j['aiBudget']),
    topPapers: [for (final x in _l(j['topPapers'])) PaperUsage.fromJson(x)],
  );
}

abstract interface class PaperAdminRepository {
  Future<PaperPage> papers({PaperStatus? status});
  Future<PaperDetail> paper(String id);
  Future<PaperStats> stats();
  Future<PaperJob> generate(String patternId, String language, int count);

  /// [acknowledgeWarnings] = warning codes the reviewer saw and accepts; the
  /// server refuses approval / publication while a warning is unacknowledged.
  Future<PaperDetail> review(
    String id, {
    required bool approve,
    String? comment,
    List<String> acknowledgeWarnings,
  });
  Future<PaperDetail> publish(String id, {List<String> acknowledgeWarnings});
  Future<PaperDetail> unpublish(String id);
  Future<PaperDetail> revalidate(String id);
  Future<PaperDetail> replaceQuestion(String id, int index);
  Future<PaperDetail> newVersion(String id);
  Future<List<PaperJob>> jobs({String? status});
  Future<PaperJob> retryJob(String id);
  Future<PaperConfigOverview> config();
  Future<void> saveScope(
    String patternId,
    String language,
    ScopeConfig config, {
    bool includeAutoPublish,
  });
  Future<void> saveGlobal({
    bool? autoPublishDisabled,
    int? monthlyAiQuestionBudget,
  });
}
