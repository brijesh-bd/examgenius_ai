import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_config.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../data/admin_repositories.dart';
import '../../data/paper_repositories.dart';
import '../../domain/admin_models.dart';
import '../../domain/paper_models.dart';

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

/// Role / status history of one user (newest first).
final adminUserAuditProvider = FutureProvider.autoDispose
    .family<List<AuditEntry>, String>(
      (ref, userId) =>
          ref.watch(adminRepositoryProvider).auditLog(targetId: userId),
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
      ..invalidate(adminAuditLogProvider)
      ..invalidate(adminUserAuditProvider);
  }
}

final adminUserActionsProvider = Provider<AdminUserActions>(
  AdminUserActions.new,
);

// ── Mock Paper Bank ──────────────────────────────────────────────────────────

final paperAdminRepositoryProvider = Provider<PaperAdminRepository>((ref) {
  if (ref.watch(useMockBackendProvider)) return MockPaperAdminRepository();
  return ApiPaperAdminRepository(ref.watch(apiClientProvider));
});

/// Bumped after any paper / job / setting change so every paper view reloads.
class PaperRevision extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final paperRevisionProvider = NotifierProvider<PaperRevision, int>(
  PaperRevision.new,
);

final adminPapersProvider = FutureProvider.autoDispose
    .family<PaperPage, PaperStatus?>((ref, status) {
      ref.watch(paperRevisionProvider);
      return ref.watch(paperAdminRepositoryProvider).papers(status: status);
    });

final adminPaperProvider = FutureProvider.autoDispose
    .family<PaperDetail, String>((ref, id) {
      ref.watch(paperRevisionProvider);
      return ref.watch(paperAdminRepositoryProvider).paper(id);
    });

final adminPaperStatsProvider = FutureProvider.autoDispose<PaperStats>((ref) {
  ref.watch(paperRevisionProvider);
  return ref.watch(paperAdminRepositoryProvider).stats();
});

final adminPaperJobsProvider = FutureProvider.autoDispose
    .family<List<PaperJob>, String?>((ref, status) {
      ref.watch(paperRevisionProvider);
      return ref.watch(paperAdminRepositoryProvider).jobs(status: status);
    });

final adminPaperConfigProvider =
    FutureProvider.autoDispose<PaperConfigOverview>((ref) {
      ref.watch(paperRevisionProvider);
      return ref.watch(paperAdminRepositoryProvider).config();
    });

/// Runs a paper action and refreshes every paper view (and the overview).
class PaperActions {
  PaperActions(this._ref);
  final Ref _ref;

  PaperAdminRepository get repo => _ref.read(paperAdminRepositoryProvider);

  Future<T> run<T>(Future<T> Function(PaperAdminRepository r) f) async {
    final out = await f(repo);
    _ref.read(paperRevisionProvider.notifier).bump();
    _ref.invalidate(adminOverviewProvider);
    return out;
  }
}

final paperActionsProvider = Provider<PaperActions>(PaperActions.new);
