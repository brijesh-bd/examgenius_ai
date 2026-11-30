import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_error_text.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../question_generator/domain/concept_hierarchy.dart';
import '../providers/notes_studio_providers.dart';

/// Multi-topic AI Study Notes: per-node progress, the selection summary and
/// the status of a multi-topic generation. Pure display; actions are passed in.

/// Row badge in the syllabus tree. Leaf: generated / generating / failed;
/// parent: "covered / total" once anything below it has notes. Nothing is
/// shown for a node without notes (keeps the tree clean). Informational only.
class NodeProgressBadge extends StatelessWidget {
  const NodeProgressBadge({
    super.key,
    required this.tree,
    required this.node,
    required this.covered,
    required this.batch,
  });

  final ConceptHierarchy tree;
  final ConceptNode node;

  /// Leaves covered by saved notes (a parent's note covers its sub-tree).
  final Set<String> covered;
  final List<NoteBatchItem> batch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final item = batch.where((b) => b.id == node.id).firstOrNull;
    Widget icon(IconData i, Color c, String label) => Padding(
      padding: const EdgeInsetsDirectional.only(start: 6),
      child: Tooltip(
        message: label,
        child: Icon(i, size: 18, color: c, semanticLabel: label),
      ),
    );

    if (item?.status == NoteGenStatus.generating) {
      return Padding(
        padding: const EdgeInsetsDirectional.only(start: 6),
        child: Semantics(
          label: l10n.noteStatusGenerating,
          child: const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (item?.status == NoteGenStatus.failed) {
      return icon(
        Icons.error_outline_rounded,
        scheme.error,
        l10n.noteStatusFailed,
      );
    }
    final leaves = tree.leavesOf(node.id);
    final done = leaves.where(covered.contains).length;
    if (done == 0) return const SizedBox.shrink();
    if (done == leaves.length) {
      return icon(
        Icons.check_circle_rounded,
        AppColors.success,
        node.isLeaf
            ? l10n.noteStatusGenerated
            : l10n.notesProgressCount(done, leaves.length),
      );
    }
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 6),
      child: Text(
        '$done/${leaves.length}',
        semanticsLabel: l10n.notesProgressCount(done, leaves.length),
        style: AppTextStyles.tiny.copyWith(color: AppColors.success),
      ),
    );
  }
}

/// What will be generated: counts per level (a parent and its children are
/// never counted twice — the selection is normalised) and the names.
class NotesSelectionCard extends StatelessWidget {
  const NotesSelectionCard({
    super.key,
    required this.tree,
    required this.selection,
    required this.language,
    required this.enabled,
    required this.onRemove,
    required this.onClear,
  });

  final ConceptHierarchy tree;
  final Set<String> selection;
  final String language;
  final bool enabled;
  final ValueChanged<String> onRemove;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final nodes = [for (final id in tree.ordered(selection)) ?tree.node(id)];
    int count(bool Function(ConceptNode) test) => nodes.where(test).length;
    final topics = count(
      (n) =>
          n.type == ConceptNodeType.topic || n.type == ConceptNodeType.chapter,
    );
    final subtopics = count((n) => n.type == ConceptNodeType.subtopic);
    final micro = count((n) => n.type == ConceptNodeType.concept);
    return Container(
      key: const Key('notesSelection'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppSpacing.tileRadius),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.notesSelectionTitle,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              TextButton(
                onPressed: enabled ? onClear : null,
                child: Text(l10n.notesSelClear),
              ),
            ],
          ),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: 2,
            children: [
              if (topics > 0) Text(l10n.notesSelTopics(topics)),
              if (subtopics > 0) Text(l10n.notesSelSubtopics(subtopics)),
              if (micro > 0) Text(l10n.notesSelMicro(micro)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xxs,
            runSpacing: AppSpacing.xxs,
            children: [
              for (final n in nodes)
                InputChip(
                  key: ValueKey('sel_${n.id}'),
                  label: Text(n.title(language)),
                  tooltip: tree
                      .pathOf(n.id)
                      .map((p) => p.title(language))
                      .join(' › '),
                  onDeleted: enabled ? () => onRemove(n.id) : null,
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          if (selection.length > kMaxNotesBatch)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                l10n.notesSelTooMany(kMaxNotesBatch),
                key: const Key('notesSelTooMany'),
                style: AppTextStyles.bodySmall.copyWith(color: scheme.error),
              ),
            ),
        ],
      ),
    );
  }
}

/// Status of each note of a multi-topic generation. A generated item opens
/// its saved note; a failed one shows why (Retry is in the bottom bar).
class NotesBatchCard extends StatelessWidget {
  const NotesBatchCard({
    super.key,
    required this.tree,
    required this.batch,
    required this.language,
  });

  final ConceptHierarchy tree;
  final List<NoteBatchItem> batch;
  final String language;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      key: const Key('notesBatch'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final b in batch)
          ListTile(
            key: ValueKey('batch_${b.id}'),
            contentPadding: EdgeInsets.zero,
            leading: switch (b.status) {
              NoteGenStatus.generating => const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              NoteGenStatus.generated => const Icon(
                Icons.check_circle_rounded,
                color: AppColors.success,
              ),
              NoteGenStatus.failed => Icon(
                Icons.error_outline_rounded,
                color: scheme.error,
              ),
              NoteGenStatus.pending => Icon(
                Icons.radio_button_unchecked_rounded,
                color: scheme.outline,
              ),
            },
            title: Text(tree.node(b.id)?.title(language) ?? b.id),
            subtitle: Text(switch (b.status) {
              NoteGenStatus.generating => l10n.noteStatusGenerating,
              NoteGenStatus.generated => l10n.noteStatusGenerated,
              NoteGenStatus.failed =>
                b.error == null
                    ? l10n.noteStatusFailed
                    : '${l10n.noteStatusFailed}: ${apiErrorText(l10n, b.error!)}',
              NoteGenStatus.pending => l10n.noteStatusNotGenerated,
            }),
            trailing: b.noteId == null
                ? null
                : TextButton(
                    onPressed: () =>
                        context.push(AppRoutes.noteViewFor(b.noteId!)),
                    child: Text(l10n.notesBatchOpen),
                  ),
          ),
      ],
    );
  }
}
