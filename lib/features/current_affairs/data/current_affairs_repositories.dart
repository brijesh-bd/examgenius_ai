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

  @override
  Future<CaPage> list(CaQuery query, {int page = 1}) async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    final m = query.month;
    final q = query.q.trim().toLowerCase();
    final items = _items.where((i) {
      final parts = i.publishedOn.split('-').map(int.parse).toList();
      if (m != null && (parts[0] != m.year || parts[1] != m.month)) {
        return false;
      }
      if (query.week != null && i.week != query.week) return false;
      if (query.category != null && i.category != query.category) return false;
      if (q.isNotEmpty && !i.title.toLowerCase().contains(q)) return false;
      return true;
    }).toList();
    return CaPage(items: items, total: items.length);
  }
}
