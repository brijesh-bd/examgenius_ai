import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/admin_models.dart';
import '../providers/admin_providers.dart';
import '../widgets/admin_ui.dart';
import 'admin_screens.dart';

// ── Exam patterns (read-only) ───────────────────────────────────────────────

String? patternReason(AppLocalizations l10n, String? code) => switch (code) {
  null => null,
  'NOT_VERIFIED' => l10n.adminReasonNotVerified,
  'MARKING_NOT_VERIFIED' => l10n.adminReasonMarking,
  'NO_SECTIONS' => l10n.adminReasonNoSections,
  'UNMAPPED_SECTION' => l10n.adminReasonUnmapped,
  'NO_PATTERN' => l10n.adminReasonNoPattern,
  final other => other,
};

String _num(num? n) =>
    n == null ? '—' : (n == n.roundToDouble() ? '${n.toInt()}' : '$n');

enum _PatternFilter { all, ready, pending, unverified }

class AdminPatternsScreen extends ConsumerStatefulWidget {
  const AdminPatternsScreen({super.key});

  @override
  ConsumerState<AdminPatternsScreen> createState() =>
      _AdminPatternsScreenState();
}

class _AdminPatternsScreenState extends ConsumerState<AdminPatternsScreen> {
  String _text = '';
  String? _category;
  _PatternFilter _status = _PatternFilter.all;

  bool _match(PatternStatusRow r) {
    final t = _text.trim().toLowerCase();
    return (t.isEmpty ||
            r.examName.toLowerCase().contains(t) ||
            (r.stage ?? '').toLowerCase().contains(t)) &&
        (_category == null || r.categoryId == _category) &&
        switch (_status) {
          _PatternFilter.all => true,
          _PatternFilter.ready => r.available,
          _PatternFilter.pending => !r.available,
          _PatternFilter.unverified => !r.verified,
        };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AdminGate(
      title: l10n.adminPatternsTitle,
      subtitle: l10n.adminPatternsSub,
      permission: 'patterns',
      builder: (context, _) => ref
          .watch(adminPatternsProvider)
          .when(
            loading: () => const AdminPage(children: [AdminLoadingState()]),
            error: (e, _) => AdminErrorState(
              message: adminErrorText(l10n, e),
              onRetry: () => ref.invalidate(adminPatternsProvider),
            ),
            data: (rows) {
              final categories = {
                for (final r in rows)
                  if (r.categoryId.isNotEmpty) r.categoryId,
              }.toList()..sort();
              final shown = rows.where(_match).toList();
              return AdminPage(
                onRefresh: () async {
                  ref.invalidate(adminPatternsProvider);
                  await ref
                      .read(adminPatternsProvider.future)
                      .catchError((_) => <PatternStatusRow>[]);
                },
                children: [
                  AdminStatGrid([
                    (
                      icon: Icons.layers_rounded,
                      tone: AdminTone.info,
                      value: '${rows.length}',
                      label: l10n.adminPatternStages,
                    ),
                    (
                      icon: Icons.verified_rounded,
                      tone: AdminTone.success,
                      value: '${rows.where((r) => r.verified).length}',
                      label: l10n.adminPatternVerified,
                    ),
                    (
                      icon: Icons.play_circle_outline_rounded,
                      tone: AdminTone.ai,
                      value: '${rows.where((r) => r.available).length}',
                      label: l10n.adminPatternReadyShort,
                    ),
                    (
                      icon: Icons.hourglass_top_rounded,
                      tone: AdminTone.warning,
                      value: '${rows.where((r) => !r.available).length}',
                      label: l10n.adminPatternPendingShort,
                    ),
                  ]),
                  const SizedBox(height: 12),
                  _ReadOnlyNote(l10n.adminPatternsHelp),
                  const SizedBox(height: 12),
                  AdminSearchBar(
                    fieldKey: const Key('patternSearch'),
                    hint: l10n.adminPatternSearchHint,
                    onChanged: (v) => setState(() => _text = v),
                  ),
                  const SizedBox(height: 10),
                  AdminFilterBar([
                    (
                      label: l10n.adminFilterAll,
                      selected: _category == null,
                      onTap: () => setState(() => _category = null),
                      key: const Key('patternCat_all'),
                    ),
                    for (final c in categories)
                      (
                        label: c.toUpperCase(),
                        selected: _category == c,
                        onTap: () => setState(() => _category = c),
                        key: Key('patternCat_$c'),
                      ),
                  ]),
                  const SizedBox(height: 6),
                  AdminFilterBar([
                    for (final (f, label) in [
                      (_PatternFilter.all, l10n.adminFilterAllStatus),
                      (_PatternFilter.ready, l10n.adminPatternReadyShort),
                      (_PatternFilter.pending, l10n.adminPatternPendingShort),
                      (_PatternFilter.unverified, l10n.adminPatternUnverified),
                    ])
                      (
                        label: label,
                        selected: _status == f,
                        onTap: () => setState(() => _status = f),
                        key: Key('patternStatus_${f.name}'),
                      ),
                  ]),
                  const SizedBox(height: 12),
                  if (shown.isEmpty)
                    AdminEmptyState(
                      icon: Icons.rule_folder_outlined,
                      title: l10n.adminNoPatterns,
                    )
                  else
                    for (final r in shown) _PatternCard(r),
                ],
              );
            },
          ),
    );
  }
}

class _ReadOnlyNote extends StatelessWidget {
  const _ReadOnlyNote(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = AdminTone.info.color(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: c),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: AppTextStyles.bodySmall)),
        ],
      ),
    );
  }
}

List<Widget> _patternBadges(AppLocalizations l10n, PatternStatusRow r) => [
  r.available
      ? AdminStatusBadge(
          l10n.adminPatternReadyShort,
          AdminTone.success,
          icon: Icons.check_circle_outline_rounded,
        )
      : AdminStatusBadge(
          l10n.adminPatternPendingShort,
          AdminTone.warning,
          icon: Icons.hourglass_top_rounded,
        ),
  r.verified
      ? AdminStatusBadge(
          l10n.adminPatternVerified,
          AdminTone.info,
          icon: Icons.verified_outlined,
        )
      : AdminStatusBadge(l10n.adminPatternUnverified, AdminTone.danger),
  if (r.version != null) AdminStatusBadge('v${r.version}', AdminTone.neutral),
];

class _PatternCard extends StatelessWidget {
  const _PatternCard(this.r);
  final PatternStatusRow r;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final reason = patternReason(l10n, r.unavailableReason);
    return Padding(
      key: Key('pattern_${r.examId}_${r.stage ?? ''}'),
      padding: const EdgeInsets.only(bottom: 10),
      child: AdminCard(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => AdminPatternDetailScreen(row: r),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AdminIconTile(
                  r.available
                      ? Icons.fact_check_rounded
                      : Icons.pending_actions_rounded,
                  (r.available ? AdminTone.success : AdminTone.warning).color(
                    context,
                  ),
                  size: 38,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.examName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelBold.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      if (r.stage != null)
                        Text(
                          r.stage!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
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
            Wrap(spacing: 6, runSpacing: 6, children: _patternBadges(l10n, r)),
            if (r.totalQuestions != null) ...[
              const SizedBox(height: 8),
              Text(
                l10n.adminPatternFigures(
                  r.totalQuestions!,
                  _num(r.totalMarks),
                  r.durationMinutes ?? 0,
                ),
                style: AppTextStyles.bodySmall.copyWith(
                  color: scheme.onSurface,
                ),
              ),
            ],
            const SizedBox(height: 4),
            Text(
              r.available ? l10n.adminPatternReady : l10n.adminPatternPending,
              style: AppTextStyles.caption.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (reason != null)
              Text(
                reason,
                style: AppTextStyles.caption.copyWith(
                  color: AdminTone.warning.color(context),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class AdminPatternDetailScreen extends StatelessWidget {
  const AdminPatternDetailScreen({super.key, required this.row});
  final PatternStatusRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = row;
    final scheme = Theme.of(context).colorScheme;
    final reason = patternReason(l10n, r.unavailableReason);
    final negatives = {
      for (final s in r.sections)
        if (s.negativePerQuestion != null) s.negativePerQuestion,
    };
    return AdminGate(
      title: [r.examName, ?r.stage].join(' — '),
      permission: 'patterns',
      builder: (context, _) => AdminPage(
        children: [
          AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _patternBadges(l10n, r),
                ),
                const SizedBox(height: 10),
                Text(
                  r.available
                      ? l10n.adminPatternReady
                      : l10n.adminPatternPending,
                  style: AppTextStyles.labelBold.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                if (reason != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    reason,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AdminTone.warning.color(context),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          AdminDetailSection(
            title: l10n.adminPatternSummary,
            icon: Icons.summarize_outlined,
            children: [
              AdminInfoRow(l10n.adminPatternQuestions, _num(r.totalQuestions)),
              AdminInfoRow(l10n.adminPatternMarks, _num(r.totalMarks)),
              AdminInfoRow(
                l10n.adminPatternDuration,
                r.durationMinutes == null
                    ? '—'
                    : l10n.adminMinutes(r.durationMinutes!),
              ),
              AdminInfoRow(
                l10n.adminPatternNegative,
                negatives.isEmpty
                    ? '—'
                    : negatives.length == 1
                    ? (negatives.first == 0
                          ? l10n.adminNoNegative
                          : '−${_num(negatives.first)}')
                    : l10n.adminNegativeBySection,
              ),
              AdminInfoRow(l10n.adminPatternSections, '${r.sections.length}'),
              AdminInfoRow(
                l10n.adminPatternVersion,
                r.version == null ? '—' : 'v${r.version}',
              ),
              AdminInfoRow(
                l10n.adminPatternVerification,
                r.verifiedOn == null
                    ? l10n.adminPatternUnverified
                    : l10n.adminVerifiedOn(r.verifiedOn!),
              ),
            ],
          ),
          AdminDetailSection(
            title: l10n.adminPatternStructure,
            icon: Icons.view_list_rounded,
            tone: AdminTone.ai,
            children: r.sections.isEmpty
                ? [
                    Text(
                      l10n.adminReasonNoSections,
                      style: AppTextStyles.bodySmall,
                    ),
                  ]
                : [
                    for (final (i, s) in r.sections.indexed) ...[
                      if (i > 0) const Divider(height: 16),
                      _SectionRow(s),
                    ],
                  ],
          ),
          AdminDetailSection(
            title: l10n.adminSources,
            icon: Icons.link_rounded,
            tone: AdminTone.neutral,
            children: r.sourceUrls.isEmpty
                ? [Text(l10n.adminNoSources, style: AppTextStyles.bodySmall)]
                : [
                    for (final u in r.sourceUrls)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: SelectableText(
                          u,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AdminTone.info.color(context),
                          ),
                        ),
                      ),
                  ],
          ),
          _ReadOnlyNote(l10n.adminPatternReadOnly),
        ],
      ),
    );
  }
}

class _SectionRow extends StatelessWidget {
  const _SectionRow(this.s);
  final PatternSection s;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.name,
          style: AppTextStyles.bodySmall.copyWith(
            color: scheme.onSurface,
            fontWeight: AppFontWeights.semiBold,
          ),
        ),
        if (s.subjectName != null && s.subjectName != s.name)
          Text(
            s.subjectName!,
            style: AppTextStyles.caption.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            AdminStatusBadge(
              l10n.adminQuestionsCount(s.questions ?? 0),
              AdminTone.info,
            ),
            AdminStatusBadge(
              l10n.adminMarksEach(_num(s.marksPerQuestion)),
              AdminTone.success,
            ),
            AdminStatusBadge(
              (s.negativePerQuestion ?? 0) == 0
                  ? l10n.adminNoNegative
                  : '−${_num(s.negativePerQuestion)}',
              (s.negativePerQuestion ?? 0) == 0
                  ? AdminTone.neutral
                  : AdminTone.danger,
            ),
            if (s.minutes != null)
              AdminStatusBadge(
                l10n.adminMinutes(s.minutes!),
                AdminTone.neutral,
              ),
          ],
        ),
      ],
    );
  }
}
