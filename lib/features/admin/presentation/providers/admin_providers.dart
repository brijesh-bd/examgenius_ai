import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_config.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../data/admin_repositories.dart';
import '../../domain/admin_models.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  // Mock backend (tests / offline demo): a plain student, no admin tools.
  if (ref.watch(useMockBackendProvider)) return MockAdminRepository();
  return ApiAdminRepository(ref.watch(apiClientProvider));
});

/// Server-verified role of the signed-in account. Re-read from /auth/me
/// whenever the session changes, so a promotion / revocation shows up on the
/// next login without trusting the cached profile. Any error = no access.
final adminAccessProvider = FutureProvider<AdminAccess>((ref) async {
  try {
    if (ref.watch(sessionProvider) == null) return AdminAccess.none;
    return await ref.watch(adminRepositoryProvider).access();
  } on Object {
    return AdminAccess.none;
  }
});

final adminOverviewProvider = FutureProvider.autoDispose<AdminOverview>(
  (ref) => ref.watch(adminRepositoryProvider).overview(),
);

final adminUsersProvider = FutureProvider.autoDispose
    .family<AdminUserPage, AdminUserQuery>(
      (ref, q) => ref.watch(adminRepositoryProvider).users(q),
    );

final adminPatternsProvider =
    FutureProvider.autoDispose<List<PatternStatusRow>>(
      (ref) => ref.watch(adminRepositoryProvider).patterns(),
    );

final adminAuditLogProvider = FutureProvider.autoDispose<List<AuditEntry>>(
  (ref) => ref.watch(adminRepositoryProvider).auditLog(),
);

/// Role / status changes. The server enforces every rule (Super Admin only,
/// not yourself, never the last Super Admin); errors are surfaced as-is.
class AdminUserActions {
  AdminUserActions(this._ref);
  final Ref _ref;

  Future<AdminUser> setRole(
    String id,
    String role, [
    List<String> permissions = const [],
  ]) async {
    final u = await _ref
        .read(adminRepositoryProvider)
        .setRole(id, role, permissions: permissions);
    _invalidate();
    return u;
  }

  Future<AdminUser> setStatus(String id, String status) async {
    final u = await _ref.read(adminRepositoryProvider).setStatus(id, status);
    _invalidate();
    return u;
  }

  void _invalidate() {
    _ref
      ..invalidate(adminUsersProvider)
      ..invalidate(adminOverviewProvider)
      ..invalidate(adminAuditLogProvider);
  }
}

final adminUserActionsProvider = Provider<AdminUserActions>(
  AdminUserActions.new,
);
