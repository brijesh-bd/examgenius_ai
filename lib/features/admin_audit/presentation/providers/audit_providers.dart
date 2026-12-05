import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_config.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../data/audit_repositories.dart';
import '../../domain/audit_models.dart';

final auditRepositoryProvider = Provider<AuditRepository>((ref) {
  // Mock backend (tests / offline demo): no admin tools.
  if (ref.watch(useMockBackendProvider)) {
    return MockAuditRepository(admin: false);
  }
  return ApiAuditRepository(ref.watch(apiClientProvider));
});

/// Server-side admin check; any error = not an admin (the entry stays hidden).
final isAdminProvider = FutureProvider<bool>((ref) async {
  try {
    // Re-checked on every login / logout (another account may be signed in).
    if (ref.watch(sessionProvider) == null) return false;
    return await ref.watch(auditRepositoryProvider).isAdmin();
  } on Object {
    return false;
  }
});

final auditOverviewProvider = FutureProvider<List<AuditRow>>(
  (ref) => ref.watch(auditRepositoryProvider).overview(),
);

final auditDetailProvider =
    FutureProvider.family<AuditDetail, (String, String)>(
      (ref, key) => ref.watch(auditRepositoryProvider).detail(key.$1, key.$2),
    );
