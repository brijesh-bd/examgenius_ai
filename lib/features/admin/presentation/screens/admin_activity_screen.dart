import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../domain/admin_models.dart';
import '../providers/admin_providers.dart';
import '../widgets/admin_ui.dart';
import 'admin_screens.dart';

// ── Admin activity (Super Admin) ────────────────────────────────────────────

class AdminActivityScreen extends ConsumerStatefulWidget {
  const AdminActivityScreen({super.key});

  @override
  ConsumerState<AdminActivityScreen> createState() =>
      _AdminActivityScreenState();
}

class _AdminActivityScreenState extends ConsumerState<AdminActivityScreen> {
  String _text = '';
  String? _action;

  bool _match(AuditEntry e) {
    final t = _text.trim().toLowerCase();
    return (_action == null || e.action == _action) &&
        (t.isEmpty ||
            e.actorName.toLowerCase().contains(t) ||
            (e.targetName ?? '').toLowerCase().contains(t));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final loc = MaterialLocalizations.of(context);
    return AdminGate(
      title: l10n.adminActivityTitle,
      subtitle: l10n.adminActivitySub,
      superOnly: true,
      builder: (context, _) => ref
          .watch(adminAuditLogProvider)
          .when(
            loading: () => const AdminPage(children: [AdminLoadingState()]),
            error: (e, _) => AdminErrorState(
              message: adminErrorText(l10n, e),
              onRetry: () => ref.invalidate(adminAuditLogProvider),
            ),
            data: (items) {
              final actions = {for (final e in items) e.action}.toList()
                ..sort();
              final shown = items.where(_match).toList();
              // Group by calendar day (the API returns newest first).
              final groups = <DateTime?, List<AuditEntry>>{};
              for (final e in shown) {
                final a = e.at?.toLocal();
                groups
                    .putIfAbsent(
                      a == null ? null : DateTime(a.year, a.month, a.day),
                      () => [],
                    )
                    .add(e);
              }
              return AdminPage(
                onRefresh: () async {
                  ref.invalidate(adminAuditLogProvider);
                  await ref
                      .read(adminAuditLogProvider.future)
                      .catchError((_) => <AuditEntry>[]);
                },
                children: [
                  AdminSearchBar(
                    fieldKey: const Key('activitySearch'),
                    hint: l10n.adminActivitySearchHint,
                    onChanged: (v) => setState(() => _text = v),
                  ),
                  const SizedBox(height: 10),
                  AdminFilterBar([
                    (
                      label: l10n.adminFilterAll,
                      selected: _action == null,
                      onTap: () => setState(() => _action = null),
                      key: const Key('activity_all'),
                    ),
                    for (final a in actions)
                      (
                        label: auditActionLabel(l10n, a),
                        selected: _action == a,
                        onTap: () => setState(() => _action = a),
                        key: Key('activity_$a'),
                      ),
                  ]),
                  const SizedBox(height: 12),
                  if (shown.isEmpty)
                    AdminEmptyState(
                      icon: Icons.history_rounded,
                      title: items.isEmpty
                          ? l10n.adminNoActivity
                          : l10n.adminNoMatches,
                    )
                  else
                    for (final MapEntry(key: day, value: list)
                        in groups.entries) ...[
                      AdminSectionHeader(
                        day == null ? '—' : loc.formatFullDate(day),
                      ),
                      const SizedBox(height: 8),
                      AdminCard(
                        child: Column(
                          children: [
                            for (final (i, e) in list.indexed) ...[
                              if (i > 0) const Divider(height: 8),
                              AuditTile(e),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                  Text(
                    l10n.adminActivityLatest,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              );
            },
          ),
    );
  }
}
