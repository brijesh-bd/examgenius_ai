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

/// Filters for one list request. `month == null` = the six-month window.
@immutable
class CaQuery {
  const CaQuery({
    this.month,
    this.week,
    this.category,
    this.q = '',
    this.examId,
    this.language = 'en',
  });
  final CaMonth? month;
  final int? week;
  final String? category;
  final String q;
  final String? examId;
  final String language;

  CaQuery copyWith({
    CaMonth? Function()? month,
    int? Function()? week,
    String? Function()? category,
    String? q,
    String? Function()? examId,
    String? language,
  }) {
    final m = month != null ? month() : this.month;
    return CaQuery(
      month: m,
      // A week only makes sense inside the month it was picked in.
      week: week != null ? week() : (m == this.month ? this.week : null),
      category: category != null ? category() : this.category,
      q: q ?? this.q,
      examId: examId != null ? examId() : this.examId,
      language: language ?? this.language,
    );
  }

  Map<String, String> toParams() => {
    if (month != null) 'year': '${month!.year}',
    if (month != null) 'month': '${month!.month}',
    if (month != null && week != null) 'week': '$week',
    'category': ?category,
    if (q.trim().isNotEmpty) 'q': q.trim(),
    'examId': ?examId,
    'language': language,
  };

  @override
  bool operator ==(Object other) =>
      other is CaQuery &&
      other.month == month &&
      other.week == week &&
      other.category == category &&
      other.q == q &&
      other.examId == examId &&
      other.language == language;
  @override
  int get hashCode => Object.hash(month, week, category, q, examId, language);
}

@immutable
class CaPage {
  const CaPage({required this.items, required this.total});
  final List<CaItem> items;
  final int total;
}

abstract interface class CurrentAffairsRepository {
  Future<List<CaCategory>> categories();
  Future<CaMonths> months({String? examId});
  Future<CaPage> list(CaQuery query, {int page = 1});
}
