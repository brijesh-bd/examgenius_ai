import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_text.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../l10n/app_localizations.dart';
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
  bool _issuesOnly = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final rows = ref.watch(auditOverviewProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.auditTitle)),
      body: rows.when(
        loading: () => const ResponsiveCenter(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Skeleton(height: 72),
              SizedBox(height: 12),
              Skeleton(height: 72),
            ],
          ),
        ),
        error: (e, _) => StateMessage(
          icon: Icons.lock_outline_rounded,
          title: apiErrorText(l10n, e),
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(auditOverviewProvider),
        ),
        data: (all) {
          final cats = [
            ...{for (final r in all) r.categoryId},
          ];
          final shown = all
              .where((r) => _category == null || r.categoryId == _category)
              .where((r) => !_issuesOnly || r.issues.total > 0)
              .toList();
          return ResponsiveCenter(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    ChoiceChip(
                      label: Text(l10n.auditAll),
                      selected: _category == null,
                      onSelected: (_) => setState(() => _category = null),
                    ),
                    for (final c in cats)
                      ChoiceChip(
                        label: Text(c.toUpperCase()),
                        selected: _category == c,
                        onSelected: (_) => setState(() => _category = c),
                      ),
                    FilterChip(
                      label: Text(l10n.auditIssuesOnly),
                      selected: _issuesOnly,
                      onSelected: (v) => setState(() => _issuesOnly = v),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (shown.isEmpty)
                  StateMessage(
                    icon: Icons.verified_rounded,
                    title: l10n.auditNothing,
                  ),
                for (final r in shown)
                  Card(
                    child: ListTile(
                      title: Text('${r.examName} · ${r.subject(lang)}'),
                      subtitle: Text(
                        '${l10n.auditCounts(r.counts['chapters'] ?? 0, r.counts['topics'] ?? 0, r.counts['leaves'] ?? 0)}\n'
                        '${_statusLine(l10n, r.status)}',
                      ),
                      isThreeLine: true,
                      trailing: r.issues.total == 0
                          ? const Icon(Icons.check_circle_outline_rounded)
                          : Badge(
                              label: Text('${r.issues.total}'),
                              child: const Icon(Icons.report_problem_outlined),
                            ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => AuditDetailScreen(row: r),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

String _statusLine(AppLocalizations l10n, Map<String, int> s) =>
    '${l10n.statusOfficial} ${s['official'] ?? 0} · '
    '${l10n.statusSupplementary} ${s['supplementary'] ?? 0} · '
    '${l10n.statusUnverified} ${s['unverified'] ?? 0} · '
    '${l10n.statusDraft} ${s['draft'] ?? 0}';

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
    return Scaffold(
      appBar: AppBar(title: Text('${row.examName} · ${row.subject(lang)}')),
      body: detail.when(
        loading: () => const ResponsiveCenter(
          padding: EdgeInsets.all(16),
          child: Skeleton(height: 200),
        ),
        error: (e, _) => StateMessage(
          icon: Icons.cloud_off_rounded,
          title: apiErrorText(l10n, e),
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(auditDetailProvider(key)),
        ),
        data: (d) => ResponsiveCenter(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.auditCounts(
                  d.counts['chapters'] ?? 0,
                  d.counts['topics'] ?? 0,
                  d.counts['leaves'] ?? 0,
                ),
                style: AppTextStyles.labelBold,
              ),
              const SizedBox(height: 4),
              Text(_statusLine(l10n, d.status), style: AppTextStyles.bodySmall),
              if (d.problems.isNotEmpty) ...[
                const SizedBox(height: 12),
                SectionHeader(title: l10n.auditProblems),
                for (final p in d.problems)
                  Text('• $p', style: AppTextStyles.bodySmall),
              ],
              const SizedBox(height: 12),
              SectionHeader(title: l10n.auditChapters),
              for (final c in d.chapters)
                Card(
                  child: ListTile(
                    title: Text(c.node.title(lang)),
                    subtitle: Text(
                      '${c.node.nodeId}\n${c.status} · ${l10n.auditChapterCounts(c.topics, c.leaves)}'
                      '${c.sources.isEmpty ? '' : ' · ${c.sources.join(', ')}'}'
                      '${c.supersededBy == null ? '' : ' · → ${c.supersededBy}'}',
                    ),
                    isThreeLine: true,
                  ),
                ),
              for (final k in AuditDetail.sectionKeys)
                ExpansionTile(
                  key: ValueKey('section_$k'),
                  tilePadding: EdgeInsets.zero,
                  title: Text(
                    '${_sectionTitle(l10n, k)} (${d.sections[k]?.length ?? 0})',
                  ),
                  children: [
                    if ((d.sections[k] ?? const []).isEmpty)
                      ListTile(title: Text(l10n.auditNone)),
                    for (final n in d.sections[k] ?? const <AuditNode>[])
                      ListTile(
                        dense: true,
                        title: Text(n.title(lang)),
                        subtitle: Text(
                          [n.nodeId, ?n.extra].join('\n'),
                          style: AppTextStyles.caption,
                        ),
                      ),
                  ],
                ),
              const SizedBox(height: 12),
              SectionHeader(title: l10n.auditSources),
              for (final s in d.sources)
                ListTile(
                  dense: true,
                  leading: Icon(
                    s.official
                        ? Icons.verified_rounded
                        : Icons.menu_book_outlined,
                  ),
                  title: Text(s.title ?? s.id),
                  subtitle: Text(
                    [
                      s.id,
                      if (!s.known) l10n.auditUnknownSource,
                      s.official
                          ? l10n.auditOfficialSource
                          : l10n.auditSecondarySource,
                      ?s.url,
                    ].join('\n'),
                    style: AppTextStyles.caption,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
