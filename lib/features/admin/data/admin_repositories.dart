import '../../../core/network/api_client.dart';
import '../domain/admin_models.dart';

class ApiAdminRepository implements AdminRepository {
  ApiAdminRepository(this._api);
  final ApiClient _api;

  Map<String, dynamic> _map(Object? v) => (v as Map).cast<String, dynamic>();

  @override
  Future<AdminAccess> access() async =>
      AdminAccess.fromJson(_map((await _api.get('/auth/me'))['user']));

  @override
  Future<AdminOverview> overview() async =>
      AdminOverview.fromJson(await _api.get('/admin/overview'));

  @override
  Future<AdminUserPage> users(AdminUserQuery query) async =>
      AdminUserPage.fromJson(
        await _api.get('/admin/users?${query.toQueryString()}'),
      );

  @override
  Future<AdminUser> setRole(
    String userId,
    String role, {
    List<String> permissions = const [],
  }) async => AdminUser.fromJson(
    _map(
      (await _api.patch('/admin/users/${Uri.encodeComponent(userId)}/role', {
        'role': role,
        'permissions': permissions,
      }))['user'],
    ),
  );

  @override
  Future<AdminUser> setStatus(String userId, String status) async =>
      AdminUser.fromJson(
        _map(
          (await _api.patch(
            '/admin/users/${Uri.encodeComponent(userId)}/status',
            {'status': status},
          ))['user'],
        ),
      );

  @override
  Future<List<PatternStatusRow>> patterns() async => [
    for (final x in (await _api.get('/admin/patterns'))['items'] as List)
      PatternStatusRow.fromJson(_map(x)),
  ];

  @override
  Future<List<AuditEntry>> auditLog({String? targetId}) async => [
    for (final x
        in (await _api.get(
              targetId == null
                  ? '/admin/audit'
                  : '/admin/audit?targetId=${Uri.encodeQueryComponent(targetId)}',
            ))['items']
            as List)
      AuditEntry.fromJson(_map(x)),
  ];
}

/// Offline demo / tests. Keeps changes in memory.
class MockAdminRepository implements AdminRepository {
  MockAdminRepository({this.role = 'user', this.permissions = const []});

  final String role;
  final List<String> permissions;

  final List<AdminUser> _users = [
    const AdminUser(
      id: 'u1',
      name: 'Asha Verma',
      mobile: '9876543210',
      email: 'asha@example.com',
      role: 'super_admin',
    ),
    const AdminUser(id: 'u2', name: 'Ravi Kumar', mobile: '9123456780'),
    const AdminUser(
      id: 'u3',
      name: 'Neha Singh',
      mobile: '9988776655',
      status: 'suspended',
    ),
  ];
  final List<AuditEntry> _log = [];

  @override
  Future<AdminAccess> access() async =>
      AdminAccess(role: role, permissions: permissions);

  @override
  Future<AdminOverview> overview() async => AdminOverview(
    usersTotal: _users.length,
    usersActive30d: 2,
    admins: _users.where((u) => u.role != 'user').length,
    suspended: _users.where((u) => u.suspended).length,
    exams: 22,
    patternsTotal: 30,
    patternsVerified: 20,
    patternsAvailable: 18,
    bankApproved: 1200,
    bankPending: 40,
    bankRejected: 5,
    mockAttempts: 12,
    mockCompleted: 9,
    aiCalls24h: 3,
  );

  @override
  Future<AdminUserPage> users(AdminUserQuery query) async {
    final t = query.text.trim().toLowerCase();
    final items = _users
        .where(
          (u) =>
              (t.isEmpty ||
                  u.name.toLowerCase().contains(t) ||
                  u.mobile.contains(t)) &&
              (query.role == null || u.role == query.role) &&
              (query.status == null || u.status == query.status),
        )
        .toList();
    return AdminUserPage(
      items: items,
      total: items.length,
      page: 1,
      pageSize: 20,
    );
  }

  AdminUser _replace(String id, AdminUser Function(AdminUser) f) {
    final i = _users.indexWhere((u) => u.id == id);
    final next = f(_users[i]);
    _users[i] = next;
    return next;
  }

  @override
  Future<AdminUser> setRole(
    String userId,
    String role, {
    List<String> permissions = const [],
  }) async {
    final u = _replace(
      userId,
      (u) => AdminUser(
        id: u.id,
        name: u.name,
        mobile: u.mobile,
        email: u.email,
        role: role,
        permissions: role == 'admin' ? permissions : const [],
        status: u.status,
      ),
    );
    _log.insert(
      0,
      AuditEntry(
        id: '${_log.length}',
        action: 'change_role',
        actorName: 'You',
        targetId: u.id,
        targetName: u.name,
        to: role,
        at: DateTime.now(),
      ),
    );
    return u;
  }

  @override
  Future<AdminUser> setStatus(String userId, String status) async {
    final before = _users.firstWhere((u) => u.id == userId).status;
    final u = _replace(
      userId,
      (u) => AdminUser(
        id: u.id,
        name: u.name,
        mobile: u.mobile,
        email: u.email,
        role: u.role,
        permissions: u.permissions,
        status: status,
      ),
    );
    _log.insert(
      0,
      AuditEntry(
        id: '${_log.length}',
        action: 'change_status',
        actorName: 'You',
        targetId: u.id,
        targetName: u.name,
        from: before,
        to: status,
        at: DateTime.now(),
      ),
    );
    return u;
  }

  @override
  Future<List<PatternStatusRow>> patterns() async => const [
    PatternStatusRow(
      examId: 'ssc_cgl',
      examName: 'SSC CGL',
      categoryId: 'ssc',
      stage: 'Tier 1',
      totalQuestions: 100,
      totalMarks: 200,
      durationMinutes: 60,
      version: 1,
      verified: true,
      available: true,
      verifiedOn: '2026-11-20',
      sourceUrls: ['https://ssc.gov.in'],
      sections: [
        PatternSection(
          name: 'General Intelligence and Reasoning',
          questions: 25,
          marksPerQuestion: 2,
          negativePerQuestion: 0.5,
        ),
        PatternSection(
          name: 'General Awareness',
          questions: 25,
          marksPerQuestion: 2,
          negativePerQuestion: 0.5,
        ),
        PatternSection(
          name: 'Quantitative Aptitude',
          questions: 25,
          marksPerQuestion: 2,
          negativePerQuestion: 0.5,
        ),
        PatternSection(
          name: 'English Comprehension',
          questions: 25,
          marksPerQuestion: 2,
          negativePerQuestion: 0.5,
        ),
      ],
    ),
    PatternStatusRow(
      examId: 'ibps_po',
      examName: 'IBPS PO',
      categoryId: 'banking',
      stage: 'Prelims',
      verified: true,
      unavailableReason: 'MARKING_NOT_VERIFIED',
    ),
  ];

  @override
  Future<List<AuditEntry>> auditLog({String? targetId}) async => [
    for (final e in _log)
      if (targetId == null || e.targetId == targetId) e,
  ];
}
