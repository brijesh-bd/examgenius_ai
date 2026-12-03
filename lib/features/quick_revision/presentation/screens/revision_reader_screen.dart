import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../study_notes/domain/study_note.dart';
import '../../../study_notes/presentation/widgets/note_blocks.dart';
import '../../../study_notes/presentation/widgets/note_visuals.dart';
import '../../domain/revision_models.dart';
import '../providers/revision_providers.dart';
import '../widgets/revision_widgets.dart';

/// One chapter's Quick Revision as a single continuous textbook page:
/// numbered sections (only those with content), formula boxes, examples,
/// tables, diagram, facts, last-minute points and a rapid quiz.
/// Quick-access chips jump to formulas / facts / last-minute / quiz.
class RevisionReaderScreen extends ConsumerWidget {
  const RevisionReaderScreen({
    super.key,
    required this.revisionKey,
    this.preloaded,
  });
  final RevisionKey? revisionKey;

  /// A copy that was not loaded by key (e.g. Current Affairs revision built
  /// from verified records): shown as is, without bookmark/revised actions.
  final RevisionCopy? preloaded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final pre = preloaded;
    if (pre != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            pre.chapter,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: _Document(copy: pre, onUpgrade: () {}, onToggleRevised: null),
      );
    }
    final key = revisionKey;
    if (key == null) {
      return Scaffold(
        appBar: AppBar(),
        body: StateMessage(
          icon: Icons.menu_book_outlined,
          title: l10n.errorGeneric,
        ),
      );
    }
    final st = ref.watch(revisionReaderProvider(key));
    final copy = st.value?.copy;
    final reader = ref.read(revisionReaderProvider(key).notifier);

    Future<void> flag(Future<void> Function() f) async {
      try {
        await f();
      } on Object catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(apiErrorText(l10n, e)),
          ),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          copy?.chapter ?? key.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (copy != null)
            IconButton(
              tooltip: copy.bookmarked
                  ? l10n.revisionRemoveBookmark
                  : l10n.revisionBookmark,
              icon: Icon(
                copy.bookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
              ),
              onPressed: () => flag(reader.toggleBookmark),
            ),
        ],
      ),
      body: st.when(
        loading: () => const _LoadingDoc(),
        error: (e, _) => StateMessage(
          icon: Icons.wifi_off_rounded,
          title: apiErrorText(l10n, e),
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(revisionReaderProvider(key)),
        ),
        data: (s) {
          if (s.copy != null) {
            return _Document(
              copy: s.copy!,
              upgrading: s.generating,
              onUpgrade: () => flag(reader.upgrade),
              onToggleRevised: () => flag(reader.toggleRevised),
            );
          }
          if (s.generating) return const _Generating();
          return _NotGenerated(error: s.error, onGenerate: reader.generate);
        },
      ),
    );
  }
}

class _LoadingDoc extends StatelessWidget {
  const _LoadingDoc();
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(16),
    child: Column(
      children: [
        Skeleton(height: 28, width: 220),
        SizedBox(height: 16),
        Skeleton(height: 90),
        SizedBox(height: 16),
        Skeleton(height: 160),
      ],
    ),
  );
}

/// No shared copy yet: explain and offer to prepare one (counts as one AI
/// generation; everyone else then gets it instantly).
class _NotGenerated extends StatelessWidget {
  const _NotGenerated({required this.onGenerate, this.error});
  final VoidCallback onGenerate;
  final Object? error;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final e = error;
    return StateMessage(
      icon: e == null
          ? Icons.auto_awesome_outlined
          : Icons.error_outline_rounded,
      title: e == null ? l10n.revisionNotReadyTitle : apiErrorText(l10n, e),
      body: e == null ? l10n.revisionNotReadyBody : l10n.revisionNotPublished,
      actionLabel: e == null ? l10n.revisionPrepare : l10n.retry,
      onAction: onGenerate,
    );
  }
}

class _Generating extends StatelessWidget {
  const _Generating();
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 20),
          Text(
            context.l10n.revisionPreparing,
            textAlign: TextAlign.center,
            style: AppTextStyles.label,
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.revisionPreparingHint,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    ),
  );
}

/// Older-format copy: still readable; the student may ask for the update
/// (one AI generation, shared with everyone afterwards).
class _OutdatedBanner extends StatelessWidget {
  const _OutdatedBanner({required this.upgrading, required this.onUpgrade});
  final bool upgrading;
  final VoidCallback onUpgrade;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.update_rounded, size: 20, color: scheme.secondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  upgrading ? l10n.revisionUpdating : l10n.revisionOutdated,
                  style: AppTextStyles.bodySmall,
                ),
              ),
            ],
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: upgrading
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : TextButton(
                    onPressed: onUpgrade,
                    child: Text(l10n.revisionUpdateFormat),
                  ),
          ),
        ],
      ),
    );
  }
}

enum _Jump { formulas, facts, lastMinute, quiz }

class _Document extends StatefulWidget {
  const _Document({
    required this.copy,
    required this.onToggleRevised,
    required this.onUpgrade,
    this.upgrading = false,
  });
  final RevisionCopy copy;

  /// Null = no "mark as revised" button (preloaded copies, e.g. Current Affairs).
  final VoidCallback? onToggleRevised;
  final VoidCallback onUpgrade;
  final bool upgrading;

  @override
  State<_Document> createState() => _DocumentState();
}

class _DocumentState extends State<_Document> {
  final _keys = {for (final j in _Jump.values) j: GlobalKey()};

  void _jump(_Jump j) {
    final ctx = _keys[j]!.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 350),
        alignment: 0.02,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final copy = widget.copy;
    final c = copy.content;
    final scheme = Theme.of(context).colorScheme;

    // Only sections with content, numbered in reading order.
    final sections = <(String, Widget, _Jump?)>[
      if (c.overview.isNotEmpty) (l10n.revOverview, NoteText(c.overview), null),
      if (c.definitions.isNotEmpty)
        (
          l10n.revDefinitions,
          Column(
            children: [
              for (final d in c.definitions)
                DefinitionRow(term: d.term, definition: d.definition),
            ],
          ),
          null,
        ),
      if (c.concepts.isNotEmpty)
        (
          copy.kind == RevisionKind.english ? l10n.revRules : l10n.revConcepts,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final x in c.concepts)
                RevisionRule(
                  heading: x.heading,
                  body: x.body,
                  correct: x.correct,
                  incorrect: x.incorrect,
                ),
            ],
          ),
          null,
        ),
      if (c.formulas.isNotEmpty)
        (
          l10n.revFormulas,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, f) in c.formulas.indexed) ...[
                if (f.group.isNotEmpty &&
                    (i == 0 || c.formulas[i - 1].group != f.group))
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 8),
                    child: Text(
                      f.group,
                      style: AppTextStyles.h3.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                FormulaCard(number: i + 1, formula: f),
                const SizedBox(height: 14),
              ],
            ],
          ),
          _Jump.formulas,
        ),
      if (c.reactions.isNotEmpty)
        (
          l10n.revReactions,
          Column(
            children: [
              for (final r in c.reactions)
                ReactionRow(equation: r.equation, note: r.note),
            ],
          ),
          null,
        ),
      if (c.examples.isNotEmpty)
        (
          l10n.revSolvedExamples,
          Column(
            children: [
              for (final (i, e) in c.examples.indexed)
                SolvedExample(
                  number: i + 1,
                  title: e.title,
                  problem: e.problem,
                  steps: e.steps,
                  answer: e.answer,
                ),
            ],
          ),
          null,
        ),
      if (c.tables.isNotEmpty)
        (
          l10n.revDifferences,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final t in c.tables) ...[
                NoteTableView(NoteTable(t.title, t.headers, t.rows)),
                const SizedBox(height: 12),
              ],
            ],
          ),
          null,
        ),
      if (c.diagramParts.length >= 3)
        (
          l10n.revDiagram,
          NoteDiagramView(
            NoteDiagram(
              title: c.diagramTitle ?? '',
              kind: 'structure',
              parts: c.diagramParts,
              explanation: '',
            ),
          ),
          null,
        ),
      if (c.facts.isNotEmpty || c.timeline.isNotEmpty)
        (
          l10n.revImportantFacts,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (c.asOf.isNotEmpty) AsOfNote(date: c.asOf),
              for (final t in c.timeline)
                TimelineRow(when: t.when, event: t.event),
              if (c.timeline.isNotEmpty && c.facts.isNotEmpty)
                const SizedBox(height: 8),
              BulletList(items: c.facts),
            ],
          ),
          _Jump.facts,
        ),
      if (c.vocabulary.isNotEmpty)
        (
          l10n.revVocabulary,
          Column(
            children: [
              for (final v in c.vocabulary)
                DefinitionRow(term: v.word, definition: v.meaning),
            ],
          ),
          null,
        ),
      if (c.tricks.isNotEmpty)
        (
          l10n.revTricks,
          BulletList(
            items: c.tricks,
            icon: Icons.bolt_rounded,
            color: AppColors.secondary,
          ),
          null,
        ),
      if (c.confusions.isNotEmpty)
        (
          l10n.revConfusions,
          BulletList(items: c.confusions, icon: Icons.compare_arrows_rounded),
          null,
        ),
      if (c.mistakes.isNotEmpty)
        (
          l10n.revMistakes,
          BulletList(
            items: c.mistakes,
            icon: Icons.close_rounded,
            color: AppColors.error,
          ),
          null,
        ),
      if (c.examPoints.isNotEmpty)
        (
          l10n.revExamPoints,
          BulletList(
            items: c.examPoints,
            icon: Icons.star_rounded,
            color: AppColors.primary,
          ),
          null,
        ),
      if (c.lastMinute.isNotEmpty)
        (
          l10n.revLastMinute,
          LastMinuteBox(items: c.lastMinute),
          _Jump.lastMinute,
        ),
      if (c.quiz.isNotEmpty)
        (l10n.revQuiz, RapidQuiz(items: c.quiz), _Jump.quiz),
    ];

    final jumps = [
      if (c.formulas.isNotEmpty)
        (_Jump.formulas, l10n.revFormulas, Icons.functions_rounded),
      if (c.facts.isNotEmpty || c.timeline.isNotEmpty)
        (_Jump.facts, l10n.revImportantFacts, Icons.fact_check_outlined),
      if (c.lastMinute.isNotEmpty)
        (_Jump.lastMinute, l10n.revLastMinute, Icons.timer_outlined),
      if (c.quiz.isNotEmpty) (_Jump.quiz, l10n.revQuiz, Icons.quiz_outlined),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: ResponsiveCenter(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(copy.chapter, style: AppTextStyles.h2),
            const SizedBox(height: 4),
            Text(
              [
                if (copy.subjectName != null) copy.subjectName!,
                copy.language == 'hi' ? l10n.hindi : l10n.english,
                copy.status == 'approved'
                    ? l10n.revisionReviewed
                    : l10n.revisionAutoChecked,
              ].join(' · '),
              style: AppTextStyles.bodySmall.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (copy.outdated) ...[
              const SizedBox(height: 12),
              _OutdatedBanner(
                upgrading: widget.upgrading,
                onUpgrade: widget.onUpgrade,
              ),
            ],
            if (jumps.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (j, label, icon) in jumps)
                    ActionChip(
                      avatar: Icon(icon, size: 18),
                      label: Text(label),
                      onPressed: () => _jump(j),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            for (final (i, (title, body, jump)) in sections.indexed) ...[
              RevisionSectionHeading(
                key: jump == null ? null : _keys[jump],
                number: i + 1,
                title: title,
              ),
              body,
            ],
            const SizedBox(height: 24),
            if (widget.onToggleRevised != null)
              copy.revised
                  ? OutlinedButton.icon(
                      onPressed: widget.onToggleRevised,
                      icon: const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.success,
                      ),
                      label: Text(l10n.revisionRevisedDone),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                    )
                  : FilledButton.icon(
                      onPressed: widget.onToggleRevised,
                      icon: const Icon(Icons.done_all_rounded),
                      label: Text(l10n.revisionMarkRevised),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                    ),
          ],
        ),
      ),
    );
  }
}
