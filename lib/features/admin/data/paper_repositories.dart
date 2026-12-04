import '../../../core/network/api_client.dart';
import '../../practice_test/domain/question_visual.dart';
import '../domain/paper_models.dart';

class ApiPaperAdminRepository implements PaperAdminRepository {
  ApiPaperAdminRepository(this._api);
  final ApiClient _api;

  String _e(String s) => Uri.encodeComponent(s);
  Future<PaperDetail> _detail(Future<Map<String, dynamic>> f) async =>
      PaperDetail.fromJson(await f);

  @override
  Future<PaperPage> papers({PaperStatus? status}) async => PaperPage.fromJson(
    await _api.get(
      '/admin/papers?pageSize=100${status == null ? '' : '&status=${status.json}'}',
    ),
  );

  @override
  Future<PaperDetail> paper(String id) =>
      _detail(_api.get('/admin/papers/${_e(id)}'));

  @override
  Future<PaperStats> stats() async =>
      PaperStats.fromJson(await _api.get('/admin/papers/stats'));

  @override
  Future<PaperJob> generate(
    String patternId,
    String language,
    int count,
  ) async {
    final r = await _api.post('/admin/papers/generate', {
      'patternId': patternId,
      'language': language,
      'count': count,
    });
    return PaperJob.fromJson((r['job'] as Map).cast<String, dynamic>());
  }

  @override
  Future<PaperDetail> review(
    String id, {
    required bool approve,
    String? comment,
    List<String> acknowledgeWarnings = const [],
  }) => _detail(
    _api.post('/admin/papers/${_e(id)}/review', {
      'action': approve ? 'approve' : 'reject',
      'comment': ?comment,
      if (acknowledgeWarnings.isNotEmpty)
        'acknowledgeWarnings': acknowledgeWarnings,
    }),
  );

  @override
  Future<PaperDetail> publish(
    String id, {
    List<String> acknowledgeWarnings = const [],
  }) => _detail(
    _api.post('/admin/papers/${_e(id)}/publish', {
      if (acknowledgeWarnings.isNotEmpty)
        'acknowledgeWarnings': acknowledgeWarnings,
    }),
  );

  @override
  Future<PaperDetail> unpublish(String id) =>
      _detail(_api.post('/admin/papers/${_e(id)}/unpublish', {}));

  @override
  Future<PaperDetail> revalidate(String id) =>
      _detail(_api.post('/admin/papers/${_e(id)}/revalidate', {}));

  @override
  Future<PaperDetail> replaceQuestion(String id, int index) => _detail(
    _api.post('/admin/papers/${_e(id)}/questions/$index/replace', {}),
  );

  @override
  Future<PaperDetail> newVersion(String id) =>
      _detail(_api.post('/admin/papers/${_e(id)}/new-version', {}));

  @override
  Future<List<PaperJob>> jobs({String? status}) async {
    final r = await _api.get(
      '/admin/paper-jobs?pageSize=50${status == null ? '' : '&status=$status'}',
    );
    return [
      for (final x in r['items'] as List)
        PaperJob.fromJson((x as Map).cast<String, dynamic>()),
    ];
  }

  @override
  Future<PaperJob> retryJob(String id) async {
    final r = await _api.post('/admin/paper-jobs/${_e(id)}/retry', {});
    return PaperJob.fromJson((r['job'] as Map).cast<String, dynamic>());
  }

  @override
  Future<PaperConfigOverview> config() async =>
      PaperConfigOverview.fromJson(await _api.get('/admin/paper-config'));

  @override
  Future<void> saveScope(
    String patternId,
    String language,
    ScopeConfig config, {
    bool includeAutoPublish = false,
  }) async {
    await _api.put(
      '/admin/paper-config/${_e(patternId)}/$language',
      config.toJson(includeAutoPublish: includeAutoPublish),
    );
  }

  @override
  Future<void> saveGlobal({
    bool? autoPublishDisabled,
    int? monthlyAiQuestionBudget,
  }) async {
    await _api.put('/admin/paper-config-global', {
      'autoPublishDisabled': ?autoPublishDisabled,
      'monthlyAiQuestionBudget': ?monthlyAiQuestionBudget,
    });
  }
}

/// Offline demo / widget tests: one paper per status, in memory.
class MockPaperAdminRepository implements PaperAdminRepository {
  MockPaperAdminRepository() {
    for (final s in [
      PaperStatus.pendingReview,
      PaperStatus.published,
      PaperStatus.failed,
    ]) {
      _papers['p_${s.json}'] = _make('p_${s.json}', s);
    }
  }

  final Map<String, PaperDetail> _papers = {};
  final List<PaperJob> _jobs = [
    const PaperJob(
      id: 'job_failed',
      scope: 'ssc_cgl:tier_1:hi',
      language: 'hi',
      status: 'failed',
      requested: 1,
      produced: 0,
      trigger: 'replenish',
      errorCode: 'INSUFFICIENT_QUESTIONS',
      errorMessage: 'Not enough approved questions for Quantitative Aptitude.',
      patternId: 'ssc_cgl:tier_1',
      attempts: 3,
      log: [
        (
          at: null,
          msg: 'Attempt 3 of 3 stopped: not enough approved questions.',
        ),
      ],
    ),
  ];
  ScopeConfig _cfg = const ScopeConfig();
  GlobalPaperConfig _global = const GlobalPaperConfig();

  static PaperDetail _make(String id, PaperStatus s, {int version = 1}) {
    final failed = s == PaperStatus.failed;
    return PaperDetail(
      summary: PaperSummary(
        id: id,
        title: 'SSC CGL Tier 1 — Mock ${id.hashCode.abs() % 9 + 1}',
        examName: 'SSC CGL',
        stage: 'Tier 1',
        language: 'en',
        status: s,
        totalQuestions: 2,
        totalMarks: 4,
        durationMinutes: 60,
        version: version,
        validationPassed: !failed,
        errorCount: failed ? 1 : 0,
        warningCount: 1,
      ),
      questions: [
        for (var i = 0; i < 2; i++)
          PaperQuestion(
            bankId: 'b$i',
            question: 'Sample question ${i + 1}?',
            options: const ['A', 'B', 'C', 'D'],
            correctIndex: i,
            explanation: 'Because.',
            section: 'General Intelligence',
            subjectName: 'Reasoning',
            topicName: 'Analogy',
            difficulty: 'medium',
            marks: 2,
            negative: 0.5,
            // Q1 is a Data Interpretation question with its chart.
            visual: i == 0
                ? QuestionVisual.tryParse({
                    'type': 'bar',
                    'title': 'Annual Sales',
                    'categories': ['2022', '2023'],
                    'series': [
                      {
                        'name': 'Sales',
                        'data': [120, 180],
                      },
                    ],
                  })
                : null,
          ),
      ],
      errors: failed
          ? const [
              ValidationIssue(
                code: 'QUESTION_NOT_APPROVED',
                message: 'Q1 is pending in the question bank.',
                index: 0,
              ),
            ]
          : const [],
      warnings: const [
        ValidationIssue(
          code: 'DIFFICULTY_MIX',
          message: '60% medium (target 50%).',
        ),
      ],
    );
  }

  PaperDetail _set(String id, PaperStatus s, {List<String>? acknowledged}) {
    final p = _papers[id]!;
    final next = _make(id, s, version: p.summary.version);
    return _papers[id] = PaperDetail(
      summary: next.summary,
      questions: next.questions,
      errors: next.errors,
      warnings: next.warnings,
      supersedes: next.supersedes,
      // Like the server: accepted warnings are remembered for publication.
      acknowledgedWarnings: {
        ...p.acknowledgedWarnings,
        ...?acknowledged,
      }.toList(),
    );
  }

  @override
  Future<PaperPage> papers({PaperStatus? status}) async {
    final items = [
      for (final p in _papers.values)
        if (status == null || p.summary.status == status) p.summary,
    ];
    return PaperPage(items: items, total: items.length);
  }

  @override
  Future<PaperDetail> paper(String id) async => _papers[id]!;

  @override
  Future<PaperStats> stats() async => PaperStats(
    papers: {
      for (final s in PaperStatus.values)
        s.json: _papers.values.where((p) => p.summary.status == s).length,
    },
    jobs: const {'queued': 0, 'running': 0, 'succeeded': 3, 'failed': 1},
    aiQuestionsThisMonth: 12,
    aiBudget: _global.monthlyAiQuestionBudget,
    topPapers: const [
      PaperUsage(
        paperId: 'p_published',
        title: 'SSC CGL Tier 1 — Mock 1',
        attempts: 40,
        completed: 31,
        averagePercent: 58.5,
      ),
    ],
  );

  @override
  Future<PaperJob> generate(
    String patternId,
    String language,
    int count,
  ) async {
    final j = PaperJob(
      id: 'job_${_jobs.length}',
      scope: '$patternId:$language',
      language: language,
      status: 'queued',
      requested: count,
      produced: 0,
      trigger: 'manual',
    );
    _jobs.insert(0, j);
    return j;
  }

  @override
  Future<PaperDetail> review(
    String id, {
    required bool approve,
    String? comment,
    List<String> acknowledgeWarnings = const [],
  }) async {
    if (approve) _requireAck(id, acknowledgeWarnings);
    return _set(
      id,
      approve ? PaperStatus.approved : PaperStatus.rejected,
      acknowledged: approve ? acknowledgeWarnings : null,
    );
  }

  @override
  Future<PaperDetail> publish(
    String id, {
    List<String> acknowledgeWarnings = const [],
  }) async {
    _requireAck(id, acknowledgeWarnings);
    return _set(id, PaperStatus.published, acknowledged: acknowledgeWarnings);
  }

  /// Warning codes sent with the last approve / publish (tests).
  List<String> lastAcknowledged = const [];

  /// Same rule as the server: every current warning must be acknowledged.
  void _requireAck(String id, List<String> acknowledged) {
    final p = _papers[id]!;
    final missing = p.warnings
        .where(
          (w) =>
              !acknowledged.contains(w.code) &&
              !p.acknowledgedWarnings.contains(w.code),
        )
        .toList();
    if (missing.isNotEmpty) {
      throw const ApiException(
        'Review these warnings first.',
        statusCode: 409,
        code: 'WARNINGS_NOT_ACKNOWLEDGED',
      );
    }
    lastAcknowledged = acknowledged;
  }

  @override
  Future<PaperDetail> unpublish(String id) async =>
      _set(id, PaperStatus.unpublished);

  @override
  Future<PaperDetail> revalidate(String id) async => _papers[id]!;

  @override
  Future<PaperDetail> replaceQuestion(String id, int index) async =>
      _papers[id]!;

  @override
  Future<PaperDetail> newVersion(String id) async {
    final p = _papers[id]!;
    final nid = '${id}_v${p.summary.version + 1}';
    return _papers[nid] = _make(
      nid,
      PaperStatus.pendingReview,
      version: p.summary.version + 1,
    );
  }

  @override
  Future<List<PaperJob>> jobs({String? status}) async => [
    for (final j in _jobs)
      if (status == null || j.status == status) j,
  ];

  @override
  Future<PaperJob> retryJob(String id) async =>
      generate('ssc_cgl:tier_1', 'hi', 1);

  @override
  Future<PaperConfigOverview> config() async => PaperConfigOverview(
    global: _global,
    aiQuestionsThisMonth: 12,
    scopes: [
      PaperScope(
        scope: 'ssc_cgl:tier_1:en',
        examName: 'SSC CGL',
        patternId: 'ssc_cgl:tier_1',
        stage: 'Tier 1',
        language: 'en',
        patternAvailable: true,
        config: _cfg,
        inventory: {
          for (final s in PaperStatus.values)
            s.json: _papers.values.where((p) => p.summary.status == s).length,
        },
      ),
      const PaperScope(
        scope: 'ibps_po:prelims:en',
        examName: 'IBPS PO',
        patternId: 'ibps_po:prelims',
        stage: 'Prelims',
        language: 'en',
        patternAvailable: false,
        unavailableReason: 'MARKING_NOT_VERIFIED',
        config: ScopeConfig(),
        inventory: {},
      ),
    ],
  );

  @override
  Future<void> saveScope(
    String patternId,
    String language,
    ScopeConfig config, {
    bool includeAutoPublish = false,
  }) async {
    _cfg = includeAutoPublish
        ? config
        : config.copyWith(autoPublish: _cfg.autoPublish);
  }

  @override
  Future<void> saveGlobal({
    bool? autoPublishDisabled,
    int? monthlyAiQuestionBudget,
  }) async {
    _global = GlobalPaperConfig(
      autoPublishDisabled: autoPublishDisabled ?? _global.autoPublishDisabled,
      monthlyAiQuestionBudget:
          monthlyAiQuestionBudget ?? _global.monthlyAiQuestionBudget,
    );
  }
}
