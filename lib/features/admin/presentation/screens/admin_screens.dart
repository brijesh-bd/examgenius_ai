import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_error_text.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/admin_models.dart';
import '../providers/admin_providers.dart';
import '../widgets/admin_ui.dart';
import 'admin_users_screen.dart';

export 'admin_activity_screen.dart';
export 'admin_patterns_screen.dart';
export 'admin_users_screen.dart';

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
    this.customHeader = false,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final String? permission;
  final bool superOnly;
  final List<Widget>? actions;

  /// The page draws its own header once access is confirmed (loading and
  /// "Admins only" keep the standard app bar with its back button).
  final bool customHeader;
  final Widget Function(BuildContext context, AdminAccess access) builder;

  bool _allowed(AdminAccess a) =>
      a.isAdmin &&
      (!superOnly || a.isSuperAdmin) &&
      (permission == null || a.can(permission!));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final access = ref.watch(adminAccessProvider);
    final known = access.value;
    final ownHeader = customHeader && known != null && _allowed(known);
    return Scaffold(
      appBar: ownHeader
          ? null
          : adminAppBar(
              context,
              title: title,
              subtitle: known != null && _allowed(known) ? subtitle : null,
              actions: actions,
            ),
      body: access.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(16),
          child: Skeleton(height: 120),
        ),
        error: (_, _) => _denied(l10n),
        data: (a) => _allowed(a) ? builder(context, a) : _denied(l10n),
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
      // Own branded header once access is confirmed (denied / loading keep the app bar).
      customHeader: true,
      builder: (context, access) {
        final overview = ref.watch(adminOverviewProvider);
        void open(String route, {bool go = false}) =>
            go ? context.go(route) : context.push(route);
        // Every destination keeps its permission check and its route.
        final manage = <Widget>[
          if (access.can('users'))
            AdminManageCard(
              key: const Key('adminUsersEntry'),
              icon: Icons.group_outlined,
              color: AppColors.primary,
              title: l10n.adminUsersTitle,
              description: l10n.adminUsersSub,
              onTap: () => open(AppRoutes.adminUsers),
            ),
          if (access.can('papers')) ...[
            AdminManageCard(
              key: const Key('adminPapersEntry'),
              icon: Icons.library_books_outlined,
              color: AppColors.accent,
              title: l10n.paperBankTitle,
              description: l10n.paperBankSub,
              onTap: () => open(AppRoutes.adminPapers),
            ),
            AdminManageCard(
              key: const Key('adminJobsEntry'),
              icon: Icons.work_history_outlined,
              color: AppColors.warning,
              title: l10n.paperJobsTitle,
              description: l10n.paperJobsSub,
              onTap: () => open(AppRoutes.adminPaperJobs),
            ),
            AdminManageCard(
              key: const Key('adminAutomationEntry'),
              icon: Icons.tune_rounded,
              color: AppColors.previousYear,
              title: l10n.paperAutomationTitle,
              description: l10n.paperAutomationSub,
              onTap: () => open(AppRoutes.adminPaperAutomation),
            ),
          ],
          if (access.can('patterns'))
            AdminManageCard(
              key: const Key('adminPatternsEntry'),
              icon: Icons.rule_folder_outlined,
              color: AppColors.success,
              title: l10n.adminPatternsTitle,
              description: l10n.adminPatternsSub,
              onTap: () => open(AppRoutes.adminPatterns),
            ),
          AdminManageCard(
            key: const Key('adminSyllabusAuditEntry'),
            icon: Icons.fact_check_outlined,
            color: AppColors.libraryIndigo,
            title: l10n.auditTitle,
            description: l10n.auditEntrySub,
            onTap: () => open(AppRoutes.syllabusAudit),
          ),
          if (access.isSuperAdmin)
            AdminManageCard(
              key: const Key('adminAuditEntry'),
              icon: Icons.history_rounded,
              color: AppColors.error,
              title: l10n.adminActivityTitle,
              description: l10n.adminActivitySub,
              onTap: () => open(AppRoutes.adminActivity),
            ),
          AdminManageCard(
            key: const Key('adminStudentAppEntry'),
            icon: Icons.school_outlined,
            color: AppColors.homeNavy,
            title: l10n.adminStudentPreview,
            description: l10n.adminStudentPreviewSub,
            onTap: () => open(AppRoutes.home, go: true),
          ),
        ];
        return SafeArea(
          child: Column(
            children: [
              AdminDashboardHeader(title: l10n.adminDashboardTitle),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => ref.refresh(adminOverviewProvider.future),
                  child: ResponsiveCenter(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      children: [
                        // Role from the server-verified access (never assumed).
                        SuperAdminProfileCard(
                          superAdmin: access.isSuperAdmin,
                          role: roleLabel(l10n, access.role),
                          detail: access.isSuperAdmin
                              ? l10n.adminFullAccessControl
                              : access.permissions
                                    .map((p) => permLabel(l10n, p))
                                    .join(' · '),
                        ),
                        AdminSectionHeader(l10n.adminOverview),
                        overview.when(
                          loading: () => const AdminDashboardSkeleton(),
                          error: (e, _) => _asyncError(
                            context,
                            e,
                            () => ref.invalidate(adminOverviewProvider),
                          ),
                          data: (o) => _OverviewSection(o),
                        ),
                        AdminSectionHeader(l10n.adminManage),
                        AdminPairGrid(children: manage),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Live `/admin/overview` figures: KPI grid, question and mock summaries,
/// compact system status. Every number comes from [o].
class _OverviewSection extends StatelessWidget {
  const _OverviewSection(this.o);
  final AdminOverview o;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      key: const Key('adminOverview'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Narrow phones: KPI cards put the icon above the text (no mid-word breaks).
        LayoutBuilder(
          builder: (context, c) {
            final compact = (c.maxWidth - 10) / 2 < 150;
            return AdminPairGrid(
              children: [
                AdminMetricCard(
                  compact: compact,
                  icon: Icons.people_alt_outlined,
                  color: AppColors.primary,
                  value: '${o.usersTotal}',
                  label: l10n.adminStatUsers,
                ),
                AdminMetricCard(
                  compact: compact,
                  icon: Icons.bolt_outlined,
                  color: AppColors.primary,
                  value: '${o.usersActive30d}',
                  label: l10n.adminStatActive,
                ),
                AdminMetricCard(
                  compact: compact,
                  icon: Icons.admin_panel_settings_outlined,
                  color: AppColors.primary,
                  value: '${o.admins}',
                  label: l10n.adminStatAdmins,
                ),
                AdminMetricCard(
                  compact: compact,
                  icon: Icons.block_outlined,
                  color: AppColors.error,
                  value: '${o.suspended}',
                  label: l10n.adminStatSuspended,
                ),
                AdminMetricCard(
                  compact: compact,
                  icon: Icons.school_outlined,
                  color: AppColors.primary,
                  value: '${o.exams}',
                  label: l10n.adminStatExams,
                ),
                AdminMetricCard(
                  compact: compact,
                  icon: Icons.rule_outlined,
                  color: AppColors.success,
                  value: '${o.patternsAvailable} / ${o.patternsTotal}',
                  label: l10n.adminStatPatterns,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 10),
        QuestionStatusCard(approved: o.bankApproved, toReview: o.bankPending),
        const SizedBox(height: 10),
        MockTestStatusCard(completed: o.mockCompleted, started: o.mockAttempts),
        const SizedBox(height: 10),
        AdminPairGrid(
          gap: 8,
          children: [
            AdminStatusCard(
              icon: Icons.auto_awesome_outlined,
              color: AppColors.accent,
              value: '${o.aiCalls24h}',
              label: l10n.adminStatAiCalls,
            ),
            AdminStatusCard(
              icon: Icons.assignment_turned_in_outlined,
              color: AppColors.success,
              value: '${o.papersPublished}',
              label: l10n.paperStatusPublished,
            ),
            AdminStatusCard(
              icon: Icons.rate_review_outlined,
              color: AppColors.warning,
              value: '${o.papersPending}',
              label: l10n.paperStatusPending,
            ),
            AdminStatusCard(
              icon: Icons.report_gmailerrorred_outlined,
              color: AppColors.error,
              value: '${o.paperJobsFailed}',
              label: l10n.jobFailed,
            ),
          ],
        ),
      ],
    );
  }
}

String roleOrStatus(AppLocalizations l10n, String? v) => switch (v) {
  null => '-',
  'active' => l10n.adminStatusActive,
  'suspended' => l10n.adminStatusSuspended,
  _ => roleLabel(l10n, v),
};
