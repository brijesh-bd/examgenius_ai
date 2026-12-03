import '../../../core/network/api_client.dart';
import '../domain/audit_models.dart';

class ApiAuditRepository implements AuditRepository {
  ApiAuditRepository(this._api);
  final ApiClient _api;

  @override
  Future<bool> isAdmin() async {
    final r = await _api.get('/auth/me');
    return ((r['user'] as Map?)?['isAdmin'] as bool?) ?? false;
  }

  @override
  Future<List<AuditRow>> overview() async {
    final r = await _api.get('/admin/syllabus/audit');
    return [
      for (final x in r['rows'] as List)
        AuditRow.fromJson((x as Map).cast<String, dynamic>()),
    ];
  }

  @override
  Future<AuditDetail> detail(
    String examId,
    String subjectId,
  ) async => AuditDetail.fromJson(
    await _api.get(
      '/admin/syllabus/audit/${Uri.encodeComponent(examId)}/${Uri.encodeComponent(subjectId)}',
    ),
  );
}

/// Offline / tests: an admin with one small, deliberately imperfect audit.
class MockAuditRepository implements AuditRepository {
  MockAuditRepository({this.admin = true});
  final bool admin;

  @override
  Future<bool> isAdmin() async => admin;

  @override
  Future<List<AuditRow>> overview() async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    return [
      AuditRow.fromJson(const {
        'categoryId': 'ssc',
        'examId': 'ssc_cgl',
        'examName': 'SSC CGL',
        'subjectId': 'general_awareness',
        'subjectName': {'en': 'General Awareness', 'hi': 'सामान्य जागरूकता'},
        'counts': {
          'chapters': 9,
          'topics': 47,
          'subtopics': 173,
          'concepts': 502,
          'leaves': 502,
        },
        'status': {
          'official': 8,
          'supplementary': 723,
          'unverified': 0,
          'draft': 0,
        },
        'issues': {
          'missingChapters': 0,
          'chaptersWithoutTopics': 0,
          'titleProblems': 1,
          'duplicates': 0,
        },
      }),
      AuditRow.fromJson(const {
        'categoryId': 'banking',
        'examId': 'ibps_po',
        'examName': 'IBPS PO',
        'subjectId': 'general_awareness',
        'subjectName': {'en': 'General Awareness', 'hi': 'सामान्य जागरूकता'},
        'counts': {
          'chapters': 6,
          'topics': 33,
          'subtopics': 124,
          'concepts': 324,
          'leaves': 324,
        },
        'status': {
          'official': 0,
          'supplementary': 487,
          'unverified': 0,
          'draft': 0,
        },
        'issues': {'missingChapters': 3},
      }),
    ];
  }

  @override
  Future<AuditDetail> detail(String examId, String subjectId) async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    return AuditDetail.fromJson(const {
      'counts': {
        'chapters': 1,
        'topics': 2,
        'subtopics': 0,
        'concepts': 3,
        'leaves': 3,
      },
      'status': {
        'official': 1,
        'supplementary': 4,
        'unverified': 0,
        'draft': 0,
      },
      'chapters': [
        {
          'nodeId': 'ga.history',
          'titleEn': 'History',
          'titleHi': 'इतिहास',
          'status': 'official',
          'leaves': 3,
          'topics': 2,
          'sources': [
            {'id': 'ssc_cgl_2026'},
          ],
        },
      ],
      'missingChapters': [
        {
          'nodeId': 'ga.art_culture',
          'titleEn': 'Art and Culture',
          'titleHi': 'कला और संस्कृति',
        },
      ],
      'titleProblems': [
        {
          'nodeId': 'ga.x',
          'titleEn': 'Tenses',
          'titleHi': 'Tenses',
          'issues': ['hi_not_devanagari'],
        },
      ],
      'sources': [
        {
          'id': 'ssc_cgl_2026',
          'known': true,
          'official': true,
          'name': 'SSC',
          'title': 'SSC CGL 2026 notice',
        },
      ],
      'problems': [],
    });
  }
}
