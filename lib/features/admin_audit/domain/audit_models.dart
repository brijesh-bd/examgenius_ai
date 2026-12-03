import 'package:flutter/foundation.dart';

/// A syllabus node as the audit lists it.
@immutable
class AuditNode {
  const AuditNode({
    required this.nodeId,
    required this.titleEn,
    required this.titleHi,
    this.extra,
  });
  final String nodeId;
  final String titleEn;
  final String titleHi;

  /// Issue codes, replacement id, superseding subject … (shown as a caption).
  final String? extra;

  String title(String lang) =>
      lang == 'hi' && titleHi.isNotEmpty ? titleHi : titleEn;

  factory AuditNode.fromJson(Map<String, dynamic> j, {String? extra}) =>
      AuditNode(
        nodeId: j['nodeId'] as String,
        titleEn: j['titleEn'] as String? ?? '',
        titleHi: j['titleHi'] as String? ?? '',
        extra: extra,
      );
}

@immutable
class AuditSource {
  const AuditSource({
    required this.id,
    required this.known,
    required this.official,
    this.name,
    this.title,
    this.url,
  });
  final String id;
  final bool known;
  final bool official;
  final String? name;
  final String? title;
  final String? url;

  factory AuditSource.fromJson(Map<String, dynamic> j) => AuditSource(
    id: j['id'] as String,
    known: j['known'] as bool? ?? false,
    official: j['official'] as bool? ?? false,
    name: j['name'] as String?,
    title: j['title'] as String?,
    url: j['url'] as String?,
  );
}

@immutable
class AuditChapter {
  const AuditChapter({
    required this.node,
    required this.status,
    required this.leaves,
    required this.topics,
    required this.sources,
    this.supersededBy,
  });
  final AuditNode node;
  final String status;
  final int leaves;
  final int topics;
  final List<String> sources;
  final String? supersededBy;

  factory AuditChapter.fromJson(Map<String, dynamic> j) => AuditChapter(
    node: AuditNode.fromJson(j),
    status: j['status'] as String? ?? 'draft',
    leaves: j['leaves'] as int? ?? 0,
    topics: j['topics'] as int? ?? 0,
    sources: [
      for (final s in (j['sources'] as List? ?? const []))
        (s as Map)['id'] as String,
    ],
    supersededBy: j['supersededBy'] as String?,
  );
}

/// Issue totals of one exam × subject (overview row).
@immutable
class AuditIssues {
  const AuditIssues(this.values);
  final Map<String, int> values;
  int get total => values.values.fold(0, (a, b) => a + b);
  int operator [](String k) => values[k] ?? 0;
}

@immutable
class AuditRow {
  const AuditRow({
    required this.categoryId,
    required this.examId,
    required this.examName,
    required this.subjectId,
    required this.subjectEn,
    required this.subjectHi,
    required this.counts,
    required this.status,
    required this.issues,
  });
  final String categoryId;
  final String examId;
  final String examName;
  final String subjectId;
  final String subjectEn;
  final String subjectHi;
  final Map<String, int> counts;
  final Map<String, int> status;
  final AuditIssues issues;

  String subject(String lang) => lang == 'hi' ? subjectHi : subjectEn;

  factory AuditRow.fromJson(Map<String, dynamic> j) {
    final name = (j['subjectName'] as Map?) ?? const {};
    Map<String, int> ints(Object? m) => {
      for (final e in ((m as Map?) ?? const {}).entries)
        '${e.key}': (e.value as num).toInt(),
    };
    return AuditRow(
      categoryId: j['categoryId'] as String,
      examId: j['examId'] as String,
      examName: j['examName'] as String,
      subjectId: j['subjectId'] as String,
      subjectEn: name['en'] as String? ?? j['subjectId'] as String,
      subjectHi: name['hi'] as String? ?? j['subjectId'] as String,
      counts: ints(j['counts']),
      status: ints(j['status']),
      issues: AuditIssues(ints(j['issues'])),
    );
  }
}

/// Full audit of one exam × subject.
@immutable
class AuditDetail {
  const AuditDetail({
    required this.counts,
    required this.status,
    required this.chapters,
    required this.sections,
    required this.sources,
    required this.problems,
  });
  final Map<String, int> counts;
  final Map<String, int> status;
  final List<AuditChapter> chapters;

  /// Issue lists in display order: key → nodes (empty lists are kept).
  final Map<String, List<AuditNode>> sections;
  final List<AuditSource> sources;
  final List<String> problems;

  static const sectionKeys = [
    'missingChapters',
    'chaptersWithoutTopics',
    'topicsWithoutSubtopics',
    'titleProblems',
    'duplicates',
    'repeatsParentTitle',
    'retired',
    'superseded',
  ];

  factory AuditDetail.fromJson(Map<String, dynamic> j) {
    Map<String, int> ints(Object? m) => {
      for (final e in ((m as Map?) ?? const {}).entries)
        '${e.key}': (e.value as num).toInt(),
    };
    List<Map<String, dynamic>> list(String k) => [
      for (final x in (j[k] as List? ?? const []))
        (x as Map).cast<String, dynamic>(),
    ];
    return AuditDetail(
      counts: ints(j['counts']),
      status: ints(j['status']),
      chapters: [for (final c in list('chapters')) AuditChapter.fromJson(c)],
      sections: {
        'missingChapters': [
          for (final n in list('missingChapters')) AuditNode.fromJson(n),
        ],
        'chaptersWithoutTopics': [
          for (final n in list('chaptersWithoutTopics')) AuditNode.fromJson(n),
        ],
        'topicsWithoutSubtopics': [
          for (final n in list('topicsWithoutSubtopics')) AuditNode.fromJson(n),
        ],
        'titleProblems': [
          for (final n in list('titleProblems'))
            AuditNode.fromJson(
              n,
              extra: (n['issues'] as List? ?? const []).join(', '),
            ),
        ],
        'duplicates': [
          for (final d in list('duplicates'))
            AuditNode(
              nodeId: (d['nodeIds'] as List).join('  ·  '),
              titleEn: d['title'] as String? ?? '',
              titleHi: d['title'] as String? ?? '',
            ),
        ],
        'repeatsParentTitle': [
          for (final n in list('repeatsParentTitle')) AuditNode.fromJson(n),
        ],
        'retired': [
          for (final n in list('retired'))
            AuditNode.fromJson(
              n,
              extra: n['replacedBy'] == null ? null : '→ ${n['replacedBy']}',
            ),
        ],
        'superseded': [
          for (final n in list('superseded'))
            AuditNode.fromJson(n, extra: '→ ${n['supersededBy']}'),
        ],
      },
      sources: [for (final s in list('sources')) AuditSource.fromJson(s)],
      problems: [
        for (final p in (j['problems'] as List? ?? const [])) '$p',
        for (final u in (j['unknownSources'] as List? ?? const []))
          'unknown source: $u',
      ],
    );
  }
}

abstract interface class AuditRepository {
  /// Whether the logged-in user may open admin tools (server decides).
  Future<bool> isAdmin();
  Future<List<AuditRow>> overview();
  Future<AuditDetail> detail(String examId, String subjectId);
}
