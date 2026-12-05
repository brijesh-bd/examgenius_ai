import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_error_text.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/study_note.dart';
import '../providers/study_notes_providers.dart';
import '../widgets/learning_path_widgets.dart';
import '../widgets/note_blocks.dart';
import '../widgets/note_visual_renderers.dart';
import '../widgets/note_visuals.dart';

/// Generated / saved notes: header, table of contents, collapsible sections.
/// [initial] (passed right after generation) avoids a second fetch.
class NoteViewScreen extends ConsumerWidget {
  const NoteViewScreen({
    super.key,
    required this.noteId,
    this.initial,
    this.banner,
    this.bottomBar,
  });

  final String noteId;
  final StudyNote? initial;

  /// Shown under the header (e.g. the development-sample label).
  final Widget? banner;

  /// e.g. section navigation (previous / mark complete / next).
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (initial?.content != null) {
      return _NoteView(note: initial!, banner: banner, bottomBar: bottomBar);
    }
    final note = ref.watch(studyNoteProvider(noteId));
    return note.when(
      data: (n) => _NoteView(note: n, banner: banner, bottomBar: bottomBar),
      loading: () => Scaffold(
        appBar: AppBar(),
        body: ResponsiveCenter(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Column(
            children: [
              for (var i = 0; i < 4; i++) ...[
                const Skeleton(height: 90),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ),
        ),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: StateMessage(
          icon: Icons.error_outline_rounded,
          title: l10n.noteNotFound,
          body: apiErrorText(l10n, e),
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(studyNoteProvider(noteId)),
        ),
      ),
    );
  }
}

/// One rendered part of a note (also used for streamed, partial notes).
typedef NoteSec = ({
  String id,
  String title,
  IconData icon,
  Color color,
  List<Widget> body,
});

/// Sections of a note, built from its content. [note] is null for a note
/// still being written (streaming): parts that need the saved note
/// ("What to Study Next" links) are left out until it is saved.
///
/// [reuse] (live notes): explanation sections that did not change get the
/// SAME widget instance as last time, so Flutter skips rebuilding them when a
/// new block arrives — only new or growing sections are built.
List<NoteSec> noteSections(
  AppLocalizations l10n,
  NoteContent c, {
  StudyNote? note,
  Map<String, Widget>? reuse,
}) {
  final out = <NoteSec>[];
  Widget once(String key, Widget Function() build) =>
      reuse == null ? build() : (reuse[key] ??= build());
  void add(
    String id,
    String title,
    IconData icon,
    Color color,
    List<Widget> body,
  ) {
    if (body.isNotEmpty) {
      out.add((id: id, title: title, icon: icon, color: color, body: body));
    }
  }

  add(
    'overview',
    l10n.nOverview,
    Icons.lightbulb_outline_rounded,
    AppColors.primary,
    [if (c.overview.isNotEmpty) NoteText(c.overview)],
  );
  add('objectives', l10n.nObjectives, Icons.flag_outlined, AppColors.primary, [
    if (c.objectives.isNotEmpty)
      NoteBullets(
        c.objectives,
        icon: Icons.flag_rounded,
        color: AppColors.primary,
      ),
  ]);
  add('detailed', l10n.nDetailed, Icons.menu_book_rounded, AppColors.primary, [
    for (final p in c.explanation)
      once(
        'exp|${p.level}|${p.heading}|${p.visuals.length}|${p.body}',
        () => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (p.heading.isNotEmpty)
                NoteLevelHeading(p.heading, level: p.level),
              NoteText(p.body),
              // Figures of this section, right where the text explains them.
              if (p.visuals.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                for (final v in p.visuals) NoteVisualView(v),
              ],
            ],
          ),
        ),
      ),
  ]);
  add('timeline', l10n.nTimeline, Icons.timeline_rounded, AppColors.accent, [
    if (c.timeline.isNotEmpty) NoteTimelineView(c.timeline),
  ]);
  add('concepts', l10n.nConcepts, Icons.hub_outlined, AppColors.accent, [
    for (final k in c.concepts) NoteConceptTile(k),
  ]);
  add('examples', l10n.nExamples, Icons.science_outlined, AppColors.railway, [
    for (final e in c.examples) NoteExampleCard(e),
    for (final code in c.codeExamples) NoteCodeBlock(code),
  ]);
  add('sql', l10n.nSql, Icons.storage_rounded, AppColors.primary, [
    for (final q in c.sqlExamples) NoteSqlCard(q),
  ]);
  add(
    'diagrams',
    l10n.nDiagrams,
    Icons.account_tree_outlined,
    AppColors.previousYear,
    [
      for (final f in c.flowcharts) NoteFlowchartView(f),
      for (final g in c.graphs) NoteGraphView(g),
      for (final ch in c.charts) NoteChartView(ch),
      for (final d in c.diagrams) NoteDiagramView(d),
    ],
  );
  add('formulas', l10n.nFormulas, Icons.functions_rounded, AppColors.accent, [
    for (final f in c.formulas) NoteFormulaCard(f),
    for (final t in c.tables) NoteTableView(t),
  ]);
  add(
    'derivations',
    l10n.nDerivations,
    Icons.calculate_outlined,
    AppColors.accent,
    [for (final d in c.derivations) NoteDerivationCard(d)],
  );
  add(
    'tips',
    l10n.nTips,
    Icons.tips_and_updates_outlined,
    AppColors.secondary,
    [
      if (c.tips.isNotEmpty)
        NoteBullets(
          c.tips,
          icon: Icons.bolt_rounded,
          color: AppColors.secondary,
        ),
    ],
  );
  add(
    'mistakes',
    l10n.nMistakes,
    Icons.report_gmailerrorred_rounded,
    AppColors.error,
    [
      if (c.mistakes.isNotEmpty)
        NoteBullets(
          c.mistakes,
          icon: Icons.close_rounded,
          color: AppColors.error,
        ),
    ],
  );
  add(
    'keyPoints',
    l10n.nKeyPoints,
    Icons.star_outline_rounded,
    AppColors.banking,
    [
      if (c.keyPoints.isNotEmpty)
        NoteBullets(
          c.keyPoints,
          icon: Icons.check_circle_outline_rounded,
          color: AppColors.banking,
        ),
    ],
  );
  add(
    'keyFacts',
    l10n.nKeyFacts,
    Icons.fact_check_outlined,
    AppColors.banking,
    [
      if (c.keyFacts.isNotEmpty)
        NoteBullets(
          c.keyFacts,
          icon: Icons.push_pin_outlined,
          color: AppColors.banking,
        ),
    ],
  );
  add(
    'revision',
    l10n.nRevision,
    Icons.flash_on_rounded,
    AppColors.studyNotes,
    [if (c.quickRevision.isNotEmpty) NoteBullets(c.quickRevision)],
  );
  add('mcqs', l10n.nMcqs, Icons.quiz_outlined, AppColors.mockTests, [
    for (final (i, q) in c.mcqs.indexed) NoteMcqCard(q, number: i + 1),
  ]);
  add('practice', l10n.nPractice, Icons.edit_note_rounded, AppColors.success, [
    for (final (i, x) in c.practice.indexed) NotePracticeCard(x, number: i + 1),
  ]);
  add('related', l10n.nRelated, Icons.link_rounded, AppColors.previousYear, [
    if (c.relatedConcepts.isNotEmpty) NoteBullets(c.relatedConcepts),
    if (c.furtherLearning.isNotEmpty) ...[
      NoteSubheading(l10n.nFurther),
      NoteBullets(c.furtherLearning, icon: Icons.arrow_forward_rounded),
    ],
  ]);
  add('next', l10n.nNext, Icons.arrow_forward_rounded, AppColors.primary, [
    // Syllabus topics: each row opens Create Notes for it (prefilled).
    if (note != null && c.nextTopics.isNotEmpty)
      NextTopicsList(note: note, topics: c.nextTopics),
  ]);
  return out;
}

class _NoteView extends ConsumerStatefulWidget {
  const _NoteView({required this.note, this.banner, this.bottomBar});
  final StudyNote note;
  final Widget? banner;
  final Widget? bottomBar;

  @override
  ConsumerState<_NoteView> createState() => _NoteViewState();
}

enum _MenuAction { personalNote, revision, flashcards, delete }

class _NoteViewState extends ConsumerState<_NoteView> {
  /// Local copy; replaced only with what the server returned.
  late StudyNote _note = widget.note;
  bool _busy = false;

  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(behavior: SnackBarBehavior.floating, content: Text(text)),
    );

  /// Runs a backend change; shows the error and keeps the old state on failure.
  Future<void> _run(Future<StudyNote> Function() change, String done) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final updated = await change();
      if (!mounted) return;
      setState(() => _note = updated);
      _snack(done);
    } on Object catch (e) {
      if (mounted) _snack(apiErrorText(context.l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _toggleBookmark() {
    final l10n = context.l10n;
    final next = !_note.bookmarked;
    _run(
      () => ref.read(noteActionsProvider).setBookmarked(_note, next),
      next ? l10n.noteBookmarked : l10n.noteUnbookmarked,
    );
  }

  Future<void> _editPersonalNote() async {
    final l10n = context.l10n;
    final text = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PersonalNoteSheet(initial: _note.personalNote),
    );
    if (text == null || text.trim() == _note.personalNote.trim()) return;
    await _run(
      () => ref.read(noteActionsProvider).savePersonalNote(_note, text),
      l10n.personalNoteSaved,
    );
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.noteDeleteTitle),
        content: Text(l10n.noteDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(c, true),
            child: Text(l10n.noteDelete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(noteActionsProvider).delete(_note);
      if (!mounted) return;
      context.pop();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(l10n.noteDeleted),
        ),
      );
    } on Object catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        _snack(apiErrorText(l10n, e));
      }
    }
  }

  /// Opens a revision tool; a leftover snackbar would cover its buttons.
  void _openTool(String route) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    context.push(route, extra: _note);
  }

  void _onMenu(_MenuAction a) => switch (a) {
    _MenuAction.personalNote => _editPersonalNote(),
    _MenuAction.revision => _openTool(AppRoutes.noteRevisionFor(_note.id)),
    _MenuAction.flashcards => _openTool(AppRoutes.noteFlashcardsFor(_note.id)),
    _MenuAction.delete => _delete(),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final note = _note;
    final sections = noteSections(
      l10n,
      note.content ?? const NoteContent(overview: ''),
      note: note,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(note.topicName, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: note.bookmarked
                ? l10n.noteRemoveBookmark
                : l10n.noteBookmark,
            icon: Icon(
              note.bookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: note.bookmarked ? AppColors.accent : null,
            ),
            onPressed: _busy ? null : _toggleBookmark,
          ),
          // Personal note, revision tools and delete stay available here
          // (no extra panels on the reading page).
          PopupMenuButton<_MenuAction>(
            tooltip: l10n.noteMoreActions,
            enabled: !_busy,
            onSelected: _onMenu,
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _MenuAction.personalNote,
                child: ListTile(
                  leading: const Icon(Icons.edit_note_rounded),
                  title: Text(l10n.personalNote),
                ),
              ),
              PopupMenuItem(
                value: _MenuAction.revision,
                child: ListTile(
                  leading: const Icon(Icons.flash_on_rounded),
                  title: Text(l10n.quickRevision),
                ),
              ),
              PopupMenuItem(
                value: _MenuAction.flashcards,
                child: ListTile(
                  leading: const Icon(Icons.style_rounded),
                  title: Text(l10n.flashcards),
                ),
              ),
              PopupMenuItem(
                value: _MenuAction.delete,
                child: ListTile(
                  leading: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                  ),
                  title: Text(l10n.noteDelete),
                ),
              ),
            ],
          ),
        ],
        bottom: _busy
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(minHeight: 2),
              )
            : null,
      ),
      bottomNavigationBar: widget.bottomBar,
      body: SafeArea(
        top: false,
        child: NoteDocument(
          title: note.topicName,
          sections: sections,
          banner: widget.banner,
          // Learning path (Mark as completed / next topic) after the notes,
          // so reading is not interrupted; the feature itself is unchanged.
          footer: NotePathPanel(note: note),
        ),
      ),
    );
  }
}

/// The notes as one continuous, full-width reading page: the title, then
/// every section as a numbered heading followed by its content — no cards,
/// nothing to expand. Used for saved notes and for notes being written.
class NoteDocument extends StatelessWidget {
  const NoteDocument({
    super.key,
    required this.sections,
    this.title,
    this.banner,
    this.header,
    this.footer,
    this.controller,
  });

  final List<NoteSec> sections;

  /// Live notes: keeps the reading position while sections are appended.
  final ScrollController? controller;

  /// Shown after the last section (e.g. learning-path actions).
  final Widget? footer;
  final String? title;
  final Widget? banner;

  /// Extra widget above the title (e.g. "being written" label).
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      key: const Key('noteDocument'),
      controller: controller,
      child: ResponsiveCenter(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.md,
          AppSpacing.page,
          AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?header,
            if (title case final t? when t.isNotEmpty)
              Semantics(
                header: true,
                child: Text(t, style: theme.textTheme.headlineSmall),
              ),
            if (banner case final b?) ...[
              const SizedBox(height: AppSpacing.xs),
              b,
            ],
            for (final (i, sec) in sections.indexed) ...[
              SizedBox(height: i == 0 ? AppSpacing.md : AppSpacing.xl),
              NoteSectionHeading(
                key: ValueKey('sec_${sec.id}'),
                number: i + 1,
                section: sec,
              ),
              const SizedBox(height: AppSpacing.sm),
              ...sec.body,
            ],
            if (footer case final f?) ...[
              const SizedBox(height: AppSpacing.xl),
              f,
            ],
          ],
        ),
      ),
    );
  }
}

/// "3. Examples" — a section heading with its accent colour and a rule.
class NoteSectionHeading extends StatelessWidget {
  const NoteSectionHeading({
    super.key,
    required this.number,
    required this.section,
  });

  final int number;
  final NoteSec section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(section.icon, color: section.color, size: 22),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  '$number. ${section.title}',
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Divider(height: 1, color: section.color.withValues(alpha: 0.4)),
        ],
      ),
    );
  }
}

class _PersonalNoteSheet extends StatefulWidget {
  const _PersonalNoteSheet({required this.initial});
  final String initial;

  @override
  State<_PersonalNoteSheet> createState() => _PersonalNoteSheetState();
}

class _PersonalNoteSheetState extends State<_PersonalNoteSheet> {
  late final _ctl = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.page,
        0,
        AppSpacing.page,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.personalNote,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _ctl,
            autofocus: true,
            minLines: 4,
            maxLines: 10,
            maxLength: 5000,
            decoration: InputDecoration(hintText: l10n.personalNoteHint),
          ),
          const SizedBox(height: AppSpacing.xs),
          FilledButton(
            onPressed: () => Navigator.pop(context, _ctl.text),
            child: Text(l10n.noteSave),
          ),
        ],
      ),
    );
  }
}
