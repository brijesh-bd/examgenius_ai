import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_error_text.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/admin_models.dart';
import '../providers/admin_providers.dart';

String adminErrorText(AppLocalizations l10n, Object? e) {
  if (e is ApiException) {
    switch (e.code) {
      case 'LAST_SUPER_ADMIN':
        return l10n.adminErrLastSuper;
      case 'SELF_ROLE_CHANGE':
      case 'SELF_STATUS_CHANGE':
        return l10n.adminErrSelf;
      case 'ADMIN_ONLY':
      case 'NO_PERMISSION':
      case 'SUPER_ADMIN_ONLY':
        return l10n.adminErrNoPermission;
    }
    // Paper Bank rules: the server explains exactly what blocked the action
    // (validation errors, status, inventory settings).
    if (e.code != null &&
        e.statusCode != null &&
        e.statusCode! < 500 &&
        e.message.isNotEmpty) {
      return e.message;
    }
  }
  return apiErrorText(l10n, e);
}

String roleLabel(AppLocalizations l10n, String role) => switch (role) {
  'super_admin' => l10n.adminRoleSuper,
  'admin' => l10n.adminRoleAdmin,
  _ => l10n.adminRoleUser,
};

/// Shows [builder] only when the server confirms access (role + optional
/// permission). Every admin API checks again on the server.
class AdminGate extends ConsumerWidget {
  const AdminGate({
    super.key,
    required this.title,
    required this.builder,
    this.permission,
    this.superOnly = false,
    this.actions,
  });

  final String title;
  final String? permission;
  final bool superOnly;
  final List<Widget>? actions;
  final Widget Function(BuildContext context, AdminAccess access) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final access = ref.watch(adminAccessProvider);
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      body: access.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(16),
          child: Skeleton(height: 120),
        ),
        error: (_, _) => _denied(l10n),
        data: (a) {
          final ok =
              a.isAdmin &&
              (!superOnly || a.isSuperAdmin) &&
              (permission == null || a.can(permission!));
          return ok ? builder(context, a) : _denied(l10n);
        },
      ),
    );
  }

  Widget _denied(AppLocalizations l10n) => StateMessage(
    key: const Key('adminDenied'),
    icon: Icons.lock_outline_rounded,
    title: l10n.adminDeniedTitle,
    body: l10n.adminDeniedBody,
  );
}

Widget _asyncError(BuildContext context, Object e, VoidCallback retry) =>
    StateMessage(
      icon: Icons.cloud_off_rounded,
      title: adminErrorText(context.l10n, e),
      actionLabel: context.l10n.retry,
      onAction: retry,
    );

// ── Dashboard ───────────────────────────────────────────────────────────────

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AdminGate(
      title: l10n.adminDashboardTitle,
      builder: (context, access) {
        final overview = ref.watch(adminOverviewProvider);
        return RefreshIndicator(
          onRefresh: () => ref.refresh(adminOverviewProvider.future),
          child: ResponsiveCenter(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.verified_user_outlined),
                    title: Text(roleLabel(l10n, access.role)),
                    subtitle: Text(
                      access.isSuperAdmin
                          ? l10n.adminFullAccess
                          : access.permissions
                                .map((p) => _permLabel(l10n, p))
                                .join(' · '),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SectionHeader(title: l10n.adminOverview),
                overview.when(
                  loading: () => const Skeleton(height: 220),
                  error: (e, _) => _asyncError(
                    context,
                    e,
                    () => ref.invalidate(adminOverviewProvider),
                  ),
                  data: (o) => _OverviewGrid(o),
                ),
                const SizedBox(height: 24),
                SectionHeader(title: l10n.adminManage),
                if (access.can('users')) ...[
                  _NavTile(
                    key: const Key('adminUsersEntry'),
                    icon: Icons.group_outlined,
                    title: l10n.adminUsersTitle,
                    subtitle: l10n.adminUsersSub,
                    route: AppRoutes.adminUsers,
                  ),
                ],
                if (access.can('papers')) ...[
                  _NavTile(
                    key: const Key('adminPapersEntry'),
                    icon: Icons.library_books_outlined,
                    title: l10n.paperBankTitle,
                    subtitle: l10n.paperBankSub,
                    route: AppRoutes.adminPapers,
                  ),
                  _NavTile(
                    icon: Icons.work_history_outlined,
                    title: l10n.paperJobsTitle,
                    subtitle: l10n.paperJobsSub,
                    route: AppRoutes.adminPaperJobs,
                  ),
                  _NavTile(
                    icon: Icons.tune_rounded,
                    title: l10n.paperAutomationTitle,
                    subtitle: l10n.paperAutomationSub,
                    route: AppRoutes.adminPaperAutomation,
                  ),
                ],
                if (access.can('patterns'))
                  _NavTile(
                    key: const Key('adminPatternsEntry'),
                    icon: Icons.rule_folder_outlined,
                    title: l10n.adminPatternsTitle,
                    subtitle: l10n.adminPatternsSub,
                    route: AppRoutes.adminPatterns,
                  ),
                _NavTile(
                  icon: Icons.fact_check_outlined,
                  title: l10n.auditTitle,
                  subtitle: l10n.auditEntrySub,
                  route: AppRoutes.syllabusAudit,
                ),
                if (access.isSuperAdmin)
                  _NavTile(
                    key: const Key('adminAuditEntry'),
                    icon: Icons.history_rounded,
                    title: l10n.adminActivityTitle,
                    subtitle: l10n.adminActivitySub,
                    route: AppRoutes.adminActivity,
                  ),
                _NavTile(
                  icon: Icons.school_outlined,
                  title: l10n.adminStudentPreview,
                  subtitle: l10n.adminStudentPreviewSub,
                  route: AppRoutes.home,
                  go: true,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
    this.go = false,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
  final bool go;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => go ? context.go(route) : context.push(route),
    ),
  );
}

class _OverviewGrid extends StatelessWidget {
  const _OverviewGrid(this.o);
  final AdminOverview o;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tiles = [
      (l10n.adminStatUsers, '${o.usersTotal}', Icons.people_alt_outlined),
      (l10n.adminStatActive, '${o.usersActive30d}', Icons.bolt_outlined),
      (
        l10n.adminStatAdmins,
        '${o.admins}',
        Icons.admin_panel_settings_outlined,
      ),
      (l10n.adminStatSuspended, '${o.suspended}', Icons.block_outlined),
      (l10n.adminStatExams, '${o.exams}', Icons.school_outlined),
      (
        l10n.adminStatPatterns,
        '${o.patternsAvailable} / ${o.patternsTotal}',
        Icons.rule_outlined,
      ),
      (
        l10n.adminStatBankApproved,
        '${o.bankApproved}',
        Icons.check_circle_outline,
      ),
      (l10n.adminStatBankPending, '${o.bankPending}', Icons.pending_outlined),
      (
        l10n.adminStatMockAttempts,
        '${o.mockCompleted} / ${o.mockAttempts}',
        Icons.timer_outlined,
      ),
      (l10n.adminStatAiCalls, '${o.aiCalls24h}', Icons.auto_awesome_outlined),
      (
        l10n.paperStatusPublished,
        '${o.papersPublished}',
        Icons.assignment_turned_in_outlined,
      ),
      (
        l10n.paperStatusPending,
        '${o.papersPending}',
        Icons.rate_review_outlined,
      ),
      (
        l10n.jobFailed,
        '${o.paperJobsFailed}',
        Icons.report_gmailerrorred_outlined,
      ),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 720 ? 4 : (c.maxWidth >= 420 ? 3 : 2);
        final w = (c.maxWidth - (cols - 1) * 8) / cols;
        final theme = Theme.of(context);
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final t in tiles)
              SizedBox(
                width: w,
                child: Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(t.$3, color: theme.colorScheme.primary),
                        const SizedBox(height: 8),
                        Text(t.$2, style: theme.textTheme.titleLarge),
                        Text(
                          t.$1,
                          style: theme.textTheme.bodySmall,
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

String _permLabel(AppLocalizations l10n, String p) => switch (p) {
  'questions' => l10n.adminPermQuestions,
  'papers' => l10n.adminPermPapers,
  'patterns' => l10n.adminPermPatterns,
  'content' => l10n.adminPermContent,
  'analytics' => l10n.adminPermAnalytics,
  'users' => l10n.adminPermUsers,
  _ => p,
};

// ── Users & roles ───────────────────────────────────────────────────────────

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

  void _set(AdminUserQuery q) => setState(() => _query = q);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AdminGate(
      title: l10n.adminUsersTitle,
      permission: 'users',
      builder: (context, access) {
        final page = ref.watch(adminUsersProvider(_query));
        return ResponsiveCenter(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextField(
                  key: const Key('adminUserSearch'),
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search_rounded),
                    hintText: l10n.adminUserSearchHint,
                  ),
                  onSubmitted: (v) => _set(
                    AdminUserQuery(
                      text: v,
                      role: _query.role,
                      status: _query.status,
                    ),
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (final (label, role, status) in [
                      (l10n.adminFilterAll, null, null),
                      (l10n.adminRoleAdmin, 'admin', null),
                      (l10n.adminRoleSuper, 'super_admin', null),
                      (l10n.adminRoleUser, 'user', null),
                      (l10n.adminStatusSuspended, null, 'suspended'),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(label),
                          selected:
                              _query.role == role && _query.status == status,
                          onSelected: (_) => _set(
                            AdminUserQuery(
                              text: _query.text,
                              role: role,
                              status: status,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: page.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.all(16),
                    child: Skeleton(height: 200),
                  ),
                  error: (e, _) => _asyncError(
                    context,
                    e,
                    () => ref.invalidate(adminUsersProvider(_query)),
                  ),
                  data: (p) => p.items.isEmpty
                      ? StateMessage(
                          icon: Icons.person_search_outlined,
                          title: l10n.adminNoUsers,
                        )
                      : ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            Text(
                              l10n.adminUsersCount(p.total),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            for (final u in p.items)
                              _UserCard(
                                user: u,
                                canManage: access.isSuperAdmin,
                              ),
                            if (p.hasMore || p.page > 1)
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  TextButton(
                                    onPressed: p.page > 1
                                        ? () => _set(_page(p.page - 1))
                                        : null,
                                    child: Text(l10n.previous),
                                  ),
                                  Text('${p.page}'),
                                  TextButton(
                                    onPressed: p.hasMore
                                        ? () => _set(_page(p.page + 1))
                                        : null,
                                    child: Text(l10n.next),
                                  ),
                                ],
                              ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  AdminUserQuery _page(int n) => AdminUserQuery(
    text: _query.text,
    role: _query.role,
    status: _query.status,
    page: n,
  );
}

class _UserCard extends ConsumerWidget {
  const _UserCard({required this.user, required this.canManage});
  final AdminUser user;
  final bool canManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Card(
      child: ListTile(
        key: Key('adminUser_${user.id}'),
        title: Text(user.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          [
            '+91 ${user.mobile}',
            ?user.email,
            [
              roleLabel(l10n, user.role),
              if (user.suspended) l10n.adminStatusSuspended,
            ].join(' · '),
          ].join('\n'),
        ),
        isThreeLine: true,
        leading: CircleAvatar(
          backgroundColor: user.suspended
              ? theme.colorScheme.errorContainer
              : theme.colorScheme.primaryContainer,
          child: Icon(
            user.role == 'user'
                ? Icons.person_outline
                : Icons.admin_panel_settings_outlined,
          ),
        ),
        trailing: canManage
            ? IconButton(
                tooltip: l10n.adminManageUser,
                icon: const Icon(Icons.more_vert_rounded),
                onPressed: () => _sheet(context, ref),
              )
            : null,
      ),
    );
  }

  Future<void> _sheet(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(adminUserActionsProvider);
    Future<void> run(Future<void> Function() f, String done) async {
      try {
        await f();
        messenger.showSnackBar(SnackBar(content: Text(done)));
      } on Object catch (e) {
        messenger.showSnackBar(
          SnackBar(content: Text(adminErrorText(l10n, e))),
        );
      }
    }

    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text(user.name), subtitle: Text(user.mobile)),
            if (user.role != 'admin')
              ListTile(
                key: const Key('adminMakeAdmin'),
                leading: const Icon(Icons.admin_panel_settings_outlined),
                title: Text(l10n.adminMakeAdmin),
                onTap: () => Navigator.pop(c, 'admin'),
              ),
            if (user.role == 'admin')
              ListTile(
                leading: const Icon(Icons.tune_rounded),
                title: Text(l10n.adminEditPermissions),
                onTap: () => Navigator.pop(c, 'admin'),
              ),
            if (user.role != 'super_admin')
              ListTile(
                leading: const Icon(Icons.workspace_premium_outlined),
                title: Text(l10n.adminMakeSuper),
                onTap: () => Navigator.pop(c, 'super_admin'),
              ),
            if (user.role != 'user')
              ListTile(
                key: const Key('adminRevoke'),
                leading: const Icon(Icons.remove_moderator_outlined),
                title: Text(l10n.adminRevoke),
                onTap: () => Navigator.pop(c, 'user'),
              ),
            ListTile(
              leading: Icon(
                user.suspended ? Icons.lock_open_rounded : Icons.block_outlined,
              ),
              title: Text(
                user.suspended ? l10n.adminReactivate : l10n.adminSuspend,
              ),
              onTap: () => Navigator.pop(c, 'status'),
            ),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;

    if (choice == 'status') {
      final next = user.suspended ? 'active' : 'suspended';
      if (!await _confirm(
        context,
        user.suspended ? l10n.adminReactivate : l10n.adminSuspend,
        user.name,
      )) {
        return;
      }
      await run(() => actions.setStatus(user.id, next), l10n.adminSaved);
      return;
    }
    if (choice == 'admin') {
      final perms = await _pickPermissions(context, user.permissions);
      if (perms == null) return;
      await run(
        () => actions.setRole(user.id, 'admin', perms),
        l10n.adminSaved,
      );
      return;
    }
    if (!context.mounted) return;
    if (!await _confirm(context, roleLabel(l10n, choice), user.name)) return;
    await run(() => actions.setRole(user.id, choice), l10n.adminSaved);
  }

  Future<bool> _confirm(
    BuildContext context,
    String title,
    String body,
  ) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(c.l10n.cancel),
            ),
            TextButton(
              key: const Key('adminConfirm'),
              onPressed: () => Navigator.pop(c, true),
              child: Text(c.l10n.adminConfirm),
            ),
          ],
        ),
      ) ??
      false;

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
                    title: Text(_permLabel(c.l10n, p)),
                    onChanged: (v) => setState(
                      () => v! ? selected.add(p) : selected.remove(p),
                    ),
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
}

// ── Exam patterns ───────────────────────────────────────────────────────────

class AdminPatternsScreen extends ConsumerWidget {
  const AdminPatternsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AdminGate(
      title: l10n.adminPatternsTitle,
      permission: 'patterns',
      builder: (context, _) => ref
          .watch(adminPatternsProvider)
          .when(
            loading: () => const Padding(
              padding: EdgeInsets.all(16),
              child: Skeleton(height: 200),
            ),
            error: (e, _) => _asyncError(
              context,
              e,
              () => ref.invalidate(adminPatternsProvider),
            ),
            data: (rows) => ResponsiveCenter(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    l10n.adminPatternsHelp,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  for (final r in rows) _PatternCard(r),
                ],
              ),
            ),
          ),
    );
  }
}

class _PatternCard extends StatelessWidget {
  const _PatternCard(this.r);
  final PatternStatusRow r;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final reason = switch (r.unavailableReason) {
      null => null,
      'NOT_VERIFIED' => l10n.adminReasonNotVerified,
      'MARKING_NOT_VERIFIED' => l10n.adminReasonMarking,
      'NO_SECTIONS' => l10n.adminReasonNoSections,
      'UNMAPPED_SECTION' => l10n.adminReasonUnmapped,
      'NO_PATTERN' => l10n.adminReasonNoPattern,
      final other => other,
    };
    return Card(
      child: ListTile(
        leading: Icon(
          r.available ? Icons.verified_rounded : Icons.hourglass_top_rounded,
          color: r.available ? cs.primary : cs.error,
        ),
        title: Text([r.examName, ?r.stage].join(' — ')),
        subtitle: Text(
          [
            if (r.totalQuestions != null)
              l10n.adminPatternFigures(
                r.totalQuestions!,
                '${r.totalMarks ?? '-'}',
                r.durationMinutes ?? 0,
              ),
            r.available ? l10n.adminPatternReady : l10n.adminPatternPending,
            ?reason,
            if (r.verifiedOn != null) l10n.adminVerifiedOn(r.verifiedOn!),
          ].join('\n'),
        ),
        isThreeLine: true,
      ),
    );
  }
}

// ── Activity log ────────────────────────────────────────────────────────────

class AdminActivityScreen extends ConsumerWidget {
  const AdminActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final loc = MaterialLocalizations.of(context);
    return AdminGate(
      title: l10n.adminActivityTitle,
      superOnly: true,
      builder: (context, _) => ref
          .watch(adminAuditLogProvider)
          .when(
            loading: () => const Padding(
              padding: EdgeInsets.all(16),
              child: Skeleton(height: 200),
            ),
            error: (e, _) => _asyncError(
              context,
              e,
              () => ref.invalidate(adminAuditLogProvider),
            ),
            data: (items) => items.isEmpty
                ? StateMessage(
                    icon: Icons.history_rounded,
                    title: l10n.adminNoActivity,
                  )
                : ResponsiveCenter(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        for (final e in items)
                          Card(
                            child: ListTile(
                              title: Text(
                                [
                                  e.targetName ?? '',
                                  '${roleOrStatus(l10n, e.from)} → ${roleOrStatus(l10n, e.to)}',
                                ].join('\n'),
                              ),
                              subtitle: Text(
                                [
                                  l10n.adminBy(e.actorName),
                                  if (e.at != null)
                                    '${loc.formatMediumDate(e.at!)} ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(e.at!))}',
                                ].join(' · '),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
    );
  }
}

String roleOrStatus(AppLocalizations l10n, String? v) => switch (v) {
  null => '-',
  'active' => l10n.adminStatusActive,
  'suspended' => l10n.adminStatusSuspended,
  _ => roleLabel(l10n, v),
};
