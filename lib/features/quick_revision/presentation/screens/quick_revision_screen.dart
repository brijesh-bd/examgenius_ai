import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_error_text.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../dashboard/presentation/providers/dashboard_providers.dart';
import '../../domain/revision_models.dart';
import '../providers/revision_providers.dart';

/// Quick Revision tab (replaces the Analytics placeholder): exam → subject →
/// chapter (→ unit) for ANY exam in the catalog, language, search, recent.
class QuickRevisionHomeScreen extends ConsumerWidget {
  const QuickRevisionHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scope = ref.watch(revisionScopeProvider);
    final tree = ref.watch(revisionTreeProvider(scope));
    final query = ref.watch(revisionQueryProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.quickRevision)),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(revisionTreeProvider(scope).future),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            ResponsiveCenter(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _Selectors(),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded),
                      hintText: l10n.revisionSearchHint,
                    ),
                    onChanged: ref.read(revisionQueryProvider.notifier).set,
                  ),
                  const SizedBox(height: 16),
                  if (query.trim().length >= 2)
                    _SearchResults(scope: scope, query: query)
                  else
                    tree.when(
                      loading: () => const Column(
                        children: [
                          Skeleton(height: 60),
                          SizedBox(height: 12),
                          Skeleton(height: 200),
                        ],
                      ),
                      error: (e, _) => StateMessage(
                        icon: Icons.wifi_off_rounded,
                        title: apiErrorText(l10n, e),
                        actionLabel: l10n.retry,
                        onAction: () =>
                            ref.invalidate(revisionTreeProvider(scope)),
                      ),
                      data: (t) => t.subjects.isEmpty
                          ? StateMessage(
                              icon: Icons.menu_book_outlined,
                              title: l10n.revisionNoSyllabus,
                            )
                          : _TreeView(tree: t, scope: scope),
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

void openRevision(BuildContext context, RevisionKey key) =>
    context.push(AppRoutes.revisionRead, extra: key);

class _Selectors extends ConsumerWidget {
  const _Selectors();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scope = ref.watch(revisionScopeProvider);
    final catalog = ref.watch(examCatalogProvider).value ?? const [];
    final known = catalog.any((c) => c.exams.any((e) => e.id == scope.examId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          key: ValueKey('rev-exam-${scope.examId}-${catalog.length}'),
          initialValue: known ? scope.examId : null,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.mockExam),
          items: [
            for (final c in catalog)
              for (final e in c.exams)
                DropdownMenuItem(
                  value: e.id,
                  child: Text(
                    '${c.name} · ${e.name}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
          ],
          onChanged: (id) {
            if (id != null) {
              ref.read(revisionScopeProvider.notifier).setExam(id);
            }
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Text(l10n.mockLanguage, style: AppTextStyles.label),
            const SizedBox(width: 12),
            Expanded(
              child: SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'en', label: Text(l10n.english)),
                  ButtonSegment(value: 'hi', label: Text(l10n.hindi)),
                ],
                selected: {scope.language},
                onSelectionChanged: (v) => ref
                    .read(revisionScopeProvider.notifier)
                    .setLanguage(v.first),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TreeView extends StatelessWidget {
  const _TreeView({required this.tree, required this.scope});
  final RevisionTree tree;
  final RevisionScope scope;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bookmarked = [
      for (final s in tree.subjects)
        for (final c in s.chapters)
          if (c.bookmarked) (s, c),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tree.recent.isNotEmpty) ...[
          SectionHeader(title: l10n.revisionRecent),
          const SizedBox(height: 8),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final r in tree.recent)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      avatar: Icon(
                        r.revised
                            ? Icons.check_circle_rounded
                            : Icons.history_rounded,
                        size: 18,
                      ),
                      label: Text(r.chapter),
                      onPressed: () => openRevision(
                        context,
                        RevisionKey(
                          examId: r.examId,
                          itemId: r.itemId,
                          language: r.language,
                          title: r.chapter,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (bookmarked.isNotEmpty) ...[
          SectionHeader(title: l10n.revisionBookmarked),
          for (final (_, c) in bookmarked)
            _ChapterTile(node: c, scope: scope, savedRecord: true),
          const SizedBox(height: 16),
        ],
        SectionHeader(title: l10n.revisionSubjects),
        const SizedBox(height: 4),
        for (final s in tree.subjects)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              title: Text(s.name, style: AppTextStyles.labelBold),
              subtitle: Text(
                l10n.revisionProgress(s.revisedCount, s.chapters.length),
                style: AppTextStyles.caption,
              ),
              children: [
                for (final c in s.chapters) _ChapterTile(node: c, scope: scope),
              ],
            ),
          ),
      ],
    );
  }
}

/// One syllabus row. Project-wide rule: only a final-level item (a unit, or
/// a chapter without units) opens revision; a chapter split into units is a
/// parent that only expands / collapses. [savedRecord]: the student's own
/// bookmarked entry, which always opens its existing copy.
class _ChapterTile extends StatelessWidget {
  const _ChapterTile({
    required this.node,
    required this.scope,
    this.indent = 0,
    this.savedRecord = false,
  });
  final RevisionNode node;
  final RevisionScope scope;
  final double indent;
  final bool savedRecord;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    void open(RevisionNode n) => openRevision(
      context,
      RevisionKey(
        examId: scope.examId,
        itemId: n.id,
        language: scope.language,
        title: n.name,
      ),
    );
    final tile = ListTile(
      contentPadding: EdgeInsetsDirectional.only(start: 16 + indent, end: 12),
      leading: Icon(
        node.revised
            ? Icons.check_circle_rounded
            : node.available
            ? Icons.menu_book_rounded
            : Icons.auto_awesome_outlined,
        color: node.revised
            ? AppColors.success
            : (node.available ? AppColors.primary : scheme.outline),
      ),
      title: Text(node.name),
      subtitle: Text(
        node.revised
            ? l10n.revisionRevised
            : node.available
            ? l10n.revisionReady
            : l10n.revisionNotReadyShort,
        style: AppTextStyles.caption,
      ),
      trailing: node.bookmarked
          ? const Icon(
              Icons.bookmark_rounded,
              color: AppColors.accent,
              size: 20,
            )
          : null,
      onTap: () => open(node),
    );
    if (node.units.isEmpty || savedRecord) return tile;
    // Parent chapter: navigation only (no chapter-level revision); its units
    // are the selectable final-level items.
    return ExpansionTile(
      key: ValueKey('revParent_${node.id}'),
      tilePadding: EdgeInsetsDirectional.only(start: 16 + indent, end: 12),
      leading: Icon(Icons.folder_open_rounded, color: scheme.primary),
      title: Text(node.name),
      subtitle: Text(
        '${node.units.length} · ${l10n.revisionChooseUnit}',
        style: AppTextStyles.caption,
      ),
      children: [
        for (final u in node.units)
          _ChapterTile(node: u, scope: scope, indent: indent + 24),
      ],
    );
  }
}

class _SearchResults extends ConsumerWidget {
  const _SearchResults({required this.scope, required this.query});
  final RevisionScope scope;
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final hits = ref.watch(revisionSearchProvider((scope, query)));
    return hits.when(
      loading: () => const Skeleton(height: 120),
      error: (e, _) => StateMessage(
        icon: Icons.wifi_off_rounded,
        title: apiErrorText(l10n, e),
      ),
      data: (list) => list.isEmpty
          ? StateMessage(
              icon: Icons.search_off_rounded,
              title: l10n.revisionNoResults,
            )
          : Column(
              children: [
                for (final h in list)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      h.available
                          ? Icons.menu_book_rounded
                          : Icons.auto_awesome_outlined,
                    ),
                    title: Text(h.name),
                    subtitle: Text(
                      h.snippet ?? h.subjectName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => openRevision(
                      context,
                      RevisionKey(
                        examId: scope.examId,
                        itemId: h.itemId,
                        language: scope.language,
                        title: h.name,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
