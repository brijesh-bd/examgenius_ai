import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_text.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../admin/presentation/widgets/admin_ui.dart';
import '../../domain/audit_models.dart';
import '../providers/audit_providers.dart';

/// Admin Syllabus Audit: every exam × subject tree with counts, statuses and
/// issue totals. Admin-only (server-enforced); never part of the student syllabus.
class SyllabusAuditScreen extends ConsumerStatefulWidget {
  const SyllabusAuditScreen({super.key});

  @override
  ConsumerState<SyllabusAuditScreen> createState() =>
      _SyllabusAuditScreenState();
}

class _SyllabusAuditScreenState extends ConsumerState<SyllabusAuditScreen> {
  String? _category;
  String? _exam;
  bool _issuesOnly = false;
  String _text = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final rows = ref.watch(auditOverviewProvider);
    return Scaffold(
      appBar: adminAppBar(
        context,
        title: l10n.auditTitle,
        subtitle: l10n.auditEntrySub,
      ),
      body: rows.when(
        loading: () => const AdminPage(children: [AdminLoadingState()]),
        error: (e, _) => AdminErrorState(
          message: apiErrorText(l10n, e),
          onRetry: () => ref.invalidate(auditOverviewProvider),
        ),
        data: (all) {
          final cats = [
            ...{for (final r in all) r.categoryId},
          ];
          final exams = [
            ...{
              for (final r in all)
                if (_category == null || r.categoryId == _category) r.examName,
            },
          ]..sort();
          final t = _text.trim().toLowerCase();
          final shown = all
              .where((r) => _category == null || r.categoryId == _category)
              .where((r) => _exam == null || r.examName == _exam)
              .where((r) => !_issuesOnly || r.issues.total > 0)
              .where(
                (r) =>
                    t.isEmpty ||
                    r.examName.toLowerCase().contains(t) ||
                    r.subject(lang).toLowerCase().contains(t) ||
                    r.subjectEn.toLowerCase().contains(t),
              )
              .toList();
          int sum(Map<String, int> Function(AuditRow) m, String k) =>
              all.fold(0, (a, r) => a + (m(r)[k] ?? 0));
          final issues = all.fold(0, (a, r) => a + r.issues.total);
          return AdminPage(
            onRefresh: () async {
              ref.invalidate(auditOverviewProvider);
              await ref
                  .read(auditOverviewProvider.future)
                  .catchError((_) => <AuditRow>[]);
            },
            children: [
              AdminStatGrid([
                (
                  icon: Icons.account_tree_outlined,
                  tone: AdminTone.info,
                  value: '${all.length}',
                  label: l10n.auditSubjectTrees,
                ),
                (
                  icon: Icons.school_outlined,
                  tone: AdminTone.ai,
                  value: '${{for (final r in all) r.examId}.length}',
                  label: l10n.auditExams,
                ),
                (
                  icon: Icons.menu_book_outlined,
                  tone: AdminTone.success,
                  value: '${sum((r) => r.counts, 'chapters')}',
                  label: l10n.auditChaptersTotal,
                ),
                (
                  icon: Icons.report_problem_outlined,
                  tone: issues > 0 ? AdminTone.danger : AdminTone.success,
                  value: '$issues',
                  label: l10n.auditIssuesTotal,
                ),
                (
                  icon: Icons.verified_outlined,
                  tone: AdminTone.success,
                  value: '${sum((r) => r.status, 'official')}',
                  label: l10n.auditOfficialChapters,
                ),
                (
                  icon: Icons.help_outline_rounded,
                  tone: AdminTone.warning,
                  value:
                      '${sum((r) => r.status, 'unverified') + sum((r) => r.status, 'draft')}',
                  label: l10n.auditUnverifiedChapters,
                ),
              ]),
              const SizedBox(height: 12),
              AdminSearchBar(
                fieldKey: const Key('auditSearch'),
                hint: l10n.auditSearchHint,
                onChanged: (v) => setState(() => _text = v),
              ),
              const SizedBox(height: 10),
              AdminFilterBar([
                (
                  label: l10n.auditAll,
                  selected: _category == null,
                  onTap: () => setState(() {
                    _category = null;
                    _exam = null;
                  }),
                  key: const Key('auditCat_all'),
                ),
                for (final c in cats)
                  (
                    label: c.toUpperCase(),
                    selected: _category == c,
                    onTap: () => setState(() {
                      _category = c;
                      _exam = null;
                    }),
                    key: Key('auditCat_$c'),
                  ),
              ]),
              if (exams.length > 1) ...[
                const SizedBox(height: 6),
                AdminFilterBar([
                  (
                    label: l10n.paperAllExams,
                    selected: _exam == null,
                    onTap: () => setState(() => _exam = null),
                    key: const Key('auditExam_all'),
                  ),
                  for (final e in exams)
                    (
                      label: e,
                      selected: _exam == e,
                      onTap: () => setState(() => _exam = e),
                      key: Key('auditExam_$e'),
                    ),
                ]),
              ],
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: FilterChip(
                  key: const Key('auditIssuesOnly'),
                  avatar: const Icon(Icons.report_problem_outlined, size: 16),
                  label: Text(l10n.auditIssuesOnly),
                  selected: _issuesOnly,
                  onSelected: (v) => setState(() => _issuesOnly = v),
                ),
              ),
              const SizedBox(height: 12),
              if (shown.isEmpty)
                AdminEmptyState(
                  icon: Icons.verified_rounded,
                  title: l10n.auditNothing,
                )
              else
                for (final r in shown) _AuditRowCard(r),
            ],
          );
        },
      ),
    );
  }
}

List<Widget> _statusBadges(AppLocalizations l10n, Map<String, int> s) => [
  if ((s['official'] ?? 0) > 0)
    AdminStatusBadge(
      '${l10n.statusOfficial} ${s['official']}',
      AdminTone.success,
    ),
  if ((s['supplementary'] ?? 0) > 0)
    AdminStatusBadge(
      '${l10n.statusSupplementary} ${s['supplementary']}',
      AdminTone.info,
    ),
  if ((s['unverified'] ?? 0) > 0)
    AdminStatusBadge(
      '${l10n.statusUnverified} ${s['unverified']}',
      AdminTone.warning,
    ),
  if ((s['draft'] ?? 0) > 0)
    AdminStatusBadge('${l10n.statusDraft} ${s['draft']}', AdminTone.neutral),
];

AdminTone _chapterTone(String status) => switch (status) {
  'official' => AdminTone.success,
  'supplementary' => AdminTone.info,
  'unverified' => AdminTone.warning,
  _ => AdminTone.neutral,
};

String _chapterStatus(AppLocalizations l10n, String status) => switch (status) {
  'official' => l10n.statusOfficial,
  'supplementary' => l10n.statusSupplementary,
  'unverified' => l10n.statusUnverified,
  'draft' => l10n.statusDraft,
  _ => status,
};

class _AuditRowCard extends StatelessWidget {
  const _AuditRowCard(this.r);
  final AuditRow r;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final scheme = Theme.of(context).colorScheme;
    final n = r.issues.total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AdminCard(
        key: Key('audit_${r.examId}_${r.subjectId}'),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => AuditDetailScreen(row: r)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AdminIconTile(
                  Icons.account_tree_rounded,
                  (n == 0 ? AdminTone.success : AdminTone.warning).color(
                    context,
                  ),
                  size: 38,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${r.examName} · ${r.subject(lang)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelBold.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                n == 0
                    ? AdminStatusBadge(
                        l10n.auditClean,
                        AdminTone.success,
                        icon: Icons.check_circle_outline_rounded,
                      )
                    : AdminStatusBadge(
                        l10n.auditIssueCount(n),
                        AdminTone.danger,
                        icon: Icons.report_problem_outlined,
                      ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.auditCounts(
                r.counts['chapters'] ?? 0,
                r.counts['topics'] ?? 0,
                r.counts['leaves'] ?? 0,
              ),
              style: AppTextStyles.bodySmall.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _statusBadges(l10n, r.status),
            ),
          ],
        ),
      ),
    );
  }
}

String _sectionTitle(AppLocalizations l10n, String key) => switch (key) {
  'missingChapters' => l10n.auditMissingChapters,
  'chaptersWithoutTopics' => l10n.auditChaptersWithoutTopics,
  'topicsWithoutSubtopics' => l10n.auditTopicsWithoutSubtopics,
  'titleProblems' => l10n.auditTitleProblems,
  'duplicates' => l10n.auditDuplicates,
  'repeatsParentTitle' => l10n.auditRepeatsParent,
  'retired' => l10n.auditRetired,
  'superseded' => l10n.auditSuperseded,
  _ => key,
};

class AuditDetailScreen extends ConsumerWidget {
  const AuditDetailScreen({super.key, required this.row});
  final AuditRow row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final key = (row.examId, row.subjectId);
    final detail = ref.watch(auditDetailProvider(key));
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: adminAppBar(
        context,
        title: row.subject(lang),
        subtitle: row.examName,
      ),
      body: detail.when(
        loading: () => const AdminPage(children: [AdminLoadingState()]),
        error: (e, _) => AdminErrorState(
          message: apiErrorText(l10n, e),
          onRetry: () => ref.invalidate(auditDetailProvider(key)),
        ),
        data: (d) => AdminPage(
          onRefresh: () async {
            ref.invalidate(auditDetailProvider(key));
            await ref
                .read(auditDetailProvider(key).future)
                .catchError((_) => d);
          },
          children: [
            AdminStatGrid([
              (
                icon: Icons.menu_book_outlined,
                tone: AdminTone.info,
                value: '${d.counts['chapters'] ?? 0}',
                label: l10n.auditChaptersLabel,
              ),
              (
                icon: Icons.topic_outlined,
                tone: AdminTone.ai,
                value: '${d.counts['topics'] ?? 0}',
                label: l10n.auditTopicsLabel,
              ),
              (
                icon: Icons.segment_rounded,
                tone: AdminTone.success,
                value: '${d.counts['leaves'] ?? 0}',
                label: l10n.auditUnitsLabel,
              ),
              (
                icon: Icons.report_problem_outlined,
                tone: row.issues.total > 0
                    ? AdminTone.danger
                    : AdminTone.success,
                value: '${row.issues.total}',
                label: l10n.auditIssuesTotal,
              ),
            ]),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _statusBadges(l10n, d.status),
            ),
            const SizedBox(height: 12),
            if (d.problems.isNotEmpty)
              AdminDetailSection(
                title: l10n.auditProblems,
                icon: Icons.warning_amber_rounded,
                tone: AdminTone.danger,
                children: [
                  for (final p in d.problems)
                    Text('• $p', style: AppTextStyles.bodySmall),
                ],
              ),
            AdminDetailSection(
              title: l10n.auditChapters,
              icon: Icons.menu_book_rounded,
              children: d.chapters.isEmpty
                  ? [Text(l10n.auditNone, style: AppTextStyles.bodySmall)]
                  : [
                      for (final (i, c) in d.chapters.indexed) ...[
                        if (i > 0) const Divider(height: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    c.node.title(lang),
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: scheme.onSurface,
                                      fontWeight: AppFontWeights.semiBold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                AdminStatusBadge(
                                  _chapterStatus(l10n, c.status),
                                  _chapterTone(c.status),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              [
                                c.node.nodeId,
                                l10n.auditChapterCounts(c.topics, c.leaves),
                                if (c.sources.isNotEmpty) c.sources.join(', '),
                                if (c.supersededBy != null)
                                  '→ ${c.supersededBy}',
                              ].join(' · '),
                              style: AppTextStyles.caption.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
            ),
            AdminDetailSection(
              title: l10n.auditIssueSections,
              icon: Icons.rule_rounded,
              tone: AdminTone.warning,
              children: [
                for (final k in AuditDetail.sectionKeys)
                  Theme(
                    data: Theme.of(context)
                        .copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      key: ValueKey('section_$k'),
                      tilePadding: EdgeInsets.zero,
                      title: Text(
                        _sectionTitle(l10n, k),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      trailing: AdminStatusBadge(
                        '${d.sections[k]?.length ?? 0}',
                        (d.sections[k]?.isEmpty ?? true)
                            ? AdminTone.success
                            : AdminTone.warning,
                      ),
                      children: [
                        if ((d.sections[k] ?? const []).isEmpty)
                          ListTile(dense: true, title: Text(l10n.auditNone)),
                        for (final n in d.sections[k] ?? const <AuditNode>[])
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(n.title(lang)),
                            subtitle: Text(
                              [n.nodeId, ?n.extra].join('\n'),
                              style: AppTextStyles.caption,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
            AdminDetailSection(
              title: l10n.auditSources,
              icon: Icons.link_rounded,
              tone: AdminTone.neutral,
              children: d.sources.isEmpty
                  ? [Text(l10n.adminNoSources, style: AppTextStyles.bodySmall)]
                  : [
                      for (final s in d.sources)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                s.official
                                    ? Icons.verified_rounded
                                    : Icons.menu_book_outlined,
                                size: 20,
                                color:
                                    (s.official
                                            ? AdminTone.success
                                            : AdminTone.neutral)
                                        .color(context),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.title ?? s.id,
                                      style: AppTextStyles.bodySmall.copyWith(
                                        fontWeight: AppFontWeights.semiBold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: [
                                        AdminStatusBadge(
                                          s.official
                                              ? l10n.auditOfficialSource
                                              : l10n.auditSecondarySource,
                                          s.official
                                              ? AdminTone.success
                                              : AdminTone.neutral,
                                        ),
                                        if (!s.known)
                                          AdminStatusBadge(
                                            l10n.auditUnknownSource,
                                            AdminTone.danger,
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      [s.id, ?s.url].join('\n'),
                                      style: AppTextStyles.caption,
                                    ),
                                  ],
                                ),
                              ),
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
