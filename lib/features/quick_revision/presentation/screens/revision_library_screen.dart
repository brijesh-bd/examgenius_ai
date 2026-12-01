import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/api_error_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/revision_models.dart';
import '../providers/revision_providers.dart';
import 'quick_revision_screen.dart';

/// My Library → Quick Revision for one category (Railway / SSC / Banking
/// never mix): every chapter the student opened, with bookmark filter.
class RevisionLibraryScreen extends ConsumerStatefulWidget {
  const RevisionLibraryScreen({super.key, required this.category});
  final String category;

  @override
  ConsumerState<RevisionLibraryScreen> createState() =>
      _RevisionLibraryScreenState();
}

class _RevisionLibraryScreenState extends ConsumerState<RevisionLibraryScreen> {
  bool _bookmarked = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = ref.watch(
      revisionLibraryProvider((widget.category, _bookmarked)),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.quickRevision)),
      body: ResponsiveCenter(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text(l10n.revisionAll),
                  selected: !_bookmarked,
                  onSelected: (_) => setState(() => _bookmarked = false),
                ),
                ChoiceChip(
                  label: Text(l10n.revisionBookmarked),
                  selected: _bookmarked,
                  onSelected: (_) => setState(() => _bookmarked = true),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: items.when(
                loading: () => const Column(
                  children: [
                    Skeleton(height: 64),
                    SizedBox(height: 8),
                    Skeleton(height: 64),
                  ],
                ),
                error: (e, _) => StateMessage(
                  icon: Icons.wifi_off_rounded,
                  title: apiErrorText(l10n, e),
                  actionLabel: l10n.retry,
                  onAction: () => ref.invalidate(
                    revisionLibraryProvider((widget.category, _bookmarked)),
                  ),
                ),
                data: (list) => list.isEmpty
                    ? StateMessage(
                        icon: Icons.menu_book_outlined,
                        title: l10n.revisionLibraryEmpty,
                      )
                    : ListView.separated(
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (_, i) => _EntryTile(entry: list[i]),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry});
  final RevisionEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final e = entry;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        e.revised ? Icons.check_circle_rounded : Icons.menu_book_rounded,
        color: e.revised ? AppColors.success : AppColors.primary,
      ),
      title: Text(e.chapter),
      subtitle: Text(
        [
          e.examName,
          ?e.subjectName,
          e.language == 'hi' ? l10n.hindi : l10n.english,
          if (e.viewedAt != null) DateFormat.yMMMd().format(e.viewedAt!),
        ].join(' · '),
      ),
      trailing: e.bookmarked
          ? const Icon(Icons.bookmark_rounded, color: AppColors.accent)
          : null,
      onTap: () => openRevision(
        context,
        RevisionKey(
          examId: e.examId,
          itemId: e.itemId,
          language: e.language,
          title: e.chapter,
        ),
      ),
    );
  }
}
