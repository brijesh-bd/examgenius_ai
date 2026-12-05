/// Admin console models. JSON keys = backend `src/services/adminAccess.js`.
library;

int _i(Object? v) => (v as num?)?.toInt() ?? 0;
DateTime? _d(Object? v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;
Map<String, dynamic> _m(Object? v) =>
    (v as Map?)?.cast<String, dynamic>() ?? const {};

/// Server-verified access of the signed-in account (from GET /auth/me).
class AdminAccess {
  const AdminAccess({this.role = 'user', this.permissions = const []});

  final String role;
  final List<String> permissions;

  bool get isAdmin => role == 'admin' || role == 'super_admin';
  bool get isSuperAdmin => role == 'super_admin';
  bool can(String permission) =>
      isSuperAdmin || permissions.contains(permission);

  static const none = AdminAccess();

  factory AdminAccess.fromJson(Map<String, dynamic> u) => AdminAccess(
    role:
        u['role'] as String? ??
        ((u['isAdmin'] as bool? ?? false) ? 'admin' : 'user'),
    permissions: [for (final p in (u['permissions'] as List?) ?? []) '$p'],
  );
}

/// Permissions a Super Admin can assign to an Admin.
const kAdminPermissions = [
  'questions',
  'papers',
  'patterns',
  'content',
  'analytics',
  'users',
];

class AdminOverview {
  const AdminOverview({
    required this.usersTotal,
    required this.usersActive30d,
    required this.admins,
    required this.suspended,
    required this.exams,
    required this.patternsTotal,
    required this.patternsVerified,
    required this.patternsAvailable,
    required this.bankApproved,
    required this.bankPending,
    required this.bankRejected,
    required this.mockAttempts,
    required this.mockCompleted,
    required this.aiCalls24h,
    this.papersPublished = 0,
    this.papersPending = 0,
    this.paperJobsFailed = 0,
    this.generatedAt,
  });

  final int usersTotal;
  final int usersActive30d;
  final int admins;
  final int suspended;
  final int exams;
  final int patternsTotal;
  final int patternsVerified;
  final int patternsAvailable;
  final int bankApproved;
  final int bankPending;
  final int bankRejected;
  final int mockAttempts;
  final int mockCompleted;
  final int aiCalls24h;
  final int papersPublished;
  final int papersPending;
  final int paperJobsFailed;
  final DateTime? generatedAt;

  factory AdminOverview.fromJson(Map<String, dynamic> j) {
    final u = _m(j['users']);
    final p = _m(j['patterns']);
    final b = _m(j['questionBank']);
    final m = _m(j['mocks']);
    return AdminOverview(
      usersTotal: _i(u['total']),
      usersActive30d: _i(u['activeLast30Days']),
      admins: _i(u['admins']),
      suspended: _i(u['suspended']),
      exams: _i(_m(j['exams'])['total']),
      patternsTotal: _i(p['total']),
      patternsVerified: _i(p['verified']),
      patternsAvailable: _i(p['available']),
      bankApproved: _i(b['approved']),
      bankPending: _i(b['pending']),
      bankRejected: _i(b['rejected']),
      mockAttempts: _i(m['fullLengthAttempts']),
      mockCompleted: _i(m['fullLengthCompleted']),
      aiCalls24h: _i(_m(j['ai'])['callsLast24h']),
      papersPublished: _i(_m(j['papers'])['published']),
      papersPending: _i(_m(j['papers'])['pendingReview']),
      paperJobsFailed: _i(_m(j['papers'])['failedJobs']),
      generatedAt: _d(j['generatedAt']),
    );
  }
}

class AdminUser {
  const AdminUser({
    required this.id,
    required this.name,
    required this.mobile,
    this.email,
    this.role = 'user',
    this.permissions = const [],
    this.status = 'active',
    this.targetExamId,
    this.createdAt,
    this.lastLoginAt,
  });

  final String id;
  final String name;
  final String mobile;
  final String? email;
  final String role;
  final List<String> permissions;
  final String status;
  final String? targetExamId;
  final DateTime? createdAt;
  final DateTime? lastLoginAt;

  bool get suspended => status == 'suspended';

  factory AdminUser.fromJson(Map<String, dynamic> j) => AdminUser(
    id: j['id'] as String,
    name: j['name'] as String? ?? '',
    mobile: j['mobile'] as String? ?? '',
    email: j['email'] as String?,
    role: j['role'] as String? ?? 'user',
    permissions: [for (final p in (j['permissions'] as List?) ?? []) '$p'],
    status: j['status'] as String? ?? 'active',
    targetExamId: j['targetExamId'] as String?,
    createdAt: _d(j['createdAt']),
    lastLoginAt: _d(j['lastLoginAt']),
  );
}

class AdminUserPage {
  const AdminUserPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });
  final List<AdminUser> items;
  final int total;
  final int page;
  final int pageSize;

  bool get hasMore => page * pageSize < total;

  factory AdminUserPage.fromJson(Map<String, dynamic> j) => AdminUserPage(
    items: [
      for (final x in (j['items'] as List?) ?? []) AdminUser.fromJson(_m(x)),
    ],
    total: _i(j['total']),
    page: _i(j['page']),
    pageSize: _i(j['pageSize']),
  );
}

class AdminUserQuery {
  const AdminUserQuery({this.text = '', this.role, this.status, this.page = 1});
  final String text;
  final String? role;
  final String? status;
  final int page;

  String toQueryString() => Uri(
    queryParameters: {
      if (text.trim().isNotEmpty) 'q': text.trim(),
      'role': ?role,
      'status': ?status,
      'page': '$page',
    },
  ).query;

  @override
  bool operator ==(Object other) =>
      other is AdminUserQuery &&
      other.text == text &&
      other.role == role &&
      other.status == status &&
      other.page == page;

  @override
  int get hashCode => Object.hash(text, role, status, page);
}

class PatternStatusRow {
  const PatternStatusRow({
    required this.examId,
    required this.examName,
    required this.categoryId,
    this.stage,
    this.totalQuestions,
    this.totalMarks,
    this.durationMinutes,
    this.version,
    this.verified = false,
    this.available = false,
    this.unavailableReason,
    this.verifiedOn,
    this.sourceUrls = const [],
    this.sections = const [],
  });

  final String examId;
  final String examName;
  final String categoryId;
  final String? stage;
  final int? totalQuestions;
  final num? totalMarks;
  final int? durationMinutes;
  final int? version;
  final bool verified;
  final bool available;
  final String? unavailableReason;
  final String? verifiedOn;
  final List<String> sourceUrls;

  /// Section structure (name, questions, marks, negative marking, minutes).
  final List<PatternSection> sections;

  factory PatternStatusRow.fromJson(Map<String, dynamic> j) => PatternStatusRow(
    examId: j['examId'] as String,
    examName: j['examName'] as String? ?? j['examId'] as String,
    categoryId: j['categoryId'] as String? ?? '',
    stage: j['stage'] as String?,
    totalQuestions: (j['totalQuestions'] as num?)?.toInt(),
    totalMarks: j['totalMarks'] as num?,
    durationMinutes: (j['durationMinutes'] as num?)?.toInt(),
    version: (j['version'] as num?)?.toInt(),
    verified: j['verified'] as bool? ?? false,
    available: j['available'] as bool? ?? false,
    unavailableReason: j['unavailableReason'] as String?,
    verifiedOn: j['verifiedOn'] as String?,
    sourceUrls: [for (final u in (j['sourceUrls'] as List?) ?? []) '$u'],
    sections: [
      for (final s in (j['sectionDetails'] as List?) ?? [])
        PatternSection.fromJson(_m(s)),
    ],
  );
}

/// One section of an exam pattern (read-only).
class PatternSection {
  const PatternSection({
    required this.name,
    this.subjectName,
    this.questions,
    this.marksPerQuestion,
    this.negativePerQuestion,
    this.minutes,
  });
  final String name;
  final String? subjectName;
  final int? questions;
  final num? marksPerQuestion;
  final num? negativePerQuestion;
  final int? minutes;

  factory PatternSection.fromJson(Map<String, dynamic> j) => PatternSection(
    name: '${j['name'] ?? ''}',
    subjectName: j['subjectName'] as String?,
    questions: (j['questions'] as num?)?.toInt(),
    marksPerQuestion: j['marksPerQuestion'] as num?,
    negativePerQuestion: j['negativePerQuestion'] as num?,
    minutes: (j['minutes'] as num?)?.toInt(),
  );
}

class AuditEntry {
  const AuditEntry({
    required this.id,
    required this.action,
    required this.actorName,
    this.targetId,
    this.reason,
    this.targetName,
    this.from,
    this.to,
    this.at,
  });
  final String id;
  final String action;
  final String actorName;
  final String? targetId;
  final String? reason;
  final String? targetName;
  final String? from;
  final String? to;
  final DateTime? at;

  factory AuditEntry.fromJson(Map<String, dynamic> j) => AuditEntry(
    id: j['id'] as String,
    action: j['action'] as String? ?? '',
    actorName: '${j['actorName'] ?? j['actorId'] ?? ''}',
    targetId: j['targetId'] == null ? null : '${j['targetId']}',
    reason: j['reason'] as String?,
    targetName: j['targetName'] as String?,
    from: j['from'] as String?,
    to: j['to'] as String?,
    at: _d(j['at']),
  );
}

abstract interface class AdminRepository {
  Future<AdminAccess> access();
  Future<AdminOverview> overview();
  Future<AdminUserPage> users(AdminUserQuery query);
  Future<AdminUser> setRole(
    String userId,
    String role, {
    List<String> permissions,
  });
  Future<AdminUser> setStatus(String userId, String status);
  Future<List<PatternStatusRow>> patterns();

  /// Newest first; [targetId] = only changes made to that user.
  Future<List<AuditEntry>> auditLog({String? targetId});
}
