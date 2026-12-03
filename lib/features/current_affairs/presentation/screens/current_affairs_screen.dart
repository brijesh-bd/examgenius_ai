import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/api_error_text.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/current_affairs_models.dart';
import '../providers/current_affairs_providers.dart';

/// Current Affairs: the latest six months (default), month → week → category
/// filters, search, and the archive of older months. Every item shows its
/// publication date and source; nothing here is AI-written.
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final query = ref.watch(caQueryProvider);
    final notifier = ref.read(caQueryProvider.notifier);
    final months = ref.watch(caMonthsProvider);
    final cats = ref.watch(caCategoriesProvider).value ?? const [];
    final items = ref.watch(caItemsProvider);
    final lang = query.language;
    String monthName(CaMonth m) =>
        DateFormat.yMMM(lang).format(DateTime(m.year, m.month));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.currentAffairs),
        actions: [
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
        onRefresh: () async {
          ref.invalidate(caMonthsProvider);
          final _ = await ref.refresh(caItemsProvider.future);
        },
        child: ResponsiveCenter(
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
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
              SliverToBoxAdapter(
                child: _ChipRow(
                  children: [
                    ChoiceChip(
                      label: Text(l10n.caLastSixMonths),
                      selected: query.month == null,
                      onSelected: (_) => notifier.setMonth(null),
                    ),
                    for (final m in months.value?.window ?? const <CaMonth>[])
                      ChoiceChip(
                        label: Text('${monthName(m)} · ${m.count}'),
                        selected: query.month == m,
                        onSelected: (_) => notifier.setMonth(m),
                      ),
                    if (query.month != null &&
                        !(months.value?.window.contains(query.month) ?? true))
                      ChoiceChip(
                        label: Text(monthName(query.month!)),
                        selected: true,
                        onSelected: (_) {},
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
                              category: cats
                                  .where((c) => c.id == page.items[i].category)
                                  .firstOrNull
                                  ?.label(lang),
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
