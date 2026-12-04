import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/api_error_text.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../dashboard/presentation/providers/dashboard_providers.dart';
import '../../../library/domain/library_models.dart';
import '../../../practice_test/domain/practice_models.dart';
import '../../domain/mock_test_models.dart';
import '../providers/mock_setup_controller.dart';
import '../providers/mock_test_providers.dart';
import '../widgets/mock_widgets.dart';
import '../../../library/presentation/providers/library_providers.dart';
import 'mock_instructions_screen.dart';
import 'mock_result_screen.dart';

/// Universal Mock Test dashboard: one screen for every exam in the catalog.
/// Exam + language selectors, the four test types, resume, recent tests.
class MockTestDashboardScreen extends ConsumerWidget {
  const MockTestDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scope = ref.watch(mockScopeProvider);
    final dash = ref.watch(mockDashboardProvider(scope));
    final starting = ref.watch(mockStartProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.mockTests)),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: () => ref.refresh(mockDashboardProvider(scope).future),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                ResponsiveCenter(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _ScopeSelectors(),
                      const SizedBox(height: 16),
                      dash.when(
                        loading: () => const Column(
                          children: [
                            Skeleton(height: 72),
                            SizedBox(height: 12),
                            Skeleton(height: 160),
                            SizedBox(height: 12),
                            Skeleton(height: 72),
                          ],
                        ),
                        error: (e, _) => StateMessage(
                          icon: Icons.wifi_off_rounded,
                          title: apiErrorText(l10n, e),
                          actionLabel: l10n.retry,
                          onAction: () =>
                              ref.invalidate(mockDashboardProvider(scope)),
                        ),
                        data: (d) => _DashboardBody(dash: d, scope: scope),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (starting)
            Positioned.fill(
              child: ColoredBox(
                color: AppColors.headline.withValues(alpha: 0.35),
                child: Center(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 16),
                          Text(l10n.mockStarting, style: AppTextStyles.label),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Exam (from the catalog — never hardcoded) and language.
class _ScopeSelectors extends ConsumerWidget {
  const _ScopeSelectors();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scope = ref.watch(mockScopeProvider);
    final catalog = ref.watch(examCatalogProvider).value ?? const [];
    final exams = [for (final c in catalog) ...c.exams];
    final known = exams.any((e) => e.id == scope.examId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          key: ValueKey('exam-${scope.examId}-${exams.length}'),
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
            if (id != null) ref.read(mockScopeProvider.notifier).setExam(id);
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
                onSelectionChanged: (v) =>
                    ref.read(mockScopeProvider.notifier).setLanguage(v.first),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DashboardBody extends ConsumerWidget {
  const _DashboardBody({required this.dash, required this.scope});
  final MockDashboard dash;
  final MockScope scope;

  Future<void> _resume(BuildContext context, WidgetRef ref) async {
    final s = await ref
        .read(mockStartProvider.notifier)
        .resume(dash.activeSessionId!);
    if (!context.mounted) return;
    if (s != null) {
      openMockTest(context, s);
    } else {
      final e = ref.read(mockStartProvider).error;
      if (e != null) await showMockStartError(context, e, allowPartial: false);
      ref.invalidate(mockDashboardProvider(scope));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (dash.activeSessionId != null) ...[
          Card(
            margin: EdgeInsets.zero,
            color: AppColors.accent.withValues(alpha: 0.08),
            // Not a ListTile: the theme's full-width buttons can't be a
            // ListTile trailing (layout assertion → blank, frozen page).
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.play_circle_outline_rounded,
                        color: AppColors.accent,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.mockResumeTitle,
                              style: AppTextStyles.labelBold,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.mockResumeBody,
                              style: AppTextStyles.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => _resume(context, ref),
                    child: Text(l10n.mockResume),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        // Mock tests come only from admin-published papers; availability
        // never depends on the student generating Practice questions.
        SectionHeader(title: l10n.mockFullLength),
        const SizedBox(height: 8),
        if (dash.patterns.isEmpty)
          _Notice(text: l10n.mockNoPattern)
        else
          _StagePatterns(
            key: ValueKey('stages-${dash.examId}'),
            dash: dash,
            scope: scope,
          ),
        const SizedBox(height: 4),
        // Mock Tests are full-length only; sectional practice lives in Practice.
        _Notice(text: l10n.mockFullOnlyNote),
        if (dash.recent.isNotEmpty) ...[
          const SizedBox(height: 24),
          SectionHeader(title: l10n.mockLatestPerformance),
          const SizedBox(height: 8),
          _RecentTile(set: dash.recent.first, highlight: true),
        ],
        if (dash.recent.length > 1) ...[
          const SizedBox(height: 24),
          SectionHeader(
            title: l10n.mockRecent,
            action: l10n.mockHistory,
            onAction: () => context.go(
              '${AppRoutes.savedPractice}/${AppRoutes.libraryCategory.replaceFirst(':category', dash.categoryId)}',
            ),
          ),
          const SizedBox(height: 8),
          for (final s in dash.recent.skip(1)) _RecentTile(set: s),
        ],
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.secondary.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.info_outline_rounded,
          color: AppColors.secondary,
          size: 20,
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: AppTextStyles.bodySmall)),
      ],
    ),
  );
}

/// Stage / paper chips (only the stages this exam has) and the selected
/// stage's full-length test card.
class _StagePatterns extends StatefulWidget {
  const _StagePatterns({super.key, required this.dash, required this.scope});
  final MockDashboard dash;
  final MockScope scope;

  @override
  State<_StagePatterns> createState() => _StagePatternsState();
}

class _StagePatternsState extends State<_StagePatterns> {
  late String _selected = (widget.dash.patterns.firstWhere(
    (p) => p.papers.isNotEmpty,
    orElse: () => widget.dash.patterns.firstWhere(
      (p) => p.available,
      orElse: () => widget.dash.patterns.first,
    ),
  )).id;

  @override
  Widget build(BuildContext context) {
    final patterns = widget.dash.patterns;
    final pattern = patterns.firstWhere(
      (p) => p.id == _selected,
      orElse: () => patterns.first,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (patterns.length > 1) ...[
          Text(context.l10n.mockSelectStage, style: AppTextStyles.label),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in patterns)
                ChoiceChip(
                  label: Text(p.stage),
                  selected: p.id == pattern.id,
                  onSelected: (_) => setState(() => _selected = p.id),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        _PatternCard(
          pattern: pattern,
          scope: widget.scope,
          examName: widget.dash.examName,
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

/// One full-length pattern: totals, marking, sections with availability,
/// verification evidence. Start opens the instructions screen.
class _PatternCard extends ConsumerWidget {
  const _PatternCard({
    required this.pattern,
    required this.scope,
    required this.examName,
  });
  final ExamPattern pattern;
  final MockScope scope;
  final String examName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final p = pattern;
    final note = switch (p.unavailableReason) {
      null => null,
      'UNMAPPED_SECTION' => l10n.mockPatternUnmapped,
      'MARKING_NOT_VERIFIED' => l10n.mockMarkingUnverified,
      _ => l10n.mockPatternUnverified,
    };
    final marking = {
      for (final s in p.sections)
        l10n.mockMarking(
          marksText(s.marksPerQuestion),
          marksText(s.negativePerQuestion),
        ),
    };
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.assignment_rounded,
                  color: AppColors.mockTests,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '$examName · ${p.stage}',
                    style: AppTextStyles.labelBold,
                  ),
                ),
                if (p.available)
                  Icon(
                    Icons.verified_rounded,
                    color: AppColors.success,
                    size: 20,
                    semanticLabel: l10n.mockTestsAvailable,
                  ),
              ],
            ),
            if (!p.available) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Chip(
                  avatar: const Icon(Icons.hourglass_top_rounded, size: 16),
                  label: Text(l10n.mockPatternUnderVerification),
                ),
              ),
            ],
            if (p.totalQuestions != null && p.durationMinutes != null) ...[
              const SizedBox(height: 6),
              Text(
                l10n.mockPatternLine(
                  p.totalQuestions!,
                  p.durationMinutes!,
                  marksText(p.totalMarks ?? 0),
                ),
                style: AppTextStyles.bodySmall,
              ),
            ],
            if (p.available && marking.isNotEmpty)
              Text(
                marking.join(' · '),
                style: AppTextStyles.caption.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            if (p.available)
              Text(
                p.sectionalTiming
                    ? l10n.mockSectionalTiming
                    : l10n.mockOverallTiming,
                style: AppTextStyles.caption.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            const SizedBox(height: 10),
            for (final s in p.sections)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    const Icon(Icons.subject_rounded, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.name,
                        style: AppTextStyles.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      l10n.mockSectionQuestions(s.questions),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            if (note != null) ...[
              const SizedBox(height: 8),
              _Notice(text: note),
            ],
            if (p.available && p.sourceTitle != null) ...[
              const SizedBox(height: 8),
              Text(
                l10n.mockVerifiedSource(p.sourceTitle!, p.verifiedOn ?? '—'),
                style: AppTextStyles.caption.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            if (p.available) ...[
              const SizedBox(height: 16),
              Text(l10n.mockPapersTitle, style: AppTextStyles.labelBold),
              const SizedBox(height: 8),
              if (p.papers.isEmpty)
                KeyedSubtree(
                  key: const ValueKey('mock-no-papers'),
                  child: _Notice(text: l10n.mockNoPapers),
                )
              else
                for (final paper in p.papers)
                  _PaperTile(
                    paper: paper,
                    pattern: p,
                    scope: scope,
                    examName: examName,
                  ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One published paper: totals, my attempt status and the next action.
class _PaperTile extends ConsumerWidget {
  const _PaperTile({
    required this.paper,
    required this.pattern,
    required this.scope,
    required this.examName,
  });
  final MockPaper paper;
  final ExamPattern pattern;
  final MockScope scope;
  final String examName;

  void _instructions(BuildContext context) => context.push(
    AppRoutes.mockInstructions,
    extra: MockInstructionsArgs(
      pattern: pattern,
      examId: scope.examId,
      examName: examName,
      language: paper.language,
      paper: paper,
    ),
  );

  Future<void> _resume(BuildContext context, WidgetRef ref) async {
    final s = await ref
        .read(mockStartProvider.notifier)
        .resume(paper.sessionId!);
    if (!context.mounted) return;
    if (s != null) {
      openMockTest(context, s);
    } else {
      final e = ref.read(mockStartProvider).error;
      if (e != null) await showMockStartError(context, e, allowPartial: false);
      ref.invalidate(mockDashboardProvider(scope));
    }
  }

  Future<void> _result(BuildContext context, WidgetRef ref) async {
    try {
      final result = await ref
          .read(libraryRepositoryProvider)
          .fetchResult(paper.resultId!);
      if (!context.mounted) return;
      context.push(AppRoutes.mockResult, extra: MockResultArgs(result: result));
    } on Object catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(apiErrorText(context.l10n, e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final (label, color) = switch (paper.status) {
      PaperAttemptStatus.notAttempted => (
        l10n.mockNotAttempted,
        scheme.onSurfaceVariant,
      ),
      PaperAttemptStatus.inProgress => (l10n.mockInProgress, AppColors.accent),
      PaperAttemptStatus.expired => (l10n.mockExpired, AppColors.secondary),
      PaperAttemptStatus.completed => (l10n.mockCompleted, AppColors.success),
    };
    const compact = Size(0, 44);
    final actions = switch (paper.status) {
      PaperAttemptStatus.notAttempted => [
        FilledButton.icon(
          key: ValueKey('mock-paper-start-${paper.id}'),
          style: FilledButton.styleFrom(minimumSize: compact),
          onPressed: () => _instructions(context),
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(l10n.mockStartTest),
        ),
      ],
      // Expired = time over but not yet submitted: opening it auto-submits.
      PaperAttemptStatus.inProgress || PaperAttemptStatus.expired => [
        FilledButton.icon(
          key: ValueKey('mock-paper-resume-${paper.id}'),
          style: FilledButton.styleFrom(minimumSize: compact),
          onPressed: paper.sessionId == null
              ? null
              : () => _resume(context, ref),
          icon: const Icon(Icons.play_circle_outline_rounded),
          label: Text(
            paper.status == PaperAttemptStatus.expired
                ? l10n.mockFinish
                : l10n.mockResume,
          ),
        ),
      ],
      PaperAttemptStatus.completed => [
        FilledButton(
          key: ValueKey('mock-paper-result-${paper.id}'),
          style: FilledButton.styleFrom(minimumSize: compact),
          onPressed: paper.resultId == null
              ? null
              : () => _result(context, ref),
          child: Text(l10n.mockViewResult),
        ),
        OutlinedButton(
          key: ValueKey('mock-paper-retake-${paper.id}'),
          style: OutlinedButton.styleFrom(minimumSize: compact),
          onPressed: () => _instructions(context),
          child: Text(l10n.mockRetake),
        ),
      ],
    };
    return Container(
      key: ValueKey('mock-paper-${paper.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(paper.title, style: AppTextStyles.labelBold),
          const SizedBox(height: 4),
          Text(
            l10n.mockPatternLine(
              paper.totalQuestions,
              paper.durationMinutes,
              marksText(paper.totalMarks ?? 0),
            ),
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 4),
          Text(
            [
              paper.language == 'hi' ? l10n.hindi : l10n.english,
              label,
            ].join(' · '),
            style: AppTextStyles.caption.copyWith(color: color),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: actions),
        ],
      ),
    );
  }
}

class _RecentTile extends ConsumerWidget {
  const _RecentTile({required this.set, this.highlight = false});
  final LibrarySet set;
  final bool highlight;

  /// Latest submitted attempt → the mock scorecard (from the Library).
  Future<void> _viewResult(BuildContext context, WidgetRef ref) async {
    final id = set.stats.latestResultId;
    if (id == null) return;
    try {
      final result = await ref.read(libraryRepositoryProvider).fetchResult(id);
      if (!context.mounted) return;
      context.push(AppRoutes.mockResult, extra: MockResultArgs(result: result));
    } on Object catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(apiErrorText(context.l10n, e))));
    }
  }

  /// Retake = a NEW attempt on the same questions; earlier results stay.
  Future<void> _retake(BuildContext context, WidgetRef ref) async {
    if (MockKind.fromJson(set.mockKind) != MockKind.full) {
      context.push(
        AppRoutes.libraryPractice,
        extra: LibrarySetSource(set.id, examName: set.examName),
      );
      return;
    }
    try {
      final s = await ref.read(libraryRepositoryProvider).startSet(set.id);
      if (!context.mounted) return;
      openMockTest(context, s);
    } on Object catch (e) {
      if (!context.mounted) return;
      await showMockStartError(context, e, allowPartial: false);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final st = set.stats;
    final kind = MockKind.fromJson(set.mockKind);
    final score = st.latestScore == null
        ? l10n.mockNotAttempted
        : l10n.mockScore(
            marksText(st.latestScore!),
            marksText(st.latestMaxScore ?? 0),
          );
    final accuracy = st.latestAccuracy == null
        ? null
        : '${l10n.mockAccuracy} ${st.latestAccuracy!.toStringAsFixed(0)}%';
    const small = Size(0, 44);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: highlight ? AppColors.primary.withValues(alpha: 0.06) : null,
      // Not a ListTile with button trailing (theme's full-width buttons).
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${set.examName} · ${mockKindTitle(l10n, kind)}',
              style: AppTextStyles.labelBold,
            ),
            const SizedBox(height: 2),
            Text(
              [
                DateFormat.yMMMd().format(set.createdAt),
                l10n.questionsCount(set.questionCount),
                score,
                ?accuracy,
              ].join(' · '),
              style: AppTextStyles.bodySmall,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (st.latestResultId != null)
                  TextButton(
                    style: TextButton.styleFrom(minimumSize: small),
                    onPressed: () => _viewResult(context, ref),
                    child: Text(l10n.mockViewResult),
                  ),
                TextButton(
                  style: TextButton.styleFrom(minimumSize: small),
                  onPressed: () => _retake(context, ref),
                  child: Text(l10n.mockRetake),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
