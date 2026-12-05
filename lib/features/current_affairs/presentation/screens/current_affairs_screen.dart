import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_error_text.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../dashboard/presentation/providers/dashboard_providers.dart';
import '../../../mock_test/presentation/widgets/mock_widgets.dart';
import '../../../practice_test/domain/practice_models.dart';
import '../../../quick_revision/domain/revision_models.dart';
import '../../../subscription/domain/subscription_models.dart';
import '../../../subscription/presentation/widgets/upgrade_sheet.dart';
import '../../domain/current_affairs_models.dart';
import '../providers/current_affairs_providers.dart';

/// Current Affairs: choose exam, period (month / weeks / several months /
/// custom range / archive), category and topic; read the verified records;
/// then generate Study Notes, Quick Revision, Practice or a Mock Test from
/// exactly that selection. Nothing here is invented: every item and every
/// generated fact comes from verified, source-attributed records.
class CurrentAffairsScreen extends ConsumerStatefulWidget {
  const CurrentAffairsScreen({super.key});

  @override
  ConsumerState<CurrentAffairsScreen> createState() =>
      _CurrentAffairsScreenState();
}

class _CurrentAffairsScreenState extends ConsumerState<CurrentAffairsScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.invalidate(caMonthsProvider);
    ref.invalidate(caSelectionProvider);
    final _ = await ref.refresh(caItemsProvider.future);
  }

  Future<void> _pickRange() async {
    final q = ref.read(caQueryProvider);
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year, now.month, now.day),
      initialDateRange: q.isRange
          ? DateTimeRange(start: q.from!, end: q.to!)
          : null,
    );
    if (picked == null || !mounted) return;
    if (picked.end.difference(picked.start).inDays + 1 > 366) {
      _snack(context.l10n.caRangeTooLong);
      return;
    }
    ref.read(caQueryProvider.notifier).setRange(picked.start, picked.end);
  }

  void _snack(String text) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(behavior: SnackBarBehavior.floating, content: Text(text)),
  );

  Future<void> _learn(CaLearnType type) async {
    final l10n = context.l10n;
    final r = await ref.read(caLearnProvider.notifier).run(type);
    if (!mounted) return;
    if (r == null) {
      final e = ref.read(caLearnProvider).error;
      if (e == null) return;
      final limit = PlanLimitHit.from(e);
      if (limit != null) {
        await showUpgradeSheet(context, limit);
      } else {
        _snack(caErrorText(l10n, e));
      }
      return;
    }
    if (r.reused) _snack(caReusedText(l10n, type));
    final router = GoRouter.maybeOf(context);
    if (router == null) return; // widget tests without a router
    switch (type) {
      case CaLearnType.notes:
        if (r.noteId != null) router.push(AppRoutes.noteViewFor(r.noteId!));
      case CaLearnType.revision:
        if (r.revision != null) {
          router.push(
            AppRoutes.revisionRead,
            extra: RevisionCopy.fromJson(r.revision!),
          );
        }
      case CaLearnType.practice:
      case CaLearnType.mock:
        if (r.session != null) {
          openMockTest(context, PracticeSession.fromJson(r.session!));
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final query = ref.watch(caQueryProvider);
    final notifier = ref.read(caQueryProvider.notifier);
    final months = ref.watch(caMonthsProvider);
    final cats = ref.watch(caCategoriesProvider).value ?? const [];
    final info = ref.watch(caSelectionProvider);
    final items = ref.watch(caItemsProvider);
    final learn = ref.watch(caLearnProvider);
    final lang = query.language;
    String monthName(CaMonth m) =>
        DateFormat.yMMM(lang).format(DateTime(m.year, m.month));
    String catName(String id) =>
        cats.where((c) => c.id == id).firstOrNull?.label(lang) ?? id;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.currentAffairs),
        actions: [
          IconButton(
            tooltip: l10n.caRefresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refresh,
          ),
          IconButton(
            tooltip: l10n.caArchive,
            icon: const Icon(Icons.inventory_2_outlined),
            onPressed: () => _openArchive(context, months.value, monthName),
          ),
          PopupMenuButton<String>(
            tooltip: l10n.caLanguage,
            icon: const Icon(Icons.translate_rounded),
            initialValue: lang,
            onSelected: notifier.setLanguage,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'en', child: Text('English')),
              PopupMenuItem(value: 'hi', child: Text('हिंदी')),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ResponsiveCenter(
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _ExamPicker(examId: query.examId)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  child: TextField(
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    onSubmitted: notifier.setSearch,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded),
                      hintText: l10n.caSearchHint,
                      isDense: true,
                      suffixIcon: query.q.isEmpty
                          ? null
                          : IconButton(
                              tooltip: l10n.caClearSearch,
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _search.clear();
                                notifier.setSearch('');
                              },
                            ),
                    ),
                  ),
                ),
              ),
              // Period: window (browse), one or several months, or a custom range.
              SliverToBoxAdapter(
                child: _ChipRow(
                  children: [
                    ChoiceChip(
                      label: Text(l10n.caLastSixMonths),
                      selected: !query.hasPeriod,
                      onSelected: (_) => notifier.setMonth(null),
                    ),
                    for (final m in months.value?.window ?? const <CaMonth>[])
                      FilterChip(
                        label: Text('${monthName(m)} · ${m.count}'),
                        selected: !query.isRange && query.months.contains(m),
                        onSelected: (_) => notifier.toggleMonth(m),
                      ),
                    for (final m in query.months.where(
                      (m) => !(months.value?.window.contains(m) ?? false),
                    ))
                      FilterChip(
                        label: Text(monthName(m)),
                        selected: !query.isRange,
                        onSelected: (_) => notifier.toggleMonth(m),
                      ),
                    ActionChip(
                      avatar: const Icon(Icons.date_range_rounded, size: 18),
                      label: Text(
                        query.isRange
                            ? '${DateFormat.yMMMd(lang).format(query.from!)} – ${DateFormat.yMMMd(lang).format(query.to!)}'
                            : l10n.caCustomRange,
                      ),
                      onPressed: _pickRange,
                    ),
                  ],
                ),
              ),
              if (query.month != null)
                SliverToBoxAdapter(
                  child: _ChipRow(
                    children: [
                      ChoiceChip(
                        label: Text(l10n.caWholeMonth),
                        selected: query.week == null,
                        onSelected: (_) => notifier.setWeek(null),
                      ),
                      for (var w = 1; w <= 5; w++)
                        ChoiceChip(
                          label: Text(l10n.caWeek(w)),
                          selected: query.week == w,
                          onSelected: (_) => notifier.setWeek(w),
                        ),
                    ],
                  ),
                ),
              if (cats.isNotEmpty)
                SliverToBoxAdapter(
                  child: _ChipRow(
                    children: [
                      FilterChip(
                        label: Text(l10n.caAllCategories),
                        selected: query.category == null,
                        onSelected: (_) => notifier.setCategory(null),
                      ),
                      for (final c in cats)
                        FilterChip(
                          label: Text(c.label(lang)),
                          selected: query.category == c.id,
                          onSelected: (s) =>
                              notifier.setCategory(s ? c.id : null),
                        ),
                    ],
                  ),
                ),
              // Topics that actually have verified records in this selection.
              if ((info.value?.topics ?? const []).isNotEmpty)
                SliverToBoxAdapter(
                  child: _ChipRow(
                    children: [
                      ChoiceChip(
                        label: Text(l10n.caAllTopics),
                        selected: query.topic == null,
                        onSelected: (_) => notifier.setTopic(null),
                      ),
                      for (final t in info.value!.topics)
                        ChoiceChip(
                          label: Text('${t.id} · ${t.count}'),
                          selected: query.topic == t.id,
                          onSelected: (s) => notifier.setTopic(s ? t.id : null),
                        ),
                    ],
                  ),
                ),
              SliverToBoxAdapter(
                child: _SelectionCard(
                  query: query,
                  total: info.value?.total,
                  loadingCount: info.isLoading,
                  monthName: monthName,
                  catName: catName,
                  learn: learn,
                  onLearn: _learn,
                  onClear: () {
                    _search.clear();
                    notifier.clear();
                  },
                ),
              ),
              ...items.when(
                loading: () => [
                  SliverList.list(
                    children: const [
                      Padding(
                        padding: EdgeInsets.all(16),
                        child: Skeleton(height: 120),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Skeleton(height: 120),
                      ),
                    ],
                  ),
                ],
                error: (e, _) => [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: StateMessage(
                      icon: Icons.cloud_off_rounded,
                      title: l10n.caLoadError,
                      body: apiErrorText(l10n, e),
                      actionLabel: l10n.retry,
                      onAction: () => ref.invalidate(caItemsProvider),
                    ),
                  ),
                ],
                data: (page) => page.items.isEmpty
                    ? [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: StateMessage(
                            icon: Icons.newspaper_rounded,
                            title: l10n.caEmptyTitle,
                            body: l10n.caEmptyBody,
                          ),
                        ),
                      ]
                    : [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          sliver: SliverList.separated(
                            itemCount: page.items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (_, i) => _CaCard(
                              item: page.items[i],
                              category: catName(page.items[i].category),
                            ),
                          ),
                        ),
                      ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openArchive(
    BuildContext context,
    CaMonths? months,
    String Function(CaMonth) monthName,
  ) {
    final l10n = context.l10n;
    final archive = months?.archive ?? const <CaMonth>[];
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: archive.isEmpty
            ? StateMessage(
                icon: Icons.inventory_2_outlined,
                title: l10n.caArchiveEmpty,
              )
            : ListView(
                shrinkWrap: true,
                children: [
                  SectionHeader(title: l10n.caArchive),
                  for (final m in archive)
                    ListTile(
                      leading: const Icon(Icons.calendar_month_rounded),
                      title: Text(monthName(m)),
                      trailing: Text('${m.count}'),
                      onTap: () {
                        ref.read(caQueryProvider.notifier).setMonth(m);
                        Navigator.of(sheet).pop();
                      },
                    ),
                ],
              ),
      ),
    );
  }
}

/// Localized text for Current Affairs learning errors (falls back to apiErrorText).
String caErrorText(AppLocalizations l10n, Object error) {
  if (error is ApiException) {
    switch (error.code) {
      case 'CA_NO_RECORDS':
        return l10n.caErrNoRecords;
      case 'CA_INSUFFICIENT_RECORDS':
        return l10n.caErrInsufficient;
      case 'CA_SELECTION_TOO_LARGE':
        return l10n.caErrTooLarge;
      case 'CA_NO_NEW_QUESTIONS':
        return l10n.caErrNoNewQuestions;
      case 'CA_GENERATING':
        return l10n.caErrGenerating;
      case 'PERIOD_REQUIRED':
        return l10n.caPeriodHint;
    }
  }
  return apiErrorText(l10n, error);
}

String caReusedText(AppLocalizations l10n, CaLearnType type) => switch (type) {
  CaLearnType.notes => l10n.caReusedNotes,
  CaLearnType.revision => l10n.caReusedRevision,
  _ => l10n.caReusedQuestions,
};

/// Exam for relevance (Railway / SSC / Banking) — defaults to the target exam.
class _ExamPicker extends ConsumerWidget {
  const _ExamPicker({required this.examId});
  final String? examId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(examCatalogProvider).value;
    if (catalog == null) return const SizedBox.shrink();
    final exams = [for (final c in catalog) ...c.exams];
    if (exams.isEmpty) return const SizedBox.shrink();
    final value = exams.any((e) => e.id == examId) ? examId : null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: DropdownButtonFormField<String>(
        key: const Key('caExamPicker'),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: context.l10n.caExam,
          isDense: true,
        ),
        items: [
          for (final e in exams)
            DropdownMenuItem(
              value: e.id,
              child: Text(e.name, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (id) {
          if (id != null) ref.read(caQueryProvider.notifier).setExam(id);
        },
      ),
    );
  }
}

/// Selection summary + record count + the four learning actions.
class _SelectionCard extends StatelessWidget {
  const _SelectionCard({
    required this.query,
    required this.total,
    required this.loadingCount,
    required this.monthName,
    required this.catName,
    required this.learn,
    required this.onLearn,
    required this.onClear,
  });
  final CaQuery query;
  final int? total;
  final bool loadingCount;
  final String Function(CaMonth) monthName;
  final String Function(String) catName;
  final CaLearnState learn;
  final ValueChanged<CaLearnType> onLearn;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final lang = query.language;
    final period = query.isRange
        ? '${DateFormat.yMMMd(lang).format(query.from!)} – ${DateFormat.yMMMd(lang).format(query.to!)}'
        : query.months.isEmpty
        ? l10n.caLastSixMonths
        : [
            query.months.map(monthName).join(', '),
            if (query.week != null) l10n.caWeek(query.week!),
          ].join(' · ');
    final summary = [
      period,
      query.category == null ? l10n.caAllCategories : catName(query.category!),
      ?query.topic,
      if (query.q.trim().isNotEmpty) '“${query.q.trim()}”',
    ].join(' · ');
    final n = total ?? 0;
    final canLearn = query.hasPeriod && n > 0 && !learn.busy && !loadingCount;
    final hint = !query.hasPeriod
        ? l10n.caPeriodHint
        : (!loadingCount && n == 0)
        ? l10n.caErrNoRecords
        : null;
    final actions = [
      (CaLearnType.notes, Icons.auto_stories_rounded, l10n.caActionNotes),
      (CaLearnType.revision, Icons.bolt_rounded, l10n.caActionRevision),
      (CaLearnType.practice, Icons.quiz_rounded, l10n.caActionPractice),
      (CaLearnType.mock, Icons.assignment_turned_in_rounded, l10n.caActionMock),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.caSelection,
                      style: AppTextStyles.labelBold,
                    ),
                  ),
                  TextButton(
                    key: const Key('caClear'),
                    onPressed: onClear,
                    child: Text(l10n.caClearSelection),
                  ),
                ],
              ),
              Text(summary, style: AppTextStyles.bodySmall),
              const SizedBox(height: 4),
              Text(
                loadingCount ? '…' : l10n.caRecordCount(n),
                key: const Key('caRecordCount'),
                style: AppTextStyles.caption.copyWith(color: scheme.primary),
              ),
              if (hint != null) ...[
                const SizedBox(height: 4),
                Text(
                  hint,
                  style: AppTextStyles.caption.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (_, c) {
                  final cols = c.maxWidth >= 520 ? 4 : 2;
                  final w = (c.maxWidth - (cols - 1) * 8) / cols;
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (type, icon, label) in actions)
                        SizedBox(
                          width: w,
                          child: _ActionTile(
                            key: Key('caAction_${type.name}'),
                            icon: icon,
                            label: label,
                            running: learn.running == type,
                            enabled: canLearn,
                            onTap: () => onLearn(type),
                          ),
                        ),
                    ],
                  );
                },
              ),
              if (learn.busy) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.caPreparing,
                  key: const Key('caPreparing'),
                  style: AppTextStyles.caption,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A tappable tile (no themed full-width buttons inside rows/wraps).
class _ActionTile extends StatelessWidget {
  const _ActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.running,
    required this.enabled,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool running;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = enabled
        ? scheme.primary
        : scheme.onSurface.withValues(alpha: 0.38);
    return Material(
      color: scheme.surfaceContainerHighest.withValues(
        alpha: enabled ? 0.6 : 0.3,
      ),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: enabled ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                running
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: AppTextStyles.label.copyWith(color: color),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Horizontally scrolling chip row (never overflows on small screens).
class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Row(
      children: [
        for (final c in children)
          Padding(padding: const EdgeInsets.only(right: 8), child: c),
      ],
    ),
  );
}

class _CaCard extends StatelessWidget {
  const _CaCard({required this.item, this.category});
  final CaItem item;
  final String? category;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  item.publishedOn,
                  style: AppTextStyles.caption.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (category != null)
                  Text(
                    '· $category',
                    style: AppTextStyles.caption.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                Text(
                  '· ${item.topic}',
                  style: AppTextStyles.caption.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(item.title, style: AppTextStyles.labelBold),
            const SizedBox(height: 6),
            Text(item.summary, style: AppTextStyles.body),
            if (item.translationMissing) ...[
              const SizedBox(height: 6),
              Text(
                l10n.caTranslationMissing,
                style: AppTextStyles.caption.copyWith(color: scheme.tertiary),
              ),
            ],
            if (item.keyFacts.isNotEmpty) ...[
              const SizedBox(height: 8),
              for (final f in item.keyFacts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text('• $f', style: AppTextStyles.bodySmall),
                ),
            ],
            const Divider(height: 20),
            for (final s in item.sources)
              Row(
                children: [
                  Icon(
                    s.primary ? Icons.verified_rounded : Icons.link_rounded,
                    size: 16,
                    color: s.primary ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: SelectableText(
                      '${l10n.caSource}: ${s.publisher}\n${s.url}',
                      style: AppTextStyles.caption,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.caCopyLink,
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: s.url));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.caLinkCopied)),
                      );
                    },
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
