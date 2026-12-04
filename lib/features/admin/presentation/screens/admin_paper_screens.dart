import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/paper_models.dart';
import '../providers/admin_providers.dart';
import 'admin_screens.dart';

String paperStatusLabel(AppLocalizations l10n, PaperStatus s) => switch (s) {
  PaperStatus.failed => l10n.paperStatusFailed,
  PaperStatus.pendingReview => l10n.paperStatusPending,
  PaperStatus.approved => l10n.paperStatusApproved,
  PaperStatus.published => l10n.paperStatusPublished,
  PaperStatus.unpublished => l10n.paperStatusUnpublished,
  PaperStatus.rejected => l10n.paperStatusRejected,
};

Color paperStatusColor(ColorScheme cs, PaperStatus s) => switch (s) {
  PaperStatus.published => AppColors.success,
  PaperStatus.approved => cs.primary,
  PaperStatus.pendingReview => AppColors.accent,
  PaperStatus.failed || PaperStatus.rejected => cs.error,
  PaperStatus.unpublished => cs.onSurfaceVariant,
};

String _jobStatusLabel(AppLocalizations l10n, String s) => switch (s) {
  'queued' => l10n.jobQueued,
  'running' => l10n.jobRunning,
  'succeeded' => l10n.jobSucceeded,
  'failed' => l10n.jobFailed,
  _ => s,
};

Future<void> _act(
  BuildContext context,
  Future<void> Function() f, {
  String? done,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  try {
    await f();
    messenger.showSnackBar(SnackBar(content: Text(done ?? l10n.adminSaved)));
  } on Object catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(adminErrorText(l10n, e))));
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.status);
  final PaperStatus status;

  @override
  Widget build(BuildContext context) {
    final c = paperStatusColor(Theme.of(context).colorScheme, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        paperStatusLabel(context.l10n, status),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: c),
      ),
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AdminGate(
      title: l10n.paperBankTitle,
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
        return RefreshIndicator(
          onRefresh: () async =>
              ref.read(paperRevisionProvider.notifier).bump(),
          child: ResponsiveCenter(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const _StatsPanel(),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const Key('paperGenerate'),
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
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final s in [
                        PaperStatus.pendingReview,
                        PaperStatus.published,
                        PaperStatus.approved,
                        PaperStatus.failed,
                        PaperStatus.rejected,
                        PaperStatus.unpublished,
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            key: Key('paperFilter_${s.json}'),
                            label: Text(paperStatusLabel(l10n, s)),
                            selected: !_all && _status == s,
                            onSelected: (_) => setState(() {
                              _all = false;
                              _status = s;
                            }),
                          ),
                        ),
                      ChoiceChip(
                        label: Text(l10n.adminFilterAll),
                        selected: _all,
                        onSelected: (_) => setState(() => _all = true),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                list.when(
                  loading: () => const Skeleton(height: 160),
                  error: (e, _) => StateMessage(
                    icon: Icons.cloud_off_rounded,
                    title: adminErrorText(l10n, e),
                    actionLabel: l10n.retry,
                    onAction: () => ref.invalidate(adminPapersProvider(filter)),
                  ),
                  data: (page) => page.items.isEmpty
                      ? StateMessage(
                          icon: Icons.description_outlined,
                          title: l10n.paperNone,
                        )
                      : Column(
                          children: [for (final p in page.items) _PaperTile(p)],
                        ),
                ),
              ],
            ),
          ),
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
    return Card(
      child: ListTile(
        key: Key('paper_${p.id}'),
        title: Text(p.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _StatusChip(p.status),
              Text(p.language == 'hi' ? l10n.hindi : l10n.english),
              Text(l10n.paperVersion(p.version)),
              if (p.errorCount > 0)
                Text(
                  l10n.paperErrors(p.errorCount),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              if (p.warningCount > 0) Text(l10n.paperWarnings(p.warningCount)),
              if (p.aiQuestions > 0) Text(l10n.paperAiQuestions(p.aiQuestions)),
              if (p.autoPublished) Text(l10n.paperAutoPublished),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => context.push(
          AppRoutes.adminPaperPreview.replaceFirst(':paperId', p.id),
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
    final theme = Theme.of(context);
    return ref
        .watch(adminPaperStatsProvider)
        .when(
          loading: () => const Skeleton(height: 90),
          error: (_, _) => const SizedBox.shrink(),
          data: (s) {
            final tiles = [
              (l10n.paperStatusPublished, s.papers['published'] ?? 0),
              (l10n.paperStatusPending, s.papers['pending_review'] ?? 0),
              (l10n.paperStatusFailed, s.papers['failed'] ?? 0),
              (l10n.jobFailed, s.jobs['failed'] ?? 0),
            ];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    for (final t in tiles)
                      Expanded(
                        child: Card(
                          margin: const EdgeInsets.only(right: 6),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${t.$2}',
                                  style: theme.textTheme.titleLarge,
                                ),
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
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.paperAiBudget(s.aiQuestionsThisMonth, s.aiBudget),
                  style: theme.textTheme.bodySmall,
                ),
                if (s.topPapers.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SectionHeader(title: l10n.paperMostAttempted),
                  for (final u in s.topPapers.take(5))
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        u.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        l10n.paperUsageLine(
                          u.attempts,
                          u.completed,
                          u.averagePercent?.toStringAsFixed(1) ?? '—',
                        ),
                      ),
                    ),
                ],
              ],
            );
          },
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
          loading: () => const Skeleton(height: 120),
          error: (e, _) => Text(adminErrorText(l10n, e)),
          data: (c) {
            final ready = c.scopes.where((s) => s.patternAvailable).toList();
            final selected = ready.where((s) => s.scope == _scope).firstOrNull;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.paperGenerate,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.paperGenerateHelp,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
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
                          '${s.examName} · ${s.stage} · ${s.language == 'hi' ? l10n.hindi : l10n.english}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _scope = v),
                ),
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
                    Text('$_count'),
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
                  child: Text(l10n.paperQueue),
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AdminGate(
      title: l10n.paperPreviewTitle,
      permission: 'papers',
      builder: (context, _) => ref
          .watch(adminPaperProvider(paperId))
          .when(
            loading: () => const Padding(
              padding: EdgeInsets.all(16),
              child: Skeleton(height: 240),
            ),
            error: (e, _) => StateMessage(
              icon: Icons.cloud_off_rounded,
              title: adminErrorText(l10n, e),
              actionLabel: l10n.retry,
              onAction: () => ref.invalidate(adminPaperProvider(paperId)),
            ),
            data: (p) => _PaperBody(p),
          ),
    );
  }
}

class _PaperBody extends ConsumerWidget {
  const _PaperBody(this.p);
  final PaperDetail p;

  Future<String?> _reason(BuildContext context) {
    final c = TextEditingController();
    final l10n = context.l10n;
    return showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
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
            onPressed: () => Navigator.pop(d, c.text.trim()),
            child: Text(l10n.paperReject),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final s = p.summary;
    final actions = ref.read(paperActionsProvider);
    void go(Future<void> Function() f, [String? done]) =>
        _act(context, f, done: done);

    final buttons = <Widget>[
      if (s.status == PaperStatus.pendingReview)
        FilledButton(
          key: const Key('paperApprove'),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => go(
            () => actions.run((r) => r.review(s.id, approve: true)),
            l10n.paperStatusApproved,
          ),
          child: Text(l10n.paperApprove),
        ),
      if (s.status == PaperStatus.approved ||
          s.status == PaperStatus.unpublished)
        FilledButton(
          key: const Key('paperPublish'),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => go(
            () => actions.run((r) => r.publish(s.id)),
            l10n.paperStatusPublished,
          ),
          child: Text(l10n.paperPublish),
        ),
      if (s.status == PaperStatus.published)
        OutlinedButton(
          key: const Key('paperUnpublish'),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => go(
            () => actions.run((r) => r.unpublish(s.id)),
            l10n.paperStatusUnpublished,
          ),
          child: Text(l10n.paperUnpublish),
        ),
      if (s.status == PaperStatus.pendingReview ||
          s.status == PaperStatus.approved ||
          s.status == PaperStatus.failed)
        OutlinedButton(
          key: const Key('paperReject'),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () async {
            final why = await _reason(context);
            if (why == null || why.isEmpty || !context.mounted) return;
            go(
              () => actions.run(
                (r) => r.review(s.id, approve: false, comment: why),
              ),
              l10n.paperStatusRejected,
            );
          },
          child: Text(l10n.paperReject),
        ),
      if (!s.status.editable)
        OutlinedButton(
          key: const Key('paperNewVersion'),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => go(() async {
            final v = await actions.run((r) => r.newVersion(s.id));
            if (context.mounted) {
              context.pushReplacement(
                AppRoutes.adminPaperPreview.replaceFirst(
                  ':paperId',
                  v.summary.id,
                ),
              );
            }
          }, l10n.paperNewVersionDone),
          child: Text(l10n.paperNewVersion),
        ),
      TextButton(
        key: const Key('paperRevalidate'),
        onPressed: () => go(() => actions.run((r) => r.revalidate(s.id))),
        child: Text(l10n.paperRevalidate),
      ),
    ];

    return ResponsiveCenter(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(s.title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _StatusChip(s.status),
              Text(l10n.paperVersion(s.version)),
              Text(
                l10n.adminPatternFigures(
                  s.totalQuestions,
                  '${s.totalMarks ?? '-'}',
                  s.durationMinutes,
                ),
              ),
            ],
          ),
          if (s.reviewComment != null) ...[
            const SizedBox(height: 6),
            Text(l10n.paperReviewNote(s.reviewComment!)),
          ],
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: buttons),
          const SizedBox(height: 16),
          SectionHeader(title: l10n.paperValidation),
          if (p.errors.isEmpty && p.warnings.isEmpty)
            ListTile(
              leading: const Icon(
                Icons.check_circle_rounded,
                color: AppColors.success,
              ),
              title: Text(l10n.paperAllChecksPassed),
            ),
          for (final e in p.errors)
            ListTile(
              dense: true,
              leading: Icon(
                Icons.error_rounded,
                color: theme.colorScheme.error,
              ),
              title: Text(e.message),
              subtitle: Text(e.code),
            ),
          for (final w in p.warnings)
            ListTile(
              dense: true,
              leading: const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.accent,
              ),
              title: Text(w.message),
              subtitle: Text(w.code),
            ),
          const SizedBox(height: 16),
          SectionHeader(title: l10n.paperQuestions(p.questions.length)),
          for (final (i, q) in p.questions.indexed)
            _QuestionCard(
              index: i,
              q: q,
              flagged: p.errors.any((e) => e.index == i),
              onReplace: s.status.editable
                  ? () => go(
                      () => actions.run((r) => r.replaceQuestion(s.id, i)),
                      l10n.paperReplaced,
                    )
                  : null,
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
    final theme = Theme.of(context);
    return Card(
      shape: flagged
          ? RoundedRectangleBorder(
              side: BorderSide(color: theme.colorScheme.error),
              borderRadius: BorderRadius.circular(12),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                'Q${index + 1}',
                q.section,
                q.topicName,
                q.difficulty,
                '+${q.marks} / -${q.negative}',
                if (q.aiGenerated) l10n.paperAiTag,
              ].join(' · '),
              style: theme.textTheme.labelSmall,
            ),
            const SizedBox(height: 6),
            Text(q.question, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 6),
            for (final (i, o) in q.options.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      i == q.correctIndex
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked,
                      size: 18,
                      color: i == q.correctIndex ? AppColors.success : null,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(o)),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            Text(
              l10n.paperExplanation(q.explanation),
              style: theme.textTheme.bodySmall,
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
        ),
      ),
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final loc = MaterialLocalizations.of(context);
    return AdminGate(
      title: l10n.paperJobsTitle,
      permission: 'papers',
      actions: [
        IconButton(
          tooltip: l10n.retry,
          icon: const Icon(Icons.refresh_rounded),
          onPressed: () => ref.read(paperRevisionProvider.notifier).bump(),
        ),
      ],
      builder: (context, _) => ResponsiveCenter(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in [
                  null,
                  'failed',
                  'queued',
                  'running',
                  'succeeded',
                ])
                  ChoiceChip(
                    key: Key('jobFilter_${s ?? 'all'}'),
                    label: Text(
                      s == null
                          ? l10n.adminFilterAll
                          : _jobStatusLabel(l10n, s),
                    ),
                    selected: _status == s,
                    onSelected: (_) => setState(() => _status = s),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            ref
                .watch(adminPaperJobsProvider(_status))
                .when(
                  loading: () => const Skeleton(height: 160),
                  error: (e, _) => StateMessage(
                    icon: Icons.cloud_off_rounded,
                    title: adminErrorText(l10n, e),
                  ),
                  data: (jobs) => jobs.isEmpty
                      ? StateMessage(
                          icon: Icons.work_off_outlined,
                          title: l10n.jobNone,
                        )
                      : Column(
                          children: [
                            for (final j in jobs)
                              Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        j.scope,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        [
                                          _jobStatusLabel(l10n, j.status),
                                          l10n.jobProgress(
                                            j.produced,
                                            j.requested,
                                          ),
                                          l10n.jobTrigger(j.trigger),
                                          if (j.aiQuestions > 0)
                                            l10n.paperAiQuestions(
                                              j.aiQuestions,
                                            ),
                                          if (j.failedPapers > 0)
                                            l10n.jobFailedPapers(
                                              j.failedPapers,
                                            ),
                                          if (j.createdAt != null)
                                            loc.formatShortDate(j.createdAt!),
                                        ].join(' · '),
                                      ),
                                      if (j.errorMessage != null) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          '${j.errorCode}: ${j.errorMessage}',
                                          style: TextStyle(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .error,
                                          ),
                                        ),
                                      ],
                                      if (j.status == 'failed')
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: TextButton.icon(
                                            key: Key('jobRetry_${j.id}'),
                                            onPressed: () => _act(
                                              context,
                                              () => ref
                                                  .read(paperActionsProvider)
                                                  .run((r) => r.retryJob(j.id)),
                                              done: l10n.paperQueued,
                                            ),
                                            icon: const Icon(
                                              Icons.replay_rounded,
                                            ),
                                            label: Text(l10n.jobRetry),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),
          ],
        ),
      ),
    );
  }
}

// ── Automation + replenishment settings ────────────────────────────────────

class AdminPaperAutomationScreen extends ConsumerWidget {
  const AdminPaperAutomationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AdminGate(
      title: l10n.paperAutomationTitle,
      permission: 'papers',
      builder: (context, access) => ref
          .watch(adminPaperConfigProvider)
          .when(
            loading: () => const Padding(
              padding: EdgeInsets.all(16),
              child: Skeleton(height: 240),
            ),
            error: (e, _) => StateMessage(
              icon: Icons.cloud_off_rounded,
              title: adminErrorText(l10n, e),
              actionLabel: l10n.retry,
              onAction: () => ref.invalidate(adminPaperConfigProvider),
            ),
            data: (c) => ResponsiveCenter(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    l10n.paperAutomationHelp,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Column(
                      children: [
                        SwitchListTile(
                          key: const Key('globalAutoPublishDisabled'),
                          title: Text(l10n.paperEmergencyStop),
                          subtitle: Text(
                            access.isSuperAdmin
                                ? l10n.paperEmergencyStopSub
                                : l10n.paperSuperOnly,
                          ),
                          value: c.global.autoPublishDisabled,
                          onChanged: access.isSuperAdmin
                              ? (v) => _act(
                                  context,
                                  () => ref
                                      .read(paperActionsProvider)
                                      .run(
                                        (r) => r.saveGlobal(
                                          autoPublishDisabled: v,
                                        ),
                                      ),
                                )
                              : null,
                        ),
                        ListTile(
                          title: Text(l10n.paperAiBudgetTitle),
                          subtitle: Text(
                            l10n.paperAiBudget(
                              c.aiQuestionsThisMonth,
                              c.global.monthlyAiQuestionBudget,
                            ),
                          ),
                          trailing: access.isSuperAdmin
                              ? IconButton(
                                  tooltip: l10n.paperEditBudget,
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () => _editBudget(
                                    context,
                                    ref,
                                    c.global.monthlyAiQuestionBudget,
                                  ),
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final s in c.scopes)
                    _ScopeCard(
                      key: Key('scope_${s.scope}'),
                      scope: s,
                      superAdmin: access.isSuperAdmin,
                    ),
                ],
              ),
            ),
          ),
    );
  }

  Future<void> _editBudget(
    BuildContext context,
    WidgetRef ref,
    int current,
  ) async {
    final l10n = context.l10n;
    final c = TextEditingController(text: '$current');
    final v = await showDialog<int>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l10n.paperAiBudgetTitle),
        content: TextField(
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
            onPressed: () => Navigator.pop(d, int.tryParse(c.text.trim())),
            child: Text(l10n.adminConfirm),
          ),
        ],
      ),
    );
    if (v == null || !context.mounted) return;
    await _act(
      context,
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
      Expanded(child: Text(label)),
      IconButton(
        tooltip: context.l10n.paperFewer,
        onPressed: value > min ? () => f(value - 1) : null,
        icon: const Icon(Icons.remove_circle_outline),
      ),
      SizedBox(
        width: 28,
        child: Text('$value', key: Key(key), textAlign: TextAlign.center),
      ),
      IconButton(
        tooltip: context.l10n.paperMore,
        onPressed: value < max ? () => f(value + 1) : null,
        icon: const Icon(Icons.add_circle_outline),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = widget.scope;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${s.examName} · ${s.stage} · ${s.language == 'hi' ? l10n.hindi : l10n.english}',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              l10n.paperInventory(
                s.count(PaperStatus.published),
                s.count(PaperStatus.pendingReview) +
                    s.count(PaperStatus.approved),
                s.count(PaperStatus.failed),
              ),
              style: theme.textTheme.bodySmall,
            ),
            if (s.activeJobStatus != null)
              Text(
                l10n.paperActiveJob(_jobStatusLabel(l10n, s.activeJobStatus!)),
                style: theme.textTheme.bodySmall,
              ),
            if (!s.patternAvailable) ...[
              const SizedBox(height: 6),
              Text(
                l10n.adminReasonNotVerified,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ] else ...[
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
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.paperAllowAi),
                subtitle: Text(l10n.paperAllowAiSub),
                value: _c.allowAiTopUp,
                onChanged: (v) => _edit(_c.copyWith(allowAiTopUp: v)),
              ),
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
                    ? (v) => _edit(_c.copyWith(autoPublish: v))
                    : null,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  key: Key('saveScope_${s.scope}'),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                  onPressed: _dirty
                      ? () async {
                          await _act(
                            context,
                            () => ref
                                .read(paperActionsProvider)
                                .run(
                                  (r) => r.saveScope(
                                    s.patternId,
                                    s.language,
                                    _c,
                                    includeAutoPublish:
                                        widget.superAdmin &&
                                        _c.autoPublish != s.config.autoPublish,
                                  ),
                                ),
                          );
                          if (mounted) setState(() => _dirty = false);
                        }
                      : null,
                  child: Text(l10n.paperSave),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
