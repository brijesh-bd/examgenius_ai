import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../practice_test/presentation/widgets/question_visual_renderer.dart';
import '../../domain/paper_models.dart';
import '../providers/admin_providers.dart';
import '../widgets/admin_ui.dart';
import 'admin_screens.dart';

String paperStatusLabel(AppLocalizations l10n, PaperStatus s) => switch (s) {
  PaperStatus.failed => l10n.paperStatusFailed,
  PaperStatus.pendingReview => l10n.paperStatusPending,
  PaperStatus.approved => l10n.paperStatusApproved,
  PaperStatus.published => l10n.paperStatusPublished,
  PaperStatus.unpublished => l10n.paperStatusUnpublished,
  PaperStatus.rejected => l10n.paperStatusRejected,
};

AdminTone paperStatusTone(PaperStatus s) => switch (s) {
  PaperStatus.published => AdminTone.success,
  PaperStatus.approved => AdminTone.info,
  PaperStatus.pendingReview => AdminTone.warning,
  PaperStatus.failed || PaperStatus.rejected => AdminTone.danger,
  PaperStatus.unpublished => AdminTone.neutral,
};

Color paperStatusColor(ColorScheme cs, PaperStatus s) => switch (s) {
  PaperStatus.published => AppColors.success,
  PaperStatus.approved => cs.primary,
  PaperStatus.pendingReview => AppColors.warning,
  PaperStatus.failed || PaperStatus.rejected => cs.error,
  PaperStatus.unpublished => cs.onSurfaceVariant,
};

String _jobStatusLabel(AppLocalizations l10n, String s) => switch (s) {
  'queued' => l10n.jobQueued,
  'running' => l10n.jobRunning,
  'succeeded' => l10n.jobSucceeded,
  'failed' => l10n.jobStatusFailed,
  _ => s,
};

/// Queued grey, running blue, completed green, failed red.
AdminTone _jobTone(String s) => switch (s) {
  'running' => AdminTone.info,
  'succeeded' => AdminTone.success,
  'failed' => AdminTone.danger,
  _ => AdminTone.neutral,
};

String _lang(AppLocalizations l10n, String code) =>
    code == 'hi' ? l10n.hindi : l10n.english;

Future<bool> _act(
  BuildContext context,
  Future<void> Function() f, {
  String? done,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  try {
    await f();
    messenger.showSnackBar(SnackBar(content: Text(done ?? l10n.adminSaved)));
    return true;
  } on Object catch (e) {
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: AppColors.error,
        content: Text(adminErrorText(l10n, e)),
      ),
    );
    return false;
  }
}

Widget _muted(BuildContext context, String text, {int? maxLines}) => Text(
  text,
  maxLines: maxLines,
  overflow: maxLines == null ? null : TextOverflow.ellipsis,
  style: AppTextStyles.caption.copyWith(
    color: Theme.of(context).colorScheme.onSurfaceVariant,
  ),
);

/// Coloured note box (info / warning / danger).
class _Note extends StatelessWidget {
  const _Note(
    this.text, {
    this.tone = AdminTone.info,
    this.icon = Icons.info_outline_rounded,
  });
  final String text;
  final AdminTone tone;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = tone.color(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: c),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: AppTextStyles.bodySmall)),
        ],
      ),
    );
  }
}

/// Used / limit bar for the monthly AI question budget.
class _BudgetBar extends StatelessWidget {
  const _BudgetBar({required this.used, required this.budget});
  final int used;
  final int budget;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final share = budget <= 0 ? 1.0 : (used / budget).clamp(0.0, 1.0);
    final tone = share >= 1
        ? AdminTone.danger
        : share >= 0.8
        ? AdminTone.warning
        : AdminTone.ai;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: share,
            minHeight: 8,
            color: tone.color(context),
            backgroundColor: tone.color(context).withValues(alpha: 0.15),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            AdminStatusBadge(l10n.paperBudgetUsed(used), tone),
            AdminStatusBadge(l10n.paperBudgetLimit(budget), AdminTone.neutral),
            AdminStatusBadge(
              l10n.paperBudgetRemaining(budget - used < 0 ? 0 : budget - used),
              budget - used > 0 ? AdminTone.success : AdminTone.danger,
            ),
          ],
        ),
      ],
    );
  }
}

// ── Paper Bank (list + statistics) ─────────────────────────────────────────

class AdminPaperBankScreen extends ConsumerStatefulWidget {
  const AdminPaperBankScreen({super.key});

  @override
  ConsumerState<AdminPaperBankScreen> createState() =>
      _AdminPaperBankScreenState();
}

class _AdminPaperBankScreenState extends ConsumerState<AdminPaperBankScreen> {
  PaperStatus? _status = PaperStatus.pendingReview;
  bool _all = false;
  String _text = '';
  String? _exam;
  String? _stage;
  String? _language;

  bool _match(PaperSummary p) {
    final t = _text.trim().toLowerCase();
    return (t.isEmpty ||
            p.title.toLowerCase().contains(t) ||
            p.examName.toLowerCase().contains(t)) &&
        (_exam == null || p.examName == _exam) &&
        (_stage == null || p.stage == _stage) &&
        (_language == null || p.language == _language);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AdminGate(
      title: l10n.paperBankTitle,
      subtitle: l10n.paperBankSub,
      permission: 'papers',
      actions: [
        IconButton(
          tooltip: l10n.paperJobsTitle,
          icon: const Icon(Icons.work_history_outlined),
          onPressed: () => context.push(AppRoutes.adminPaperJobs),
        ),
        IconButton(
          tooltip: l10n.paperAutomationTitle,
          icon: const Icon(Icons.tune_rounded),
          onPressed: () => context.push(AppRoutes.adminPaperAutomation),
        ),
      ],
      builder: (context, _) {
        final filter = _all ? null : _status;
        final list = ref.watch(adminPapersProvider(filter));
        final items = list.value?.items ?? const <PaperSummary>[];
        final exams = {
          for (final p in items)
            if (p.examName.isNotEmpty) p.examName,
        }.toList()..sort();
        final stages = {
          for (final p in items)
            if (p.stage.isNotEmpty && (_exam == null || p.examName == _exam))
              p.stage,
        }.toList()..sort();
        return AdminPage(
          onRefresh: () async =>
              ref.read(paperRevisionProvider.notifier).bump(),
          children: [
            const _StatsPanel(),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const Key('paperGenerate'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                builder: (_) => const _GenerateSheet(),
              ),
              icon: const Icon(Icons.auto_awesome_rounded),
              label: Text(l10n.paperGenerate),
            ),
            const SizedBox(height: 16),
            AdminSectionHeader(l10n.paperListTitle),
            const SizedBox(height: 10),
            AdminSearchBar(
              fieldKey: const Key('paperSearch'),
              hint: l10n.paperSearchHint,
              onChanged: (v) => setState(() => _text = v),
            ),
            const SizedBox(height: 10),
            AdminFilterBar([
              for (final s in [
                PaperStatus.pendingReview,
                PaperStatus.published,
                PaperStatus.approved,
                PaperStatus.failed,
                PaperStatus.rejected,
                PaperStatus.unpublished,
              ])
                (
                  label: paperStatusLabel(l10n, s),
                  selected: !_all && _status == s,
                  onTap: () => setState(() {
                    _all = false;
                    _status = s;
                  }),
                  key: Key('paperFilter_${s.json}'),
                ),
              (
                label: l10n.adminFilterAllStatus,
                selected: _all,
                onTap: () => setState(() => _all = true),
                key: const Key('paperFilter_all'),
              ),
            ]),
            if (exams.length > 1) ...[
              const SizedBox(height: 6),
              AdminFilterBar([
                (
                  label: l10n.paperAllExams,
                  selected: _exam == null,
                  onTap: () => setState(() {
                    _exam = null;
                    _stage = null;
                  }),
                  key: const Key('paperExam_all'),
                ),
                for (final e in exams)
                  (
                    label: e,
                    selected: _exam == e,
                    onTap: () => setState(() {
                      _exam = e;
                      _stage = null;
                    }),
                    key: Key('paperExam_$e'),
                  ),
              ]),
            ],
            if (stages.length > 1) ...[
              const SizedBox(height: 6),
              AdminFilterBar([
                (
                  label: l10n.paperAllStages,
                  selected: _stage == null,
                  onTap: () => setState(() => _stage = null),
                  key: const Key('paperStage_all'),
                ),
                for (final s in stages)
                  (
                    label: s,
                    selected: _stage == s,
                    onTap: () => setState(() => _stage = s),
                    key: Key('paperStage_$s'),
                  ),
              ]),
            ],
            const SizedBox(height: 6),
            AdminFilterBar([
              (
                label: l10n.paperAllLanguages,
                selected: _language == null,
                onTap: () => setState(() => _language = null),
                key: const Key('paperLang_all'),
              ),
              (
                label: l10n.english,
                selected: _language == 'en',
                onTap: () => setState(() => _language = 'en'),
                key: const Key('paperLang_en'),
              ),
              (
                label: l10n.hindi,
                selected: _language == 'hi',
                onTap: () => setState(() => _language = 'hi'),
                key: const Key('paperLang_hi'),
              ),
            ]),
            const SizedBox(height: 12),
            ...list.when(
              loading: () => [const AdminLoadingState()],
              error: (e, _) => [
                AdminErrorState(
                  message: adminErrorText(l10n, e),
                  onRetry: () => ref.invalidate(adminPapersProvider(filter)),
                ),
              ],
              data: (page) {
                final shown = page.items.where(_match).toList();
                if (shown.isEmpty) {
                  return [
                    AdminEmptyState(
                      icon: Icons.description_outlined,
                      title: l10n.paperNone,
                    ),
                  ];
                }
                return [for (final p in shown) _PaperTile(p)];
              },
            ),
          ],
        );
      },
    );
  }
}

class _PaperTile extends StatelessWidget {
  const _PaperTile(this.p);
  final PaperSummary p;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final loc = MaterialLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AdminCard(
        key: Key('paper_${p.id}'),
        onTap: () => context.push(AdminPaperPreviewScreen.path(p.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AdminIconTile(
                  Icons.description_rounded,
                  paperStatusColor(scheme, p.status),
                  size: 38,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelBold.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      _muted(
                        context,
                        [
                          if (p.examName.isNotEmpty) p.examName,
                          if (p.stage.isNotEmpty) p.stage,
                          _lang(l10n, p.language),
                        ].join(' · '),
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                AdminStatusBadge(
                  paperStatusLabel(l10n, p.status),
                  paperStatusTone(p.status),
                ),
                AdminStatusBadge(
                  l10n.paperVersion(p.version),
                  AdminTone.neutral,
                ),
                if (p.errorCount > 0)
                  AdminStatusBadge(
                    l10n.paperErrors(p.errorCount),
                    AdminTone.danger,
                    icon: Icons.error_outline_rounded,
                  ),
                if (p.warningCount > 0)
                  AdminStatusBadge(
                    l10n.paperWarnings(p.warningCount),
                    AdminTone.warning,
                    icon: Icons.warning_amber_rounded,
                  ),
                if (p.errorCount == 0 &&
                    p.warningCount == 0 &&
                    p.validationPassed)
                  AdminStatusBadge(
                    l10n.paperChecksOk,
                    AdminTone.success,
                    icon: Icons.check_circle_outline_rounded,
                  ),
                if (p.aiQuestions > 0)
                  AdminStatusBadge(
                    l10n.paperAiQuestions(p.aiQuestions),
                    AdminTone.ai,
                    icon: Icons.auto_awesome_rounded,
                  ),
                if (p.autoPublished)
                  AdminStatusBadge(l10n.paperAutoPublished, AdminTone.info),
              ],
            ),
            const SizedBox(height: 8),
            _muted(
              context,
              [
                l10n.adminPatternFigures(
                  p.totalQuestions,
                  p.totalMarks?.toStringAsFixed(0) ?? '-',
                  p.durationMinutes,
                ),
                if (p.createdAt != null)
                  loc.formatMediumDate(p.createdAt!.toLocal()),
              ].join(' · '),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsPanel extends ConsumerWidget {
  const _StatsPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return ref
        .watch(adminPaperStatsProvider)
        .when(
          loading: () => const AdminLoadingState(blocks: 1),
          error: (e, _) => _Note(
            adminErrorText(l10n, e),
            tone: AdminTone.danger,
            icon: Icons.cloud_off_rounded,
          ),
          data: (s) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdminStatGrid([
                (
                  icon: Icons.public_rounded,
                  tone: AdminTone.success,
                  value: '${s.papers['published'] ?? 0}',
                  label: l10n.paperStatusPublished,
                ),
                (
                  icon: Icons.rate_review_outlined,
                  tone: AdminTone.warning,
                  value: '${s.papers['pending_review'] ?? 0}',
                  label: l10n.paperStatusPending,
                ),
                (
                  icon: Icons.rule_rounded,
                  tone: AdminTone.danger,
                  value: '${s.papers['failed'] ?? 0}',
                  label: l10n.paperStatusFailed,
                ),
                (
                  icon: Icons.error_outline_rounded,
                  tone: AdminTone.danger,
                  value: '${s.jobs['failed'] ?? 0}',
                  label: l10n.jobFailed,
                ),
              ]),
              const SizedBox(height: 10),
              AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        AdminIconTile(
                          Icons.auto_awesome_rounded,
                          AppColors.accent,
                          size: 30,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.paperAiThisMonth,
                            style: AppTextStyles.labelBold.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _BudgetBar(
                      used: s.aiQuestionsThisMonth,
                      budget: s.aiBudget,
                    ),
                  ],
                ),
              ),
              if (s.topPapers.isNotEmpty) ...[
                const SizedBox(height: 10),
                AdminDetailSection(
                  title: l10n.paperMostAttempted,
                  icon: Icons.trending_up_rounded,
                  tone: AdminTone.success,
                  children: [
                    for (final u in s.topPapers.take(5))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              u.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySmall.copyWith(
                                fontWeight: AppFontWeights.semiBold,
                              ),
                            ),
                            _muted(
                              context,
                              l10n.paperUsageLine(
                                u.attempts,
                                u.completed,
                                u.averagePercent?.toStringAsFixed(1) ?? '—',
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        );
  }
}

class _GenerateSheet extends ConsumerStatefulWidget {
  const _GenerateSheet();

  @override
  ConsumerState<_GenerateSheet> createState() => _GenerateSheetState();
}

class _GenerateSheetState extends ConsumerState<_GenerateSheet> {
  String? _scope;
  int _count = 1;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cfg = ref.watch(adminPaperConfigProvider);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: cfg.when(
          loading: () => const AdminLoadingState(blocks: 1),
          error: (e, _) => Text(adminErrorText(l10n, e)),
          data: (c) {
            final ready = c.scopes.where((s) => s.patternAvailable).toList();
            final selected = ready.where((s) => s.scope == _scope).firstOrNull;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    AdminIconTile(
                      Icons.auto_awesome_rounded,
                      AppColors.accent,
                      size: 36,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(l10n.paperGenerate, style: AppTextStyles.h3),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _Note(l10n.paperGenerateHelp),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  key: const Key('paperScope'),
                  initialValue: _scope,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.paperExamStage),
                  items: [
                    for (final s in ready)
                      DropdownMenuItem(
                        value: s.scope,
                        child: Text(
                          '${s.examName} · ${s.stage} · ${_lang(l10n, s.language)}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _scope = v),
                ),
                if (ready.isEmpty) ...[
                  const SizedBox(height: 8),
                  _Note(
                    l10n.paperNoReadyStage,
                    tone: AdminTone.warning,
                    icon: Icons.warning_amber_rounded,
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: Text(l10n.paperCount)),
                    IconButton(
                      tooltip: l10n.paperFewer,
                      onPressed: _count > 1
                          ? () => setState(() => _count--)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text('$_count', style: AppTextStyles.labelBold),
                    IconButton(
                      tooltip: l10n.paperMore,
                      onPressed: _count < 5
                          ? () => setState(() => _count++)
                          : null,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                FilledButton(
                  key: const Key('paperGenerateConfirm'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: selected == null || _busy
                      ? null
                      : () async {
                          setState(() => _busy = true);
                          final nav = Navigator.of(context);
                          await _act(
                            context,
                            () => ref
                                .read(paperActionsProvider)
                                .run(
                                  (r) => r.generate(
                                    selected.patternId,
                                    selected.language,
                                    _count,
                                  ),
                                ),
                            done: l10n.paperQueued,
                          );
                          if (mounted) nav.pop();
                        },
                  child: _busy
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.paperQueue),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ── Paper preview + review ─────────────────────────────────────────────────

class AdminPaperPreviewScreen extends ConsumerWidget {
  const AdminPaperPreviewScreen({super.key, required this.paperId});
  final String paperId;

  static String path(String id) =>
      AppRoutes.adminPaperPreview.replaceFirst(':paperId', id);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AdminGate(
      title: l10n.paperPreviewTitle,
      permission: 'papers',
      builder: (context, _) => ref
          .watch(adminPaperProvider(paperId))
          .when(
            loading: () => const AdminPage(children: [AdminLoadingState()]),
            error: (e, _) => AdminErrorState(
              message: adminErrorText(l10n, e),
              onRetry: () => ref.invalidate(adminPaperProvider(paperId)),
            ),
            data: (p) => _PaperBody(p),
          ),
    );
  }
}

class _PaperBody extends ConsumerStatefulWidget {
  const _PaperBody(this.p);
  final PaperDetail p;

  @override
  ConsumerState<_PaperBody> createState() => _PaperBodyState();
}

class _PaperBodyState extends ConsumerState<_PaperBody> {
  String? _busy;

  Future<String?> _reason(BuildContext context) {
    final c = TextEditingController();
    final l10n = context.l10n;
    return showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        icon: const Icon(Icons.block_rounded, color: AppColors.error),
        title: Text(l10n.paperReject),
        content: TextField(
          key: const Key('paperRejectReason'),
          controller: c,
          maxLength: 500,
          decoration: InputDecoration(labelText: l10n.paperRejectReason),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('paperRejectConfirm'),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.pop(d, c.text.trim()),
            child: Text(l10n.paperReject),
          ),
        ],
      ),
    );
  }

  /// Shows [warnings] and returns their codes once the reviewer accepts them
  /// (null = cancelled). No warnings → nothing to confirm.
  Future<List<String>?> _reviewWarnings(
    BuildContext context,
    List<ValidationIssue> warnings,
    String action,
  ) async {
    if (warnings.isEmpty) return const [];
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded, color: AppColors.warning),
        title: Text(l10n.paperReviewWarnings(warnings.length)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final w in warnings)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text('• ${w.message}'),
                ),
              Text(l10n.paperReviewWarningsBody),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('paperAckConfirm'),
            onPressed: () => Navigator.pop(d, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok == true ? [for (final w in warnings) w.code] : null;
  }

  Future<void> _go(String id, Future<void> Function() f, [String? done]) async {
    setState(() => _busy = id);
    await _act(context, f, done: done);
    if (mounted) setState(() => _busy = null);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final s = p.summary;
    final actions = ref.read(paperActionsProvider);

    AdminActionButton button(
      String id,
      String label,
      IconData icon,
      VoidCallback onTap, {
      bool primary = false,
      bool danger = false,
    }) => AdminActionButton(
      key: Key(id),
      label: label,
      icon: icon,
      primary: primary,
      danger: danger,
      loading: _busy == id,
      onPressed: _busy == null ? onTap : null,
    );

    final buttons = <Widget>[
      if (s.status == PaperStatus.pendingReview)
        button(
          'paperApprove',
          l10n.paperApprove,
          Icons.check_rounded,
          primary: true,
          () async {
            final ack = await _reviewWarnings(
              context,
              p.warnings,
              l10n.paperApprove,
            );
            if (ack == null || !context.mounted) return;
            await _go(
              'paperApprove',
              () => actions.run(
                (r) => r.review(s.id, approve: true, acknowledgeWarnings: ack),
              ),
              l10n.paperStatusApproved,
            );
          },
        ),
      if (s.status == PaperStatus.approved ||
          s.status == PaperStatus.unpublished)
        button(
          'paperPublish',
          l10n.paperPublish,
          Icons.public_rounded,
          primary: true,
          () async {
            // Only warnings that appeared after approval need a fresh look.
            final ack = await _reviewWarnings(
              context,
              p.newWarnings,
              l10n.paperPublish,
            );
            if (ack == null || !context.mounted) return;
            await _go(
              'paperPublish',
              () =>
                  actions.run((r) => r.publish(s.id, acknowledgeWarnings: ack)),
              l10n.paperStatusPublished,
            );
          },
        ),
      if (s.status == PaperStatus.published)
        button(
          'paperUnpublish',
          l10n.paperUnpublish,
          Icons.visibility_off_outlined,
          () async {
            final ok = await showAdminConfirmation(
              context,
              title: l10n.paperUnpublish,
              message: l10n.paperUnpublishConfirm,
              confirmLabel: l10n.paperUnpublish,
              danger: true,
              confirmKey: const Key('paperUnpublishConfirm'),
            );
            if (!ok || !context.mounted) return;
            await _go(
              'paperUnpublish',
              () => actions.run((r) => r.unpublish(s.id)),
              l10n.paperStatusUnpublished,
            );
          },
        ),
      if (s.status == PaperStatus.pendingReview ||
          s.status == PaperStatus.approved ||
          s.status == PaperStatus.failed)
        button(
          'paperReject',
          l10n.paperReject,
          Icons.block_rounded,
          danger: true,
          () async {
            final why = await _reason(context);
            if (why == null || why.isEmpty || !context.mounted) return;
            await _go(
              'paperReject',
              () => actions.run(
                (r) => r.review(s.id, approve: false, comment: why),
              ),
              l10n.paperStatusRejected,
            );
          },
        ),
      if (!s.status.editable)
        button(
          'paperNewVersion',
          l10n.paperNewVersion,
          Icons.copy_all_rounded,
          () => _go('paperNewVersion', () async {
            final v = await actions.run((r) => r.newVersion(s.id));
            if (context.mounted) {
              context.pushReplacement(
                AdminPaperPreviewScreen.path(v.summary.id),
              );
            }
          }, l10n.paperNewVersionDone),
        ),
      button(
        'paperRevalidate',
        l10n.paperRevalidate,
        Icons.fact_check_outlined,
        () => _go(
          'paperRevalidate',
          () => actions.run((r) => r.revalidate(s.id)),
        ),
      ),
    ];

    return AdminPage(
      onRefresh: () async => ref.invalidate(adminPaperProvider(s.id)),
      children: [
        AdminCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.title,
                style: AppTextStyles.h3.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: 4),
              _muted(
                context,
                [
                  if (s.examName.isNotEmpty) s.examName,
                  if (s.stage.isNotEmpty) s.stage,
                  _lang(l10n, s.language),
                ].join(' · '),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  AdminStatusBadge(
                    paperStatusLabel(l10n, s.status),
                    paperStatusTone(s.status),
                  ),
                  AdminStatusBadge(
                    l10n.paperVersion(s.version),
                    AdminTone.neutral,
                  ),
                  if (s.aiQuestions > 0)
                    AdminStatusBadge(
                      l10n.paperAiQuestions(s.aiQuestions),
                      AdminTone.ai,
                      icon: Icons.auto_awesome_rounded,
                    ),
                  if (s.autoPublished)
                    AdminStatusBadge(l10n.paperAutoPublished, AdminTone.info),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                l10n.adminPatternFigures(
                  s.totalQuestions,
                  '${s.totalMarks ?? '-'}',
                  s.durationMinutes,
                ),
                style: AppTextStyles.bodySmall.copyWith(
                  color: scheme.onSurface,
                ),
              ),
              if (s.reviewComment != null) ...[
                const SizedBox(height: 8),
                _Note(
                  l10n.paperReviewNote(s.reviewComment!),
                  tone: AdminTone.neutral,
                  icon: Icons.comment_outlined,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        AdminDetailSection(
          title: l10n.adminActionsTitle,
          icon: Icons.gavel_rounded,
          children: [Wrap(spacing: 8, runSpacing: 8, children: buttons)],
        ),
        AdminDetailSection(
          title: l10n.paperValidation,
          icon: Icons.fact_check_rounded,
          tone: p.errors.isNotEmpty
              ? AdminTone.danger
              : p.warnings.isNotEmpty
              ? AdminTone.warning
              : AdminTone.success,
          children: [
            if (p.errors.isEmpty && p.warnings.isEmpty)
              _Note(
                l10n.paperAllChecksPassed,
                tone: AdminTone.success,
                icon: Icons.check_circle_rounded,
              ),
            if (p.errors.isNotEmpty) ...[
              _IssueGroup(
                title: l10n.paperErrorsTitle(p.errors.length),
                hint: l10n.paperErrorsHint,
                tone: AdminTone.danger,
                icon: Icons.error_rounded,
                issues: p.errors,
              ),
              const SizedBox(height: 10),
            ],
            if (p.warnings.isNotEmpty)
              _IssueGroup(
                title: l10n.paperWarningsTitle(p.warnings.length),
                hint: l10n.paperWarningsHint,
                tone: AdminTone.warning,
                icon: Icons.warning_amber_rounded,
                issues: p.warnings,
              ),
          ],
        ),
        AdminSectionHeader(l10n.paperQuestions(p.questions.length)),
        const SizedBox(height: 8),
        for (final (i, q) in p.questions.indexed)
          _QuestionCard(
            index: i,
            q: q,
            flagged: p.errors.any((e) => e.index == i),
            onReplace: s.status.editable
                ? () => _go(
                    'paperReplace_$i',
                    () => actions.run((r) => r.replaceQuestion(s.id, i)),
                    l10n.paperReplaced,
                  )
                : null,
          ),
      ],
    );
  }
}

/// Errors (block approval) and warnings (need acknowledgement) look different.
class _IssueGroup extends StatelessWidget {
  const _IssueGroup({
    required this.title,
    required this.hint,
    required this.tone,
    required this.icon,
    required this.issues,
  });
  final String title;
  final String hint;
  final AdminTone tone;
  final IconData icon;
  final List<ValidationIssue> issues;

  @override
  Widget build(BuildContext context) {
    final c = tone.color(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: c, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: c),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.labelBold.copyWith(color: c),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          _muted(context, hint),
          const SizedBox(height: 8),
          for (final e in issues)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Icon(Icons.circle, size: 6, color: c),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.message, style: AppTextStyles.bodySmall),
                        _muted(context, e.code),
                      ],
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

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.index,
    required this.q,
    required this.flagged,
    this.onReplace,
  });
  final int index;
  final PaperQuestion q;
  final bool flagged;
  final VoidCallback? onReplace;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final card = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AdminStatusBadge(
              'Q${index + 1}',
              flagged ? AdminTone.danger : AdminTone.info,
            ),
            AdminStatusBadge(q.section, AdminTone.neutral),
            AdminStatusBadge(q.difficulty, AdminTone.neutral),
            AdminStatusBadge('+${q.marks} / -${q.negative}', AdminTone.neutral),
            if (q.aiGenerated)
              AdminStatusBadge(
                l10n.paperAiTag,
                AdminTone.ai,
                icon: Icons.auto_awesome_rounded,
              ),
          ],
        ),
        const SizedBox(height: 4),
        _muted(context, q.topicName),
        const SizedBox(height: 8),
        Text(
          q.question,
          style: AppTextStyles.body.copyWith(color: scheme.onSurface),
        ),
        if (q.visual != null || q.visualBroken) ...[
          const SizedBox(height: 8),
          QuestionVisualRenderer(visual: q.visual, broken: q.visualBroken),
        ],
        const SizedBox(height: 8),
        for (final (i, o) in q.options.indexed)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 3),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: i == q.correctIndex
                  ? AppColors.success.withValues(alpha: 0.08)
                  : null,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: i == q.correctIndex
                    ? AppColors.success.withValues(alpha: 0.5)
                    : scheme.outlineVariant,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  i == q.correctIndex
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked,
                  size: 18,
                  color: i == q.correctIndex
                      ? AppColors.success
                      : scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(o, style: AppTextStyles.bodySmall)),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            l10n.paperExplanation(q.explanation),
            style: AppTextStyles.bodySmall,
          ),
        ),
        if (onReplace != null)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: Key('paperReplace_$index'),
              onPressed: onReplace,
              icon: const Icon(Icons.swap_horiz_rounded),
              label: Text(l10n.paperReplace),
            ),
          ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: flagged
          ? DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.error, width: 1.5),
              ),
              child: AdminCard(child: card),
            )
          : AdminCard(child: card),
    );
  }
}

// ── Job monitoring ─────────────────────────────────────────────────────────

class AdminPaperJobsScreen extends ConsumerStatefulWidget {
  const AdminPaperJobsScreen({super.key});

  @override
  ConsumerState<AdminPaperJobsScreen> createState() =>
      _AdminPaperJobsScreenState();
}

class _AdminPaperJobsScreenState extends ConsumerState<AdminPaperJobsScreen> {
  String? _status;
  String _text = '';
  String? _retrying;

  Future<void> _retry(PaperJob j) async {
    setState(() => _retrying = j.id);
    await _act(
      context,
      () => ref.read(paperActionsProvider).run((r) => r.retryJob(j.id)),
      done: context.l10n.paperQueued,
    );
    if (mounted) setState(() => _retrying = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AdminGate(
      title: l10n.paperJobsTitle,
      subtitle: l10n.paperJobsSub,
      permission: 'papers',
      actions: [
        IconButton(
          tooltip: l10n.refresh,
          icon: const Icon(Icons.refresh_rounded),
          onPressed: () => ref.read(paperRevisionProvider.notifier).bump(),
        ),
      ],
      builder: (context, _) {
        final stats = ref.watch(adminPaperStatsProvider).value;
        // Exam names for job scopes (same server config the automation page uses).
        final scopes = {
          for (final s
              in ref.watch(adminPaperConfigProvider).value?.scopes ??
                  const <PaperScope>[])
            s.scope: s,
        };
        String nameOf(PaperJob j) {
          final s = scopes[j.scope];
          return s == null ? j.scope : '${s.examName} · ${s.stage}';
        }

        return AdminPage(
          onRefresh: () async =>
              ref.read(paperRevisionProvider.notifier).bump(),
          children: [
            if (stats != null) ...[
              AdminStatGrid([
                (
                  icon: Icons.schedule_rounded,
                  tone: AdminTone.neutral,
                  value: '${stats.jobs['queued'] ?? 0}',
                  label: l10n.jobQueued,
                ),
                (
                  icon: Icons.sync_rounded,
                  tone: AdminTone.info,
                  value: '${stats.jobs['running'] ?? 0}',
                  label: l10n.jobRunning,
                ),
                (
                  icon: Icons.check_circle_outline_rounded,
                  tone: AdminTone.success,
                  value: '${stats.jobs['succeeded'] ?? 0}',
                  label: l10n.jobSucceeded,
                ),
                (
                  icon: Icons.error_outline_rounded,
                  tone: AdminTone.danger,
                  value: '${stats.jobs['failed'] ?? 0}',
                  label: l10n.jobFailed,
                ),
              ]),
              const SizedBox(height: 12),
            ],
            AdminSearchBar(
              fieldKey: const Key('jobSearch'),
              hint: l10n.jobSearchHint,
              onChanged: (v) => setState(() => _text = v),
            ),
            const SizedBox(height: 10),
            AdminFilterBar([
              for (final s in [
                null,
                'failed',
                'queued',
                'running',
                'succeeded',
              ])
                (
                  label: s == null
                      ? l10n.adminFilterAllStatus
                      : _jobStatusLabel(l10n, s),
                  selected: _status == s,
                  onTap: () => setState(() => _status = s),
                  key: Key('jobFilter_${s ?? 'all'}'),
                ),
            ]),
            const SizedBox(height: 12),
            ...ref
                .watch(adminPaperJobsProvider(_status))
                .when(
                  loading: () => [const AdminLoadingState()],
                  error: (e, _) => [
                    AdminErrorState(
                      message: adminErrorText(l10n, e),
                      onRetry: () =>
                          ref.invalidate(adminPaperJobsProvider(_status)),
                    ),
                  ],
                  data: (jobs) {
                    final t = _text.trim().toLowerCase();
                    final shown = [
                      for (final j in jobs)
                        if (t.isEmpty ||
                            nameOf(j).toLowerCase().contains(t) ||
                            j.scope.toLowerCase().contains(t))
                          j,
                    ];
                    if (shown.isEmpty) {
                      return [
                        AdminEmptyState(
                          icon: Icons.work_off_outlined,
                          title: l10n.jobNone,
                        ),
                      ];
                    }
                    return [
                      for (final j in shown)
                        _JobCard(
                          job: j,
                          name: nameOf(j),
                          retrying: _retrying == j.id,
                          onRetry: _retrying == null ? () => _retry(j) : null,
                        ),
                    ];
                  },
                ),
          ],
        );
      },
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({
    required this.job,
    required this.name,
    required this.retrying,
    required this.onRetry,
  });
  final PaperJob job;
  final String name;
  final bool retrying;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final j = job;
    final scheme = Theme.of(context).colorScheme;
    final tone = _jobTone(j.status);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AdminCard(
        key: Key('job_${j.id}'),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (_) => _JobDetailSheet(job: j, name: name),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AdminIconTile(
                  switch (j.status) {
                    'running' => Icons.sync_rounded,
                    'succeeded' => Icons.check_circle_outline_rounded,
                    'failed' => Icons.error_outline_rounded,
                    _ => Icons.schedule_rounded,
                  },
                  tone.color(context),
                  size: 38,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelBold.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      _muted(context, _lang(l10n, j.language)),
                    ],
                  ),
                ),
                AdminStatusBadge(_jobStatusLabel(l10n, j.status), tone),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                AdminStatusBadge(
                  l10n.jobProgress(j.produced, j.requested),
                  AdminTone.neutral,
                ),
                AdminStatusBadge(
                  l10n.jobTrigger(_triggerLabel(l10n, j.trigger)),
                  AdminTone.neutral,
                ),
                if (j.aiQuestions > 0)
                  AdminStatusBadge(
                    l10n.paperAiQuestions(j.aiQuestions),
                    AdminTone.ai,
                  ),
                if (j.failedPapers > 0)
                  AdminStatusBadge(
                    l10n.jobFailedPapers(j.failedPapers),
                    AdminTone.danger,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            _muted(
              context,
              '${l10n.jobCreated}: ${adminDateTime(context, j.createdAt)}',
            ),
            _muted(
              context,
              '${l10n.jobUpdated}: ${adminDateTime(context, j.updatedAt)}',
            ),
            if (j.errorMessage != null) ...[
              const SizedBox(height: 8),
              _Note(
                '${j.errorCode}: ${j.errorMessage}',
                tone: AdminTone.danger,
                icon: Icons.error_outline_rounded,
              ),
            ],
            if (j.status == 'failed')
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: AdminActionButton(
                    key: Key('jobRetry_${j.id}'),
                    label: l10n.jobRetry,
                    icon: Icons.replay_rounded,
                    loading: retrying,
                    onPressed: onRetry,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String _triggerLabel(AppLocalizations l10n, String t) => switch (t) {
  'manual' => l10n.jobTriggerManual,
  'replenish' => l10n.jobTriggerReplenish,
  'retry' => l10n.jobTriggerRetry,
  _ => t,
};

class _JobDetailSheet extends StatelessWidget {
  const _JobDetailSheet({required this.job, required this.name});
  final PaperJob job;
  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final j = job;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Text(name, style: AppTextStyles.h3),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                AdminStatusBadge(
                  _jobStatusLabel(l10n, j.status),
                  _jobTone(j.status),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AdminDetailSection(
              title: l10n.jobDetail,
              icon: Icons.work_history_outlined,
              children: [
                AdminInfoRow(l10n.jobScope, j.scope),
                AdminInfoRow(l10n.paperLanguage, _lang(l10n, j.language)),
                AdminInfoRow(
                  l10n.jobPapers,
                  l10n.jobProgress(j.produced, j.requested),
                ),
                AdminInfoRow(l10n.jobAttempts, '${j.attempts}'),
                AdminInfoRow(
                  l10n.jobTriggerLabel,
                  _triggerLabel(l10n, j.trigger),
                ),
                AdminInfoRow(
                  l10n.jobCreated,
                  adminDateTime(context, j.createdAt),
                ),
                AdminInfoRow(
                  l10n.jobStarted,
                  adminDateTime(context, j.startedAt),
                ),
                AdminInfoRow(
                  l10n.jobFinished,
                  adminDateTime(context, j.finishedAt),
                ),
                if (j.retryOf != null)
                  AdminInfoRow(l10n.jobRetryOf, j.retryOf!),
              ],
            ),
            if (j.errorMessage != null)
              AdminDetailSection(
                title: l10n.jobFailureReason,
                icon: Icons.error_outline_rounded,
                tone: AdminTone.danger,
                children: [
                  Text(
                    j.errorCode ?? '',
                    style: AppTextStyles.labelBold.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(j.errorMessage!, style: AppTextStyles.bodySmall),
                ],
              ),
            AdminDetailSection(
              title: l10n.jobLog,
              icon: Icons.receipt_long_outlined,
              tone: AdminTone.neutral,
              children: j.log.isEmpty
                  ? [_muted(context, l10n.jobNoLog)]
                  : [
                      for (final e in j.log)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.msg, style: AppTextStyles.bodySmall),
                              if (e.at != null)
                                _muted(context, adminDateTime(context, e.at)),
                            ],
                          ),
                        ),
                    ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Automation + replenishment settings ────────────────────────────────────

class AdminPaperAutomationScreen extends ConsumerStatefulWidget {
  const AdminPaperAutomationScreen({super.key});

  @override
  ConsumerState<AdminPaperAutomationScreen> createState() =>
      _AdminPaperAutomationScreenState();
}

class _AdminPaperAutomationScreenState
    extends ConsumerState<AdminPaperAutomationScreen> {
  bool _savingGlobal = false;

  Future<void> _saveGlobal(Future<void> Function() f) async {
    setState(() => _savingGlobal = true);
    await _act(context, f);
    if (mounted) setState(() => _savingGlobal = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AdminGate(
      title: l10n.paperAutomationTitle,
      subtitle: l10n.paperAutomationSub,
      permission: 'papers',
      builder: (context, access) => ref
          .watch(adminPaperConfigProvider)
          .when(
            loading: () => const AdminPage(children: [AdminLoadingState()]),
            error: (e, _) => AdminErrorState(
              message: adminErrorText(l10n, e),
              onRetry: () => ref.invalidate(adminPaperConfigProvider),
            ),
            data: (c) {
              final superAdmin = access.isSuperAdmin;
              final autoOn = c.scopes.where((s) => s.config.autoPublish).length;
              return AdminPage(
                onRefresh: () async =>
                    ref.read(paperRevisionProvider.notifier).bump(),
                children: [
                  _Note(
                    l10n.paperAutomationHelp,
                    icon: Icons.verified_user_outlined,
                  ),
                  if (!superAdmin) ...[
                    const SizedBox(height: 8),
                    _Note(
                      l10n.paperAutomationAdminNote,
                      tone: AdminTone.warning,
                      icon: Icons.lock_outline_rounded,
                    ),
                  ],
                  const SizedBox(height: 16),
                  // B — AI generation budget.
                  AdminDetailSection(
                    title: l10n.paperAiBudgetTitle,
                    icon: Icons.auto_awesome_rounded,
                    tone: AdminTone.ai,
                    children: [
                      _BudgetBar(
                        used: c.aiQuestionsThisMonth,
                        budget: c.global.monthlyAiQuestionBudget,
                      ),
                      const SizedBox(height: 10),
                      if (superAdmin)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: AdminActionButton(
                            key: const Key('editBudget'),
                            label: l10n.paperEditBudget,
                            icon: Icons.edit_outlined,
                            onPressed: _savingGlobal
                                ? null
                                : () => _editBudget(
                                    context,
                                    c.global.monthlyAiQuestionBudget,
                                  ),
                          ),
                        )
                      else
                        _muted(context, l10n.paperSuperOnly),
                    ],
                  ),
                  // C — auto-publishing, global emergency stop.
                  AdminDetailSection(
                    title: l10n.paperAutoPublishTitle,
                    icon: Icons.publish_rounded,
                    tone: c.global.autoPublishDisabled
                        ? AdminTone.danger
                        : AdminTone.warning,
                    children: [
                      SwitchListTile(
                        key: const Key('globalAutoPublishDisabled'),
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          l10n.paperEmergencyStop,
                          style: AppTextStyles.labelBold,
                        ),
                        subtitle: Text(
                          superAdmin
                              ? l10n.paperEmergencyStopSub
                              : l10n.paperSuperOnly,
                        ),
                        value: c.global.autoPublishDisabled,
                        onChanged: superAdmin && !_savingGlobal
                            ? (v) async {
                                final ok = await showAdminConfirmation(
                                  context,
                                  title: l10n.paperEmergencyStop,
                                  message: v
                                      ? l10n.paperStopOnConfirm
                                      : l10n.paperStopOffConfirm,
                                  confirmLabel: l10n.adminConfirm,
                                  danger: !v,
                                );
                                if (!ok || !context.mounted) return;
                                await _saveGlobal(
                                  () => ref
                                      .read(paperActionsProvider)
                                      .run(
                                        (r) => r.saveGlobal(
                                          autoPublishDisabled: v,
                                        ),
                                      ),
                                );
                              }
                            : null,
                      ),
                      if (_savingGlobal) const LinearProgressIndicator(),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          c.global.autoPublishDisabled
                              ? AdminStatusBadge(
                                  l10n.paperStopActive,
                                  AdminTone.danger,
                                  icon: Icons.pan_tool_outlined,
                                )
                              : AdminStatusBadge(
                                  l10n.paperStopInactive,
                                  AdminTone.neutral,
                                ),
                          AdminStatusBadge(
                            l10n.paperAutoPublishStages(autoOn),
                            autoOn > 0 ? AdminTone.warning : AdminTone.success,
                          ),
                        ],
                      ),
                    ],
                  ),
                  // A + per-stage settings, D — save per stage.
                  AdminSectionHeader(l10n.paperStageSettings),
                  const SizedBox(height: 8),
                  if (c.scopes.isEmpty)
                    AdminEmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: l10n.paperNoStages,
                    )
                  else
                    for (final s in c.scopes)
                      _ScopeCard(
                        key: Key('scope_${s.scope}'),
                        scope: s,
                        superAdmin: superAdmin,
                      ),
                ],
              );
            },
          ),
    );
  }

  Future<void> _editBudget(BuildContext context, int current) async {
    final l10n = context.l10n;
    final c = TextEditingController(text: '$current');
    final v = await showDialog<int>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l10n.paperAiBudgetTitle),
        content: TextField(
          key: const Key('budgetField'),
          controller: c,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: l10n.paperAiBudgetLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('budgetSave'),
            onPressed: () => Navigator.pop(d, int.tryParse(c.text.trim())),
            child: Text(l10n.adminConfirm),
          ),
        ],
      ),
    );
    if (v == null || !context.mounted) return;
    await _saveGlobal(
      () => ref
          .read(paperActionsProvider)
          .run((r) => r.saveGlobal(monthlyAiQuestionBudget: v)),
    );
  }
}

class _ScopeCard extends ConsumerStatefulWidget {
  const _ScopeCard({super.key, required this.scope, required this.superAdmin});
  final PaperScope scope;
  final bool superAdmin;

  @override
  ConsumerState<_ScopeCard> createState() => _ScopeCardState();
}

class _ScopeCardState extends ConsumerState<_ScopeCard> {
  late ScopeConfig _c = widget.scope.config;
  bool _dirty = false;
  bool _saving = false;

  @override
  void didUpdateWidget(_ScopeCard old) {
    super.didUpdateWidget(old);
    if (!_dirty) _c = widget.scope.config;
  }

  void _edit(ScopeConfig c) => setState(() {
    _c = c;
    _dirty = true;
  });

  Widget _stepper(
    String label,
    int value,
    int min,
    int max,
    ValueChanged<int> f,
    String key,
  ) => Row(
    children: [
      Expanded(child: Text(label, style: AppTextStyles.bodySmall)),
      IconButton(
        tooltip: context.l10n.paperFewer,
        onPressed: value > min ? () => f(value - 1) : null,
        icon: const Icon(Icons.remove_circle_outline),
      ),
      SizedBox(
        width: 28,
        child: Text(
          '$value',
          key: Key(key),
          textAlign: TextAlign.center,
          style: AppTextStyles.labelBold,
        ),
      ),
      IconButton(
        tooltip: context.l10n.paperMore,
        onPressed: value < max ? () => f(value + 1) : null,
        icon: const Icon(Icons.add_circle_outline),
      ),
    ],
  );

  Widget _group(String title, List<Widget> children) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title.toUpperCase(),
          style: AppTextStyles.caption.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: AppFontWeights.semiBold,
            letterSpacing: 0.6,
          ),
        ),
        ...children,
      ],
    ),
  );

  Future<void> _save() async {
    final s = widget.scope;
    setState(() => _saving = true);
    final ok = await _act(
      context,
      () => ref
          .read(paperActionsProvider)
          .run(
            (r) => r.saveScope(
              s.patternId,
              s.language,
              _c,
              includeAutoPublish:
                  widget.superAdmin && _c.autoPublish != s.config.autoPublish,
            ),
          ),
    );
    if (mounted) {
      setState(() {
        _saving = false;
        if (ok) _dirty = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = widget.scope;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AdminCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AdminIconTile(
                  Icons.inventory_2_outlined,
                  (s.patternAvailable ? AdminTone.info : AdminTone.neutral)
                      .color(context),
                  size: 36,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.examName,
                        style: AppTextStyles.labelBold.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      _muted(
                        context,
                        '${s.stage} · ${_lang(l10n, s.language)}',
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                AdminStatusBadge(
                  '${l10n.paperStatusPublished}: ${s.count(PaperStatus.published)}',
                  AdminTone.success,
                ),
                AdminStatusBadge(
                  '${l10n.paperInReview}: ${s.count(PaperStatus.pendingReview) + s.count(PaperStatus.approved)}',
                  AdminTone.warning,
                ),
                AdminStatusBadge(
                  '${l10n.paperStatusFailed}: ${s.count(PaperStatus.failed)}',
                  AdminTone.danger,
                ),
                if (s.activeJobStatus != null)
                  AdminStatusBadge(
                    l10n.paperActiveJob(
                      _jobStatusLabel(l10n, s.activeJobStatus!),
                    ),
                    _jobTone(s.activeJobStatus!),
                  ),
              ],
            ),
            if (!s.patternAvailable) ...[
              const SizedBox(height: 10),
              _Note(
                l10n.adminReasonNotVerified,
                tone: AdminTone.danger,
                icon: Icons.lock_outline_rounded,
              ),
            ] else ...[
              _group(l10n.paperReplenishGroup, [
                SwitchListTile(
                  key: Key('replenish_${s.scope}'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.paperReplenish),
                  subtitle: Text(l10n.paperReplenishSub),
                  value: _c.replenishEnabled,
                  onChanged: (v) => _edit(_c.copyWith(replenishEnabled: v)),
                ),
                _stepper(
                  l10n.paperTarget,
                  _c.targetInventory,
                  1,
                  100,
                  (v) => _edit(
                    _c.copyWith(
                      targetInventory: v,
                      minInventory: _c.minInventory > v ? v : null,
                    ),
                  ),
                  'target_${s.scope}',
                ),
                _stepper(
                  l10n.paperMinimum,
                  _c.minInventory,
                  0,
                  _c.targetInventory,
                  (v) => _edit(_c.copyWith(minInventory: v)),
                  'min_${s.scope}',
                ),
                _stepper(
                  l10n.paperBatch,
                  _c.batchSize,
                  1,
                  10,
                  (v) => _edit(_c.copyWith(batchSize: v)),
                  'batch_${s.scope}',
                ),
              ]),
              _group(l10n.paperAiGroup, [
                SwitchListTile(
                  key: Key('allowAi_${s.scope}'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.paperAllowAi),
                  subtitle: Text(l10n.paperAllowAiSub),
                  value: _c.allowAiTopUp,
                  onChanged: (v) => _edit(_c.copyWith(allowAiTopUp: v)),
                ),
              ]),
              _group(l10n.paperAutoPublishTitle, [
                SwitchListTile(
                  key: Key('autopublish_${s.scope}'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.paperAutoPublish),
                  subtitle: Text(
                    widget.superAdmin
                        ? l10n.paperAutoPublishSub
                        : l10n.paperSuperOnly,
                  ),
                  value: _c.autoPublish,
                  onChanged: widget.superAdmin
                      ? (v) async {
                          if (v) {
                            final ok = await showAdminConfirmation(
                              context,
                              title: l10n.paperAutoPublish,
                              message: l10n.paperAutoPublishWarning,
                              confirmLabel: l10n.paperAutoPublishEnable,
                              danger: true,
                              confirmKey: const Key('autopublishConfirm'),
                            );
                            if (!ok) return;
                          }
                          _edit(_c.copyWith(autoPublish: v));
                        }
                      : null,
                ),
                if (_c.autoPublish)
                  _Note(
                    l10n.paperAutoPublishOnNote,
                    tone: AdminTone.warning,
                    icon: Icons.warning_amber_rounded,
                  ),
              ]),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _dirty
                        ? _muted(context, l10n.paperUnsaved)
                        : const SizedBox.shrink(),
                  ),
                  FilledButton.icon(
                    key: Key('saveScope_${s.scope}'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    onPressed: _dirty && !_saving ? _save : null,
                    icon: _saving
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined, size: 18),
                    label: Text(l10n.paperSave),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
