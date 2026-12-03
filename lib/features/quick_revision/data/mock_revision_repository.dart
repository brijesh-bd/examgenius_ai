import '../domain/revision_models.dart';

/// In-memory Quick Revision for `flutter test` / USE_MOCK_BACKEND: two
/// subjects; Percentage already has a shared copy, other chapters are
/// "generated" on request. Same contract as the backend.
class MockRevisionRepository implements RevisionRepository {
  MockRevisionRepository({this.latency = const Duration(milliseconds: 120)});

  final Duration latency;
  int generateCalls = 0;
  final Map<String, RevisionCopy> _copies = {};
  final Map<String, RevisionEntry> _progress = {};

  static const _subjects = [
    (
      'quant',
      'Quantitative Aptitude',
      'mathematics',
      [
        ('quant.percentage', 'Percentage'),
        ('quant.profit_loss', 'Profit and Loss'),
        ('quant.time_work', 'Time and Work'),
      ],
    ),
    (
      'computer',
      'Computer Knowledge',
      'computer',
      [('computer.networking', 'Computer Networks')],
    ),
  ];

  /// Chapters split into learning units (parents: only the units open).
  static const _units = {
    'quant.time_work': [('quant.time_work.basics', 'Work and Efficiency')],
  };

  Future<void> _wait() => Future<void>.delayed(latency);
  String _k(RevisionKey k) => '${k.examId}|${k.itemId}|${k.language}';

  static RevisionContent sampleContent(String kind) => RevisionContent(
    overview: 'Percentage expresses a part of a whole per hundred.',
    formulas: kind == 'mathematics'
        ? const [
            RevisionFormula(
              group: 'Basics',
              name: 'Percentage formula',
              formula: 'Percentage = (Value ÷ Total) × 100',
              meaning: 'How much of the total the value is, out of 100.',
              symbols: [
                (symbol: 'Value', meaning: 'the part obtained', unit: ''),
                (symbol: 'Total', meaning: 'the whole', unit: ''),
              ],
              conditions: 'Total ≠ 0',
              exampleProblem: '400 marks out of 500?',
              exampleSteps: ['400 ÷ 500 = 0.8', '0.8 × 100 = 80'],
              exampleAnswer: '80%',
              shortcut: 'Divide by the total, move the decimal two places.',
            ),
          ]
        : const [],
    definitions: kind == 'computer'
        ? const [(term: 'Protocol', definition: 'Rules for communication.')]
        : const [],
    facts: const ['Fact one.', 'Fact two.'],
    tables: const [
      RevisionTableData(
        'Comparison',
        ['A', 'B'],
        [
          ['1', '2'],
        ],
      ),
    ],
    examPoints: const ['Identify the base value.'],
    lastMinute: const ['x% of y = y% of x.'],
    quiz: const [
      RevisionQuizItem(
        '20% of 50?',
        ['5', '10', '15', '20'],
        1,
        '0.2 × 50 = 10',
      ),
    ],
  );

  (String, String, String)? _find(String itemId) {
    for (final (_, sname, kind, chapters) in _subjects) {
      for (final (id, name) in chapters) {
        if (id == itemId) return (sname, kind, name);
        for (final (uid, uname) in _units[id] ?? const <(String, String)>[]) {
          if (uid == itemId) return (sname, kind, '$name › $uname');
        }
      }
    }
    return null;
  }

  /// Tests: a copy written by an older revision format (served, outdated).
  void seedOutdated(RevisionKey key) =>
      _copies[_k(key)] = _make(key, outdated: true);

  RevisionCopy _make(
    RevisionKey key, {
    String source = 'cache',
    bool outdated = false,
  }) {
    final f = _find(key.itemId)!;
    return RevisionCopy(
      outdated: outdated,
      id: 'rev_${key.itemId}_${key.language}${outdated ? '_v1' : ''}',
      examId: key.examId,
      itemId: key.itemId,
      chapter: f.$3,
      subjectName: f.$1,
      kind: RevisionKind.fromJson(f.$2),
      language: key.language,
      version: 1,
      status: 'published',
      content: sampleContent(f.$2),
      source: source,
    );
  }

  RevisionCopy _withFlags(RevisionCopy c, RevisionKey key) {
    final p = _progress[_k(key)];
    return c.withFlags(
      bookmarked: p?.bookmarked ?? false,
      revised: p?.revised ?? false,
    );
  }

  void _remember(RevisionKey key) {
    final f = _find(key.itemId)!;
    final prev = _progress[_k(key)];
    _progress[_k(key)] = RevisionEntry(
      examId: key.examId,
      examName: 'Mock Exam',
      itemId: key.itemId,
      chapter: f.$3,
      subjectName: f.$1,
      category: 'ssc',
      language: key.language,
      bookmarked: prev?.bookmarked ?? false,
      revised: prev?.revised ?? false,
      viewedAt: DateTime.now(),
    );
  }

  @override
  Future<RevisionTree> tree(String examId, String language) async {
    await _wait();
    // Percentage is "shared already" in English.
    _copies.putIfAbsent(
      _k(
        RevisionKey(examId: examId, itemId: 'quant.percentage', language: 'en'),
      ),
      () => _make(
        RevisionKey(examId: examId, itemId: 'quant.percentage', language: 'en'),
      ),
    );
    RevisionNode node(
      String id,
      String name, [
      List<RevisionNode> units = const [],
    ]) {
      final key = RevisionKey(examId: examId, itemId: id, language: language);
      final p = _progress[_k(key)];
      return RevisionNode(
        id: id,
        name: name,
        available: _copies.containsKey(_k(key)),
        bookmarked: p?.bookmarked ?? false,
        revised: p?.revised ?? false,
        units: units,
      );
    }

    return RevisionTree(
      examId: examId,
      examName: 'Mock Exam',
      categoryId: 'ssc',
      subjects: [
        for (final (id, name, kind, chapters) in _subjects)
          RevisionSubject(
            id: id,
            name: name,
            kind: RevisionKind.fromJson(kind),
            chapters: [
              for (final (cid, cname) in chapters)
                node(cid, cname, [
                  for (final (uid, uname)
                      in _units[cid] ?? const <(String, String)>[])
                    node(uid, uname),
                ]),
            ],
          ),
      ],
      recent: _progress.values.where((e) => e.examId == examId).toList(),
    );
  }

  @override
  Future<RevisionCopy?> content(RevisionKey key) async {
    await _wait();
    final c = _copies[_k(key)];
    if (c == null) return null;
    _remember(key);
    return _withFlags(c, key);
  }

  @override
  Future<RevisionCopy> generate(RevisionKey key) async {
    await _wait();
    var c = _copies[_k(key)];
    // Like the backend: no current-format copy (none, or only an outdated one) → new AI copy.
    if (c == null || c.outdated) {
      generateCalls++;
      c = _copies[_k(key)] = _make(key, source: 'ai');
    }
    _remember(key);
    return _withFlags(c, key);
  }

  @override
  Future<RevisionEntry> setFlags(
    RevisionKey key, {
    bool? bookmarked,
    bool? revised,
  }) async {
    await _wait();
    _remember(key);
    final e = _progress[_k(key)]!;
    return _progress[_k(key)] = RevisionEntry(
      examId: e.examId,
      examName: e.examName,
      itemId: e.itemId,
      chapter: e.chapter,
      subjectName: e.subjectName,
      category: e.category,
      language: e.language,
      viewedAt: e.viewedAt,
      bookmarked: bookmarked ?? e.bookmarked,
      revised: revised ?? e.revised,
    );
  }

  @override
  Future<List<RevisionSearchHit>> search(
    String examId,
    String language,
    String query,
  ) async {
    await _wait();
    final q = query.toLowerCase();
    return [
      for (final (_, sname, _, chapters) in _subjects)
        for (final (id, name) in chapters)
          if (name.toLowerCase().contains(q))
            RevisionSearchHit(
              itemId: id,
              name: name,
              subjectName: sname,
              available: _copies.containsKey(
                _k(RevisionKey(examId: examId, itemId: id, language: language)),
              ),
            ),
    ];
  }

  @override
  Future<Map<String, int>> librarySummary() async {
    await _wait();
    final out = <String, int>{};
    for (final e in _progress.values) {
      out[e.category ?? ''] = (out[e.category ?? ''] ?? 0) + 1;
    }
    return out;
  }

  @override
  Future<List<RevisionEntry>> library(
    String category, {
    bool bookmarked = false,
  }) async {
    await _wait();
    return _progress.values
        .where((e) => e.category == category && (!bookmarked || e.bookmarked))
        .toList();
  }
}
