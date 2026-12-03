import '../../../core/network/api_client.dart';
import '../domain/current_affairs_models.dart';

class ApiCurrentAffairsRepository implements CurrentAffairsRepository {
  ApiCurrentAffairsRepository(this._api);
  final ApiClient _api;

  @override
  Future<List<CaCategory>> categories() async {
    final r = await _api.get('/current-affairs/categories');
    return [
      for (final c in r['categories'] as List)
        CaCategory.fromJson(c as Map<String, dynamic>),
    ];
  }

  @override
  Future<CaMonths> months({String? examId}) async {
    final q = examId == null
        ? ''
        : '?examId=${Uri.encodeQueryComponent(examId)}';
    return CaMonths.fromJson(await _api.get('/current-affairs/months$q'));
  }

  @override
  Future<CaPage> list(CaQuery query, {int page = 1}) async {
    final params = {...query.toParams(), 'page': '$page'};
    final r = await _api.get(
      '/current-affairs?${Uri(queryParameters: params).query}',
    );
    return CaPage(
      items: [
        for (final i in r['items'] as List)
          CaItem.fromJson(i as Map<String, dynamic>),
      ],
      total: r['total'] as int,
    );
  }

  @override
  Future<CaSelectionInfo> selection(CaQuery query) async {
    final r = await _api.get(
      '/current-affairs/selection?${Uri(queryParameters: query.selectionParams()).query}',
    );
    return CaSelectionInfo.fromJson(r);
  }

  @override
  Future<CaLearnResult> learn(
    CaLearnType type,
    CaQuery query, {
    required String examId,
    int? count,
    String? requestKey,
  }) async {
    final sel = Map<String, String>.of(query.selectionParams())
      ..remove('examId');
    final r = await _api.post(
      '/current-affairs/learn/${type.path}',
      {
        'examId': examId,
        'language': query.language,
        'selection': sel,
        'count': ?count,
        'requestKey': ?requestKey,
      },
      // Generation can take a few minutes; the server waits for a concurrent copy.
      const Duration(minutes: 6),
    );
    // 202: another request is preparing the same content (Dio treats it as success).
    if (r['code'] == 'CA_GENERATING') {
      throw ApiException(
        r['error'] as String? ?? '',
        statusCode: 202,
        code: 'CA_GENERATING',
      );
    }
    return CaLearnResult(
      type: type,
      source: r['source'] as String? ?? 'ai',
      noteId: (r['note'] as Map?)?['id'] as String?,
      revision: (r['copy'] as Map?)?.cast<String, dynamic>(),
      session: (r['session'] as Map?)?.cast<String, dynamic>(),
    );
  }
}

/// Offline / test data. Clearly sample content: it is never shown by the
/// real app (Api repository is the default).
class MockCurrentAffairsRepository implements CurrentAffairsRepository {
  static const _cats = [
    CaCategory(id: 'national', en: 'National Affairs', hi: 'राष्ट्रीय मामले'),
    CaCategory(
      id: 'banking_financial',
      en: 'Banking and Financial Awareness',
      hi: 'बैंकिंग और वित्तीय जागरूकता',
    ),
    CaCategory(id: 'sports', en: 'Sports', hi: 'खेल'),
  ];

  static final _items = [
    const CaItem(
      id: 'm1',
      publishedOn: '2026-11-20',
      week: 3,
      category: 'banking_financial',
      topic: 'Monetary Policy',
      title: 'Sample item: policy review',
      summary: 'Sample summary for offline mode.',
      keyFacts: ['Sample fact'],
      sources: [
        CaSource(
          url: 'https://example.gov.in/sample',
          publisher: 'Sample Ministry',
          primary: true,
        ),
      ],
      examRelevance: ['banking'],
    ),
    const CaItem(
      id: 'm2',
      publishedOn: '2026-12-01',
      week: 1,
      category: 'sports',
      topic: 'Chess',
      title: 'Sample item: tournament result',
      summary: 'Second sample summary.',
      keyFacts: [],
      sources: [
        CaSource(
          url: 'https://example.org/sample-2',
          publisher: 'Sample Federation',
          primary: false,
        ),
      ],
      examRelevance: ['ssc', 'railway'],
    ),
  ];

  @override
  Future<List<CaCategory>> categories() async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    return _cats;
  }

  @override
  Future<CaMonths> months({String? examId}) async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    return const CaMonths(
      window: [
        CaMonth(year: 2026, month: 12, count: 1, weeks: {1: 1}),
        CaMonth(year: 2026, month: 11, count: 1, weeks: {3: 1}),
        CaMonth(year: 2026, month: 10, count: 0),
        CaMonth(year: 2026, month: 9, count: 0),
        CaMonth(year: 2026, month: 8, count: 0),
        CaMonth(year: 2026, month: 7, count: 0),
      ],
      archive: [CaMonth(year: 2026, month: 3, count: 0)],
    );
  }

  List<CaItem> _match(CaQuery query, {bool ignoreTopic = false}) {
    final q = query.q.trim().toLowerCase();
    return _items.where((i) {
      final parts = i.publishedOn.split('-').map(int.parse).toList();
      final date = DateTime(parts[0], parts[1], parts[2]);
      if (query.isRange &&
          (date.isBefore(query.from!) || date.isAfter(query.to!))) {
        return false;
      }
      if (!query.isRange &&
          query.months.isNotEmpty &&
          !query.months.any((m) => m.year == parts[0] && m.month == parts[1])) {
        return false;
      }
      if (query.week != null && i.week != query.week) return false;
      if (query.category != null && i.category != query.category) return false;
      if (!ignoreTopic && query.topic != null && i.topic != query.topic) {
        return false;
      }
      if (q.isNotEmpty && !i.title.toLowerCase().contains(q)) return false;
      return true;
    }).toList();
  }

  @override
  Future<CaPage> list(CaQuery query, {int page = 1}) async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    final items = _match(query);
    return CaPage(items: items, total: items.length);
  }

  @override
  Future<CaSelectionInfo> selection(CaQuery query) async {
    await Future<void>.delayed(const Duration(milliseconds: 40));
    final topics = <String, int>{};
    for (final i in _match(query, ignoreTopic: true)) {
      topics[i.topic] = (topics[i.topic] ?? 0) + 1;
    }
    return CaSelectionInfo(
      total: _match(query).length,
      topics: [for (final e in topics.entries) CaFacet(e.key, e.value)],
    );
  }

  /// Tests: make the next [learn] call fail with this error.
  Object? failWith;

  /// Tests: what [learn] reports as its source ('ai', 'cache', 'saved').
  String learnSource = 'ai';
  final List<CaLearnType> learnCalls = [];

  @override
  Future<CaLearnResult> learn(
    CaLearnType type,
    CaQuery query, {
    required String examId,
    int? count,
    String? requestKey,
  }) async {
    learnCalls.add(type);
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final e = failWith;
    if (e != null) {
      failWith = null;
      throw e;
    }
    return CaLearnResult(
      type: type,
      source: learnSource,
      noteId: type == CaLearnType.notes ? 'sample-ca-note' : null,
    );
  }
}
