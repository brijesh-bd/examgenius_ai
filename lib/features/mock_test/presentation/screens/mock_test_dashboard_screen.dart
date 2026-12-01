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
    void setup(MockKind k) => context.push(AppRoutes.mockSetup, extra: k);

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
        Text(
          l10n.mockAvailable(dash.totalAvailable),
          style: AppTextStyles.bodySmall,
        ),
        const SizedBox(height: 12),
        if (dash.totalAvailable == 0) ...[
          StateMessage(
            icon: Icons.inventory_2_outlined,
            title: l10n.mockNoQuestionsYet,
            actionLabel: l10n.mockGeneratePractice,
            onAction: () => context.push(
              AppRoutes.syllabus.replaceFirst(':examId', dash.examId),
            ),
          ),
          const SizedBox(height: 16),
        ],
        SectionHeader(title: l10n.mockFullLength),
        const SizedBox(height: 8),
        if (dash.patterns.isEmpty)
          _Notice(text: l10n.mockNoPattern)
        else
          for (final p in dash.patterns) ...[
            _PatternCard(pattern: p, scope: scope),
            const SizedBox(height: 12),
          ],
        const SizedBox(height: 8),
        MockKindTile(
          icon: Icons.menu_book_rounded,
          color: AppColors.primary,
          title: l10n.mockSubjectWise,
          subtitle: l10n.mockSubjectWiseSub,
          onTap: () => setup(MockKind.subject),
        ),
        const SizedBox(height: 10),
        MockKindTile(
          icon: Icons.bookmark_outline_rounded,
          color: AppColors.success,
          title: l10n.mockChapterWise,
          subtitle: l10n.mockChapterWiseSub,
          onTap: () => setup(MockKind.chapter),
        ),
        const SizedBox(height: 10),
        MockKindTile(
          icon: Icons.tune_rounded,
          color: AppColors.secondary,
          title: l10n.mockCustom,
          subtitle: l10n.mockCustomSub,
          onTap: () => setup(MockKind.custom),
        ),
        if (dash.recent.isNotEmpty) ...[
          const SizedBox(height: 24),
          SectionHeader(
            title: l10n.mockRecent,
            action: l10n.mockHistory,
            onAction: () => context.go(
              '${AppRoutes.savedPractice}/${AppRoutes.libraryCategory.replaceFirst(':category', dash.categoryId)}',
            ),
          ),
          const SizedBox(height: 8),
          for (final s in dash.recent) _RecentTile(set: s),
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

/// One full-length pattern: totals, marking, sections with availability.
class _PatternCard extends ConsumerWidget {
  const _PatternCard({required this.pattern, required this.scope});
  final ExamPattern pattern;
  final MockScope scope;

  Future<void> _start(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.mockFullConfirmTitle),
        content: Text(
          l10n.mockFullConfirmBody(
            pattern.totalQuestions ?? 0,
            pattern.durationMinutes ?? 0,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l10n.mockCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(l10n.mockStartTest),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final s = await ref
        .read(mockStartProvider.notifier)
        .start(
          MockStartRequest(
            examId: scope.examId,
            kind: MockKind.full,
            language: scope.language,
            patternId: pattern.id,
          ),
        );
    if (!context.mounted) return;
    if (s != null) {
      openMockTest(context, s);
    } else if (ref.read(mockStartProvider).error case final e?) {
      await showMockStartError(context, e, allowPartial: false);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final p = pattern;
    final note = switch (p.unavailableReason) {
      null => p.ready ? null : l10n.mockPatternNotReady,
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
                Expanded(child: Text(p.stage, style: AppTextStyles.labelBold)),
                if (p.available)
                  const Icon(
                    Icons.verified_rounded,
                    color: AppColors.success,
                    size: 20,
                  ),
              ],
            ),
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
            const SizedBox(height: 10),
            for (final s in p.sections)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Icon(
                      s.enough
                          ? Icons.check_circle_rounded
                          : Icons.error_outline_rounded,
                      size: 16,
                      color: s.enough ? AppColors.success : AppColors.secondary,
                    ),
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
                      l10n.mockSectionLine(s.questions, s.available),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            if (note != null) ...[
              const SizedBox(height: 8),
              _Notice(text: note),
            ],
            if (p.sourceNote.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                l10n.mockPatternSource(p.sourceNote),
                style: AppTextStyles.caption.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: p.ready ? () => _start(context, ref) : null,
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(l10n.mockStartTest),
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

class _RecentTile extends StatelessWidget {
  const _RecentTile({required this.set});
  final LibrarySet set;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final st = set.stats;
    final kind = MockKind.fromJson(set.mockKind);
    final score = st.latestScore == null
        ? l10n.mockNotAttempted
        : l10n.mockScore(
            marksText(st.latestScore!),
            marksText(st.latestMaxScore ?? 0),
          );
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(mockKindTitle(l10n, kind), style: AppTextStyles.labelBold),
        subtitle: Text(
          '${DateFormat.yMMMd().format(set.createdAt)} · '
          '${l10n.questionsCount(set.questionCount)} · $score',
        ),
        trailing: TextButton(
          onPressed: () => context.push(
            AppRoutes.libraryPractice,
            extra: LibrarySetSource(set.id, examName: set.examName),
          ),
          child: Text(l10n.mockRetake),
        ),
      ),
    );
  }
}
