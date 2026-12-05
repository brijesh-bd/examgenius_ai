import 'package:flutter/foundation.dart';

/// One category (backend `CA_CATEGORIES`).
@immutable
class CaCategory {
  const CaCategory({required this.id, required this.en, required this.hi});
  final String id;
  final String en;
  final String hi;

  String label(String languageCode) => languageCode == 'hi' ? hi : en;

  factory CaCategory.fromJson(Map<String, dynamic> j) => CaCategory(
    id: j['id'] as String,
    en: j['en'] as String,
    hi: j['hi'] as String,
  );
}

/// A month with its verified-item counts per week (1–5).
@immutable
class CaMonth {
  const CaMonth({
    required this.year,
    required this.month,
    required this.count,
    this.weeks = const {},
  });
  final int year;
  final int month;
  final int count;
  final Map<int, int> weeks;

  factory CaMonth.fromJson(Map<String, dynamic> j) => CaMonth(
    year: j['year'] as int,
    month: j['month'] as int,
    count: j['count'] as int? ?? 0,
    weeks: {
      for (final e in ((j['weeks'] as Map?) ?? const {}).entries)
        int.parse('${e.key}'): e.value as int,
    },
  );

  @override
  bool operator ==(Object other) =>
      other is CaMonth && other.year == year && other.month == month;
  @override
  int get hashCode => Object.hash(year, month);
}

/// Latest six months (window) + older months (archive, never deleted).
@immutable
class CaMonths {
  const CaMonths({required this.window, required this.archive});
  final List<CaMonth> window;
  final List<CaMonth> archive;

  factory CaMonths.fromJson(Map<String, dynamic> j) => CaMonths(
    window: [
      for (final m in (j['window'] as List? ?? const []))
        CaMonth.fromJson(m as Map<String, dynamic>),
    ],
    archive: [
      for (final m in (j['archive'] as List? ?? const []))
        CaMonth.fromJson(m as Map<String, dynamic>),
    ],
  );
}

@immutable
class CaSource {
  const CaSource({
    required this.url,
    required this.publisher,
    required this.primary,
  });
  final String url;
  final String publisher;

  /// Official / primary publisher (government, RBI, PIB, UN …).
  final bool primary;

  factory CaSource.fromJson(Map<String, dynamic> j) => CaSource(
    url: j['url'] as String,
    publisher: j['publisher'] as String,
    primary: j['primary'] as bool? ?? false,
  );
}

@immutable
class CaItem {
  const CaItem({
    required this.id,
    required this.publishedOn,
    required this.week,
    required this.category,
    required this.topic,
    required this.title,
    required this.summary,
    required this.keyFacts,
    required this.sources,
    required this.examRelevance,
    this.translationMissing = false,
  });
  final String id;
  final String publishedOn;
  final int week;
  final String category;
  final String topic;
  final String title;
  final String summary;
  final List<String> keyFacts;
  final List<CaSource> sources;
  final List<String> examRelevance;

  /// Hindi requested but only English exists (English is shown).
  final bool translationMissing;

  factory CaItem.fromJson(Map<String, dynamic> j) => CaItem(
    id: j['id'] as String,
    publishedOn: j['publishedOn'] as String,
    week: j['week'] as int,
    category: j['category'] as String,
    topic: j['topic'] as String,
    title: j['title'] as String,
    summary: j['summary'] as String,
    keyFacts: [for (final f in (j['keyFacts'] as List? ?? const [])) '$f'],
    sources: [
      for (final s in (j['sources'] as List? ?? const []))
        CaSource.fromJson(s as Map<String, dynamic>),
    ],
    examRelevance: [
      for (final e in (j['examRelevance'] as List? ?? const [])) '$e',
    ],
    translationMissing: j['translationMissing'] as bool? ?? false,
  );
}

/// Filters for one selection. Period (one of):
/// - none: the moving six-month window (browse only; learning needs a period),
/// - one month in [months] (+ optional [week] 1–5: days 1–7, 8–14, 15–21, 22–28, 29–31),
/// - several months (up to [maxMonths]),
/// - a date range [from]–[to] (inclusive, at most 366 days).
@immutable
class CaQuery {
  const CaQuery({
    this.months = const [],
    this.week,
    this.from,
    this.to,
    this.category,
    this.topic,
    this.q = '',
    this.examId,
    this.language = 'en',
  });

  static const maxMonths = 12;

  final List<CaMonth> months;
  final int? week;
  final DateTime? from;
  final DateTime? to;
  final String? category;
  final String? topic;
  final String q;
  final String? examId;
  final String language;

  /// The single selected month (week chips apply only then).
  CaMonth? get month =>
      months.length == 1 && from == null ? months.single : null;
  bool get isRange => from != null && to != null;

  /// A concrete period was chosen (required for the learning actions).
  bool get hasPeriod => months.isNotEmpty || isRange;

  CaQuery copyWith({
    List<CaMonth>? months,
    int? Function()? week,
    (DateTime, DateTime)? Function()? range,
    String? Function()? category,
    String? Function()? topic,
    String? q,
    String? Function()? examId,
    String? language,
  }) {
    final r = range?.call();
    final rangeChanged = range != null;
    final nextMonths = rangeChanged && r != null
        ? const <CaMonth>[]
        : (months ?? this.months);
    final monthChanged = months != null || rangeChanged;
    final next = CaQuery(
      months: nextMonths,
      week: week != null ? week() : (monthChanged ? null : this.week),
      from: rangeChanged ? r?.$1 : (months != null ? null : from),
      to: rangeChanged ? r?.$2 : (months != null ? null : to),
      category: category != null ? category() : this.category,
      // A topic belongs to the old selection: drop it when period, exam or category change.
      topic: topic != null
          ? topic()
          : (monthChanged || category != null || examId != null
                ? null
                : this.topic),
      q: q ?? this.q,
      examId: examId != null ? examId() : this.examId,
      language: language ?? this.language,
    );
    return next;
  }

  static String _d(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  static String _m(CaMonth m) =>
      '${m.year}-${m.month.toString().padLeft(2, '0')}';

  /// Selection keys shared by listing and generation (backend `parseSelection`).
  Map<String, String> selectionParams() {
    final one = month;
    return {
      if (isRange) ...{'from': _d(from!), 'to': _d(to!)},
      if (!isRange && one != null) ...{
        'year': '${one.year}',
        'month': '${one.month}',
        if (week != null) 'week': '$week',
      },
      if (!isRange && months.length > 1) 'months': months.map(_m).join(','),
      'category': ?category,
      'topic': ?topic,
      if (q.trim().isNotEmpty) 'q': q.trim(),
      'examId': ?examId,
    };
  }

  Map<String, String> toParams() => {
    ...selectionParams(),
    'language': language,
  };

  @override
  bool operator ==(Object other) =>
      other is CaQuery &&
      listEquals(other.months, months) &&
      other.week == week &&
      other.from == from &&
      other.to == to &&
      other.category == category &&
      other.topic == topic &&
      other.q == q &&
      other.examId == examId &&
      other.language == language;
  @override
  int get hashCode => Object.hash(
    Object.hashAll(months),
    week,
    from,
    to,
    category,
    topic,
    q,
    examId,
    language,
  );
}

@immutable
class CaPage {
  const CaPage({required this.items, required this.total});
  final List<CaItem> items;
  final int total;
}

@immutable
class CaFacet {
  const CaFacet(this.id, this.count);
  final String id;
  final int count;
}

/// What a selection contains (verified records only).
@immutable
class CaSelectionInfo {
  const CaSelectionInfo({
    required this.total,
    this.topics = const [],
    this.categories = const [],
  });
  final int total;
  final List<CaFacet> topics;
  final List<CaFacet> categories;

  factory CaSelectionInfo.fromJson(Map<String, dynamic> j) {
    List<CaFacet> facets(Object? l) => [
      for (final f in (l as List? ?? const []))
        CaFacet('${(f as Map)['id']}', (f['count'] as num).toInt()),
    ];
    return CaSelectionInfo(
      total: (j['total'] as num? ?? 0).toInt(),
      topics: facets(j['topics']),
      categories: facets(j['categories']),
    );
  }
}

/// The four learning actions on a selection.
enum CaLearnType {
  notes,
  revision,
  practice,
  mock;

  String get path => name;
}

/// Outcome of a learning action. [source]: 'ai' (just generated), 'cache'
/// (shared copy reused), 'saved' (this student's own copy).
@immutable
class CaLearnResult {
  const CaLearnResult({
    required this.type,
    required this.source,
    this.noteId,
    this.revision,
    this.session,
  });
  final CaLearnType type;
  final String source;
  final String? noteId;
  final Map<String, dynamic>? revision;
  final Map<String, dynamic>? session;

  bool get reused => source == 'cache' || source == 'saved';
}

abstract interface class CurrentAffairsRepository {
  Future<List<CaCategory>> categories();
  Future<CaMonths> months({String? examId});
  Future<CaPage> list(CaQuery query, {int page = 1});
  Future<CaSelectionInfo> selection(CaQuery query);

  /// Generates (or reuses) learning content for exactly this selection.
  Future<CaLearnResult> learn(
    CaLearnType type,
    CaQuery query, {
    required String examId,
    int? count,
    String? requestKey,
  });
}
