import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/admin_models.dart';
import '../providers/admin_providers.dart';
import '../widgets/admin_ui.dart';
import 'admin_screens.dart';

// ── Users & roles ───────────────────────────────────────────────────────────

String permLabel(AppLocalizations l10n, String p) => switch (p) {
  'questions' => l10n.adminPermQuestions,
  'papers' => l10n.adminPermPapers,
  'patterns' => l10n.adminPermPatterns,
  'content' => l10n.adminPermContent,
  'analytics' => l10n.adminPermAnalytics,
  'users' => l10n.adminPermUsers,
  _ => p,
};

AdminTone roleTone(String role) => switch (role) {
  'super_admin' => AdminTone.ai,
  'admin' => AdminTone.info,
  _ => AdminTone.neutral,
};

/// "98•••••210": enough to recognise an account without exposing the number
/// in a list (the full number is on the detail page).
String maskMobile(String m) => m.length < 6
    ? m
    : '${m.substring(0, 2)}${'•' * (m.length - 5)}${m.substring(m.length - 3)}';

String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  if (parts.isEmpty) return '?';
  return parts.take(2).map((p) => p.characters.first.toUpperCase()).join();
}

String adminDateTime(BuildContext context, DateTime? d) {
  if (d == null) return '—';
  final loc = MaterialLocalizations.of(context);
  final t = d.toLocal();
  return '${loc.formatMediumDate(t)}, ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(t))}';
}

class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  final _search = TextEditingController();
  AdminUserQuery _query = const AdminUserQuery();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _set({
    String? text,
    Object? role = _keep,
    Object? status = _keep,
    int page = 1,
  }) => setState(
    () => _query = AdminUserQuery(
      text: text ?? _query.text,
      role: identical(role, _keep) ? _query.role : role as String?,
      status: identical(status, _keep) ? _query.status : status as String?,
      page: page,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AdminGate(
      title: l10n.adminUsersTitle,
      subtitle: l10n.adminUsersSub,
      permission: 'users',
      builder: (context, access) {
        final page = ref.watch(adminUsersProvider(_query));
        final overview = ref.watch(adminOverviewProvider).value;
        return AdminPage(
          onRefresh: () async {
            ref
              ..invalidate(adminUsersProvider(_query))
              ..invalidate(adminOverviewProvider);
            await ref
                .read(adminUsersProvider(_query).future)
                .catchError(
                  (_) => const AdminUserPage(
                    items: [],
                    total: 0,
                    page: 1,
                    pageSize: 1,
                  ),
                );
          },
          children: [
            if (overview != null) ...[
              AdminStatGrid([
                (
                  icon: Icons.groups_rounded,
                  tone: AdminTone.info,
                  value: '${overview.usersTotal}',
                  label: l10n.adminStatUsers,
                ),
                (
                  icon: Icons.bolt_rounded,
                  tone: AdminTone.success,
                  value: '${overview.usersActive30d}',
                  label: l10n.adminStatActive,
                ),
                (
                  icon: Icons.admin_panel_settings_rounded,
                  tone: AdminTone.ai,
                  value: '${overview.admins}',
                  label: l10n.adminStatAdmins,
                ),
                (
                  icon: Icons.block_rounded,
                  tone: AdminTone.danger,
                  value: '${overview.suspended}',
                  label: l10n.adminStatSuspended,
                ),
              ]),
              const SizedBox(height: 16),
            ],
            AdminSearchBar(
              fieldKey: const Key('adminUserSearch'),
              controller: _search,
              hint: l10n.adminUserSearchHint,
              onChanged: (_) {},
              onSubmitted: (v) => _set(text: v),
            ),
            const SizedBox(height: 10),
            AdminFilterBar([
              for (final (label, role) in [
                (l10n.adminFilterAllRoles, null),
                (l10n.adminRoleUser, 'user'),
                (l10n.adminRoleAdmin, 'admin'),
                (l10n.adminRoleSuper, 'super_admin'),
              ])
                (
                  label: label,
                  selected: _query.role == role,
                  onTap: () => _set(role: role),
                  key: Key('userRole_${role ?? 'all'}'),
                ),
            ]),
            const SizedBox(height: 6),
            AdminFilterBar([
              for (final (label, status) in [
                (l10n.adminFilterAllStatus, null),
                (l10n.adminStatusActive, 'active'),
                (l10n.adminStatusSuspended, 'suspended'),
              ])
                (
                  label: label,
                  selected: _query.status == status,
                  onTap: () => _set(status: status),
                  key: Key('userStatus_${status ?? 'all'}'),
                ),
            ]),
            const SizedBox(height: 12),
            ...page.when(
              loading: () => [const AdminLoadingState()],
              error: (e, _) => [
                AdminErrorState(
                  message: adminErrorText(l10n, e),
                  onRetry: () => ref.invalidate(adminUsersProvider(_query)),
                ),
              ],
              data: (p) => p.items.isEmpty
                  ? [
                      AdminEmptyState(
                        icon: Icons.person_search_outlined,
                        title: l10n.adminNoUsers,
                      ),
                    ]
                  : [
                      AdminSectionHeader(l10n.adminUsersCount(p.total)),
                      const SizedBox(height: 8),
                      for (final u in p.items)
                        _UserCard(user: u, canManage: access.isSuperAdmin),
                      if (p.hasMore || p.page > 1)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton(
                              onPressed: p.page > 1
                                  ? () => _set(page: p.page - 1)
                                  : null,
                              child: Text(l10n.previous),
                            ),
                            Text('${p.page}'),
                            TextButton(
                              onPressed: p.hasMore
                                  ? () => _set(page: p.page + 1)
                                  : null,
                              child: Text(l10n.next),
                            ),
                          ],
                        ),
                    ],
            ),
          ],
        );
      },
    );
  }
}

const _keep = Object();

class _Avatar extends StatelessWidget {
  const _Avatar(this.user, {this.size = 44});
  final AdminUser user;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = user.suspended
        ? AppColors.error
        : roleTone(user.role).color(context);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c.withValues(alpha: 0.14),
        border: Border.all(color: c.withValues(alpha: 0.4)),
      ),
      child: Text(
        initialsOf(user.name),
        style: AppTextStyles.labelBold.copyWith(
          color: c,
          fontSize: size * 0.36,
        ),
      ),
    );
  }
}

List<Widget> _userBadges(AppLocalizations l10n, AdminUser u) => [
  AdminStatusBadge(
    roleLabel(l10n, u.role),
    roleTone(u.role),
    icon: u.role == 'user'
        ? Icons.person_outline_rounded
        : Icons.shield_outlined,
  ),
  AdminStatusBadge(
    u.suspended ? l10n.adminStatusSuspended : l10n.adminStatusActive,
    u.suspended ? AdminTone.danger : AdminTone.success,
  ),
];

class _UserCard extends ConsumerWidget {
  const _UserCard({required this.user, required this.canManage});
  final AdminUser user;
  final bool canManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      key: Key('adminUser_${user.id}'),
      padding: const EdgeInsets.only(bottom: 10),
      child: AdminCard(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => AdminUserDetailScreen(user: user),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Avatar(user),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelBold.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (user.email != null) user.email!,
                      '+91 ${maskMobile(user.mobile)}',
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _userBadges(l10n, user),
                  ),
                ],
              ),
            ),
            if (canManage)
              IconButton(
                tooltip: l10n.adminManageUser,
                icon: const Icon(Icons.more_vert_rounded),
                onPressed: () => _sheet(context, ref),
              )
            else
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _sheet(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: _Avatar(user, size: 40),
                title: Text(user.name),
                subtitle: Text(roleLabel(l10n, user.role)),
              ),
              const Divider(height: 1),
              for (final a in _userActions(l10n, user))
                ListTile(
                  key: a.key,
                  leading: Icon(
                    a.icon,
                    color: a.danger ? AppColors.error : null,
                  ),
                  title: Text(
                    a.label,
                    style: a.danger
                        ? const TextStyle(color: AppColors.error)
                        : null,
                  ),
                  onTap: () => Navigator.pop(c, a.choice),
                ),
            ],
          ),
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
    await runUserAction(context, ref, user, choice);
  }
}

typedef _UserAction = ({
  String choice,
  String label,
  IconData icon,
  bool danger,
  Key? key,
});

/// The role / status changes a Super Admin can make to [u] (the server
/// still enforces: not yourself, never the last Super Admin).
List<_UserAction> _userActions(AppLocalizations l10n, AdminUser u) => [
  if (u.role != 'admin')
    (
      choice: 'admin',
      label: l10n.adminMakeAdmin,
      icon: Icons.admin_panel_settings_outlined,
      danger: false,
      key: const Key('adminMakeAdmin'),
    ),
  if (u.role == 'admin')
    (
      choice: 'admin',
      label: l10n.adminEditPermissions,
      icon: Icons.tune_rounded,
      danger: false,
      key: const Key('adminEditPerms'),
    ),
  if (u.role != 'super_admin')
    (
      choice: 'super_admin',
      label: l10n.adminMakeSuper,
      icon: Icons.workspace_premium_outlined,
      danger: false,
      key: const Key('adminMakeSuper'),
    ),
  if (u.role != 'user')
    (
      choice: 'user',
      label: l10n.adminRevoke,
      icon: Icons.remove_moderator_outlined,
      danger: true,
      key: const Key('adminRevoke'),
    ),
  (
    choice: 'status',
    label: u.suspended ? l10n.adminReactivate : l10n.adminSuspend,
    icon: u.suspended ? Icons.lock_open_rounded : Icons.block_outlined,
    danger: !u.suspended,
    key: const Key('adminStatusAction'),
  ),
];

/// Runs one role / status change with confirmation and a result message.
/// Returns the updated user, or null when cancelled or refused.
Future<AdminUser?> runUserAction(
  BuildContext context,
  WidgetRef ref,
  AdminUser user,
  String choice, {
  VoidCallback? onConfirmed,
}) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final actions = ref.read(adminUserActionsProvider);
  Future<AdminUser?> run(Future<AdminUser> Function() f) async {
    onConfirmed?.call();
    try {
      final u = await f();
      messenger.showSnackBar(SnackBar(content: Text(l10n.adminSaved)));
      return u;
    } on Object catch (e) {
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text(adminErrorText(l10n, e)),
        ),
      );
      return null;
    }
  }

  if (choice == 'status') {
    final ok = await showAdminConfirmation(
      context,
      title: user.suspended ? l10n.adminReactivate : l10n.adminSuspend,
      message: user.suspended
          ? l10n.adminReactivateConfirm(user.name)
          : l10n.adminSuspendConfirm(user.name),
      confirmLabel: l10n.adminConfirm,
      danger: !user.suspended,
    );
    if (!ok) return null;
    return run(
      () => actions.setStatus(user.id, user.suspended ? 'active' : 'suspended'),
    );
  }
  if (choice == 'admin') {
    final perms = await _pickPermissions(context, user.permissions);
    if (perms == null) return null;
    return run(() => actions.setRole(user.id, 'admin', perms));
  }
  if (!context.mounted) return null;
  final ok = await showAdminConfirmation(
    context,
    title: choice == 'user' ? l10n.adminRevoke : roleLabel(l10n, choice),
    message: l10n.adminRoleConfirm(user.name, roleLabel(l10n, choice)),
    confirmLabel: l10n.adminConfirm,
    danger: choice == 'user',
  );
  if (!ok) return null;
  return run(() => actions.setRole(user.id, choice));
}

Future<List<String>?> _pickPermissions(
  BuildContext context,
  List<String> current,
) {
  final selected = {...current};
  return showDialog<List<String>>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setState) => AlertDialog(
        title: Text(c.l10n.adminPermissionsTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final p in kAdminPermissions)
                CheckboxListTile(
                  key: Key('perm_$p'),
                  value: selected.contains(p),
                  title: Text(permLabel(c.l10n, p)),
                  onChanged: (v) =>
                      setState(() => v! ? selected.add(p) : selected.remove(p)),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(c.l10n.cancel),
          ),
          TextButton(
            key: const Key('adminSavePerms'),
            onPressed: () => Navigator.pop(c, selected.toList()),
            child: Text(c.l10n.adminConfirm),
          ),
        ],
      ),
    ),
  );
}

// ── User detail ─────────────────────────────────────────────────────────────

class AdminUserDetailScreen extends ConsumerStatefulWidget {
  const AdminUserDetailScreen({super.key, required this.user});
  final AdminUser user;

  @override
  ConsumerState<AdminUserDetailScreen> createState() =>
      _AdminUserDetailScreenState();
}

class _AdminUserDetailScreenState extends ConsumerState<AdminUserDetailScreen> {
  late AdminUser _user = widget.user;
  String? _busy;

  Future<void> _act(String choice) async {
    // Busy only once confirmed (no spinner behind the dialog).
    final u = await runUserAction(
      context,
      ref,
      _user,
      choice,
      onConfirmed: () => setState(() => _busy = choice),
    );
    if (!mounted) return;
    setState(() {
      _busy = null;
      if (u != null) _user = u;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final u = _user;
    final scheme = Theme.of(context).colorScheme;
    return AdminGate(
      title: l10n.adminUserDetail,
      permission: 'users',
      builder: (context, access) {
        final history = access.isSuperAdmin
            ? ref.watch(adminUserAuditProvider(u.id))
            : null;
        return AdminPage(
          onRefresh: access.isSuperAdmin
              ? () async {
                  ref.invalidate(adminUserAuditProvider(u.id));
                  await ref
                      .read(adminUserAuditProvider(u.id).future)
                      .catchError((_) => <AuditEntry>[]);
                }
              : null,
          children: [
            AdminCard(
              child: Column(
                children: [
                  _Avatar(u, size: 64),
                  const SizedBox(height: 10),
                  Text(
                    u.name,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.h3.copyWith(color: scheme.onSurface),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 6,
                    runSpacing: 6,
                    children: _userBadges(l10n, u),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AdminDetailSection(
              title: l10n.adminUserAccount,
              icon: Icons.badge_outlined,
              children: [
                AdminInfoRow(l10n.adminMobileLabel, '+91 ${u.mobile}'),
                AdminInfoRow(l10n.adminEmailLabel, u.email ?? '—'),
                if (u.targetExamId != null)
                  AdminInfoRow(l10n.adminTargetExam, u.targetExamId!),
                AdminInfoRow(
                  l10n.adminJoined,
                  adminDateTime(context, u.createdAt),
                ),
                AdminInfoRow(
                  l10n.adminLastLogin,
                  adminDateTime(context, u.lastLoginAt),
                ),
              ],
            ),
            if (u.role != 'user')
              AdminDetailSection(
                title: l10n.adminPermissionsTitle,
                icon: Icons.key_rounded,
                tone: AdminTone.ai,
                children: [
                  if (u.role == 'super_admin')
                    Text(
                      l10n.adminFullAccessControl,
                      style: AppTextStyles.bodySmall,
                    )
                  else if (u.permissions.isEmpty)
                    Text(
                      l10n.adminNoPermissions,
                      style: AppTextStyles.bodySmall,
                    )
                  else
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final p in u.permissions)
                          AdminStatusBadge(permLabel(l10n, p), AdminTone.info),
                      ],
                    ),
                ],
              ),
            AdminDetailSection(
              title: l10n.adminActionsTitle,
              icon: Icons.manage_accounts_outlined,
              children: access.isSuperAdmin
                  ? [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final a in _userActions(l10n, u))
                            AdminActionButton(
                              key: Key('detail_${a.choice}'),
                              label: a.label,
                              icon: a.icon,
                              danger: a.danger,
                              loading: _busy == a.choice,
                              onPressed: _busy == null
                                  ? () => _act(a.choice)
                                  : null,
                            ),
                        ],
                      ),
                    ]
                  : [
                      Text(
                        l10n.adminReadOnlyUsers,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
            ),
            if (history != null)
              AdminDetailSection(
                title: l10n.adminHistoryTitle,
                icon: Icons.history_rounded,
                tone: AdminTone.neutral,
                children: history.when(
                  loading: () => [const LinearProgressIndicator()],
                  error: (e, _) => [
                    AdminErrorState(
                      message: adminErrorText(l10n, e),
                      onRetry: () =>
                          ref.invalidate(adminUserAuditProvider(u.id)),
                    ),
                  ],
                  data: (items) => items.isEmpty
                      ? [
                          Text(
                            l10n.adminNoHistory,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ]
                      : [
                          for (final e in items)
                            AuditTile(e, showTarget: false),
                        ],
                ),
              ),
          ],
        );
      },
    );
  }
}

// ── Shared activity entry ───────────────────────────────────────────────────

String auditActionLabel(AppLocalizations l10n, String action) =>
    switch (action) {
      'change_role' => l10n.adminActionRole,
      'change_status' => l10n.adminActionStatus,
      'provision_super_admin' => l10n.adminActionProvision,
      _ => action,
    };

AdminTone _valueTone(String? v) => switch (v) {
  'suspended' => AdminTone.danger,
  'active' => AdminTone.success,
  'super_admin' => AdminTone.ai,
  'admin' => AdminTone.info,
  _ => AdminTone.neutral,
};

/// One audit entry: action, target, from → to, who and when.
class AuditTile extends StatelessWidget {
  const AuditTile(this.e, {super.key, this.showTarget = true});
  final AuditEntry e;
  final bool showTarget;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final status = e.action == 'change_status';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminIconTile(
            status ? Icons.toggle_on_outlined : Icons.shield_outlined,
            status ? AppColors.warning : AppColors.primary,
            size: 34,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  showTarget && e.targetName != null
                      ? '${auditActionLabel(l10n, e.action)} · ${e.targetName}'
                      : auditActionLabel(l10n, e.action),
                  style: AppTextStyles.labelBold.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    AdminStatusBadge(
                      roleOrStatus(l10n, e.from),
                      _valueTone(e.from),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 14,
                      color: scheme.onSurfaceVariant,
                    ),
                    AdminStatusBadge(
                      roleOrStatus(l10n, e.to),
                      _valueTone(e.to),
                    ),
                  ],
                ),
                if (e.reason != null && e.reason!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    e.reason!,
                    style: AppTextStyles.caption.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  '${l10n.adminBy(e.actorName)} · ${adminDateTime(context, e.at)}',
                  style: AppTextStyles.caption.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
