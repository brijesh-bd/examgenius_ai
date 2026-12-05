import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_error_text.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../practice_test/domain/practice_models.dart';
import '../../../practice_test/domain/practice_result.dart';
import '../../../practice_test/presentation/widgets/result_charts.dart';
import '../../../quick_revision/domain/revision_models.dart';
import '../../domain/mock_test_models.dart';
import '../providers/mock_test_providers.dart';
import '../widgets/mock_widgets.dart';
import 'mock_exam_screen.dart' show formatHms;

/// Route `extra` of the mock scorecard: the scored result and its session.
class MockResultArgs {
  const MockResultArgs({required this.result, this.session});
  final PracticeResult result;

  /// The attempt's session (exam, pattern, time limit); null from history.
  final PracticeSession? session;
}

/// Marks earned by correct answers and lost to negative marking, from the
/// server's per-question review (the final score itself is the server's).
({double gained, double lost}) _marksSplit(PracticeResult r) {
  var gained = 0.0, lost = 0.0;
  for (final q in r.reviews) {
    final a = q.marksAwarded;
    if (a == null) continue;
    if (a > 0) gained += a;
    if (a < 0) lost -= a;
  }
  return (gained: gained, lost: lost);
}

/// Full-length mock scorecard: totals, marking split, charts, section-wise
/// analysis, performance analysis (AI or rule-based) and Quick Revision.
class MockResultScreen extends ConsumerWidget {
  const MockResultScreen({super.key, required this.args});
  final MockResultArgs? args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final a = args;
    if (a == null) {
      return Scaffold(
        appBar: AppBar(),
        body: StateMessage(
          icon: Icons.error_outline_rounded,
          title: l10n.mockNoAttemptYet,
          actionLabel: l10n.mockBackToMocks,
          onAction: () => context.go(AppRoutes.mockTests),
        ),
      );
    }
    final r = a.result;
    final split = _marksSplit(r);
    final attempted = r.correct + r.incorrect;
    final limit = a.session?.timeLimit;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.mockResultTitle),
        leading: IconButton(
          tooltip: l10n.mockBackToMocks,
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.go(AppRoutes.mockTests),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          ResponsiveCenter(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ScoreHeader(result: r, session: a.session),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, c) {
                    final cols = c.maxWidth >= 600 ? 4 : 2;
                    final tiles = [
                      (
                        Icons.edit_note_rounded,
                        '$attempted / ${r.total}',
                        l10n.mockAttempted,
                        AppColors.primary,
                      ),
                      (
                        Icons.check_circle_rounded,
                        '${r.correct}',
                        l10n.mockCorrect,
                        AppColors.success,
                      ),
                      (
                        Icons.cancel_rounded,
                        '${r.incorrect}',
                        l10n.mockIncorrect,
                        AppColors.error,
                      ),
                      (
                        Icons.radio_button_unchecked_rounded,
                        '${r.unattempted}',
                        l10n.mockUnattempted,
                        AppColors.textMuted,
                      ),
                      (
                        Icons.add_circle_outline_rounded,
                        '+${marksText(split.gained)}',
                        l10n.mockMarksObtained,
                        AppColors.success,
                      ),
                      (
                        Icons.remove_circle_outline_rounded,
                        '−${marksText(split.lost)}',
                        l10n.mockNegativeMarks,
                        AppColors.error,
                      ),
                      (
                        Icons.star_outline_rounded,
                        marksText(r.maxScore),
                        l10n.mockMaxMarks,
                        AppColors.accent,
                      ),
                      (
                        Icons.timer_outlined,
                        formatHms(r.timeTaken),
                        l10n.mockTimeTaken,
                        AppColors.secondary,
                      ),
                    ];
                    return GridView.count(
                      crossAxisCount: cols,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: cols == 4 ? 1.4 : 1.6,
                      children: [
                        for (final (icon, value, label, color) in tiles)
                          ScoreStatCard(
                            icon: icon,
                            value: value,
                            label: label,
                            color: color,
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                AnswerBreakdownBar(result: r),
                if (limit != null && limit > Duration.zero) ...[
                  const SizedBox(height: 16),
                  _TimeUse(taken: r.timeTaken, limit: limit),
                ],
                if (r.subjectStats.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  SectionHeader(title: l10n.mockSectionAnalysis),
                  const SizedBox(height: 8),
                  for (final s in r.subjectStats) _SectionCard(stat: s),
                ],
                const SizedBox(height: 24),
                _AnalysisSection(
                  resultId: r.resultId,
                  language: a.session?.mock?.language ?? 'en',
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  key: const ValueKey('mock-open-review'),
                  label: l10n.mockViewReview,
                  icon: Icons.fact_check_outlined,
                  onPressed: () => context.push(AppRoutes.mockReview, extra: r),
                ),
                const SizedBox(height: 10),
                if (a.session?.setId != null)
                  OutlinedButton.icon(
                    onPressed: () => _retake(context, ref, a.session!.setId!),
                    icon: const Icon(Icons.replay_rounded),
                    label: Text(l10n.mockRetake),
                  ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => context.go(AppRoutes.mockTests),
                  child: Text(l10n.mockBackToMocks),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// A new attempt on the same set; this result stays in the history.
  Future<void> _retake(
    BuildContext context,
    WidgetRef ref,
    String setId,
  ) async {
    try {
      final s = await ref.read(libraryRepositoryProvider).startSet(setId);
      if (!context.mounted) return;
      context.pushReplacement(
        s.mock?.kind == MockKind.full ? AppRoutes.mockExam : AppRoutes.mockTest,
        extra: s.mock?.kind == MockKind.full ? s : PreparedSource(s),
      );
    } on Object catch (e) {
      if (!context.mounted) return;
      await showMockStartError(context, e, allowPartial: false);
    }
  }
}

class _ScoreHeader extends StatelessWidget {
  const _ScoreHeader({required this.result, required this.session});
  final PracticeResult result;
  final PracticeSession? session;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = result;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [r.examName, ?session?.mock?.stage].join(' · '),
                  style: AppTextStyles.label.copyWith(color: AppColors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.mockFinalScore,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.white,
                  ),
                ),
                Text(
                  '${marksText(r.score)} / ${marksText(r.maxScore)}',
                  key: const ValueKey('mock-final-score'),
                  style: AppTextStyles.h1.copyWith(color: AppColors.white),
                ),
                const SizedBox(height: 6),
                Chip(
                  visualDensity: VisualDensity.compact,
                  avatar: Icon(
                    r.autoSubmitted
                        ? Icons.timer_off_outlined
                        : Icons.task_alt_rounded,
                    size: 16,
                  ),
                  label: Text(
                    '${l10n.mockCompletion}: ${r.autoSubmitted ? l10n.mockCompletedAuto : l10n.mockCompletedManual}',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AccuracyRing(value: r.accuracy, onDark: true),
        ],
      ),
    );
  }
}

class _TimeUse extends StatelessWidget {
  const _TimeUse({required this.taken, required this.limit});
  final Duration taken;
  final Duration limit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final used = (taken.inSeconds / limit.inSeconds).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l10n.mockTimeTaken, style: AppTextStyles.label),
            ),
            Text(
              '${formatHms(taken)} / ${formatHms(limit)}',
              style: AppTextStyles.labelBold,
            ),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: used,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.stat});
  final SubjectStat stat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = stat;
    final attempted = s.correct + s.incorrect;
    final accuracy = attempted == 0 ? 0.0 : s.correct * 100 / attempted;
    final share = s.maxScore <= 0
        ? 0.0
        : (s.score / s.maxScore).clamp(0.0, 1.0);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.subjectName, style: AppTextStyles.labelBold),
            const SizedBox(height: 4),
            Text(
              l10n.mockSectionStats(
                attempted,
                s.total,
                s.correct,
                s.incorrect,
                s.total - attempted,
              ),
              style: AppTextStyles.bodySmall,
            ),
            Text(
              l10n.mockSectionMarks(
                marksText(s.score),
                marksText(s.maxScore),
                accuracy.toStringAsFixed(0),
              ),
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: share,
              minHeight: 6,
              borderRadius: BorderRadius.circular(6),
              color: share >= 0.6
                  ? AppColors.success
                  : (share >= 0.35 ? AppColors.warning : AppColors.error),
            ),
          ],
        ),
      ),
    );
  }
}

String insightText(AppLocalizations l10n, AnalysisInsight i) {
  final v = i.value == null ? '' : marksText(i.value!);
  return switch (i.code) {
    'LOW_ACCURACY' => l10n.mockInsLowAccuracy(v),
    'HIGH_ACCURACY' => l10n.mockInsHighAccuracy(v),
    'LOW_ATTEMPT_RATE' => l10n.mockInsLowAttempt(v),
    'NEGATIVE_MARKS' => l10n.mockInsNegative(v),
    'TIME_RAN_OUT' => l10n.mockInsTimeRanOut,
    'FINISHED_EARLY' => l10n.mockInsFinishedEarly(v),
    'NO_ATTEMPTS' => l10n.mockInsNoAttempts,
    _ => '',
  };
}

/// Performance analysis + Quick Revision recommendations. Loads separately:
/// a failure here shows a message and never hides or changes the score.
class _AnalysisSection extends ConsumerWidget {
  const _AnalysisSection({required this.resultId, required this.language});
  final String resultId;
  final String language;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final analysis = ref.watch(mockAnalysisProvider(resultId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.mockPerformanceAnalysis),
        const SizedBox(height: 8),
        analysis.when(
          loading: () => const Column(
            children: [
              Skeleton(height: 80),
              SizedBox(height: 8),
              Skeleton(height: 120),
            ],
          ),
          error: (e, _) => StateMessage(
            icon: Icons.insights_outlined,
            title: l10n.mockAnalysisUnavailable,
            body: apiErrorText(l10n, e),
            actionLabel: l10n.retry,
            onAction: () => ref.invalidate(mockAnalysisProvider(resultId)),
          ),
          data: (a) => _AnalysisBody(analysis: a, language: language),
        ),
      ],
    );
  }
}

class _AnalysisBody extends StatelessWidget {
  const _AnalysisBody({required this.analysis, required this.language});
  final MockAnalysis analysis;
  final String language;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = analysis;
    final scheme = Theme.of(context).colorScheme;
    String nameOf(String id) => a.subjects
        .firstWhere(
          (s) => s.subjectId == id,
          orElse: () => SubjectAnalysis(
            subjectId: id,
            subjectName: id,
            total: 0,
            attempted: 0,
            correct: 0,
            incorrect: 0,
            accuracy: 0,
            score: 0,
            maxScore: 0,
          ),
        )
        .subjectName;
    final insights = [for (final i in a.insights) insightText(l10n, i)]
        .where((t) => t.isNotEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (a.aiSummary != null)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        color: AppColors.accent,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.mockAiSummary,
                          style: AppTextStyles.labelBold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(a.aiSummary!, style: AppTextStyles.body),
                  for (final t in a.aiTips)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('• $t', style: AppTextStyles.bodySmall),
                    ),
                ],
              ),
            ),
          ),
        for (final t in insights)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.lightbulb_outline_rounded,
                  size: 18,
                  color: AppColors.warning,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(t, style: AppTextStyles.body)),
              ],
            ),
          ),
        if (a.strongSubjects.isNotEmpty || a.weakSubjects.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final id in a.strongSubjects)
                Chip(
                  avatar: const Icon(
                    Icons.trending_up_rounded,
                    size: 16,
                    color: AppColors.success,
                  ),
                  label: Text('${l10n.mockStrong}: ${nameOf(id)}'),
                ),
              for (final id in a.weakSubjects)
                Chip(
                  avatar: const Icon(
                    Icons.trending_down_rounded,
                    size: 16,
                    color: AppColors.error,
                  ),
                  label: Text('${l10n.mockWeak}: ${nameOf(id)}'),
                ),
            ],
          ),
        ],
        const SizedBox(height: 6),
        Text(
          l10n.mockRuleBased,
          style: AppTextStyles.caption.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        SectionHeader(title: l10n.mockRevisionTitle),
        const SizedBox(height: 8),
        if (a.recommendations.isEmpty)
          Text(l10n.mockNoWeakTopics, style: AppTextStyles.body)
        else
          for (final rec in a.recommendations)
            _RecommendationCard(rec: rec, examId: a.examId, language: language),
      ],
    );
  }
}

/// One weak topic → the existing Quick Revision / Study Notes / Practice.
class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({
    required this.rec,
    required this.examId,
    required this.language,
  });
  final RevisionRecommendation rec;
  final String? examId;
  final String language;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final exam = examId;
    const small = Size(0, 44);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(rec.topicName, style: AppTextStyles.labelBold),
            if (rec.subjectName != null)
              Text(rec.subjectName!, style: AppTextStyles.caption),
            const SizedBox(height: 4),
            Text(
              l10n.mockRevisionReason(
                rec.incorrect,
                rec.attempted,
                rec.accuracy.toStringAsFixed(0),
              ),
              style: AppTextStyles.bodySmall,
            ),
            if (exam != null)
              Wrap(
                spacing: 4,
                children: [
                  TextButton.icon(
                    style: TextButton.styleFrom(minimumSize: small),
                    onPressed: () => context.push(
                      AppRoutes.revisionRead,
                      extra: RevisionKey(
                        examId: exam,
                        itemId: rec.topicId,
                        language: language,
                        title: rec.topicName,
                      ),
                    ),
                    icon: const Icon(Icons.bolt_rounded),
                    label: Text(l10n.mockOpenRevision),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(minimumSize: small),
                    onPressed: () => context.push(
                      AppRoutes.notesCreateFor(exam, rec.topicId),
                    ),
                    icon: const Icon(Icons.menu_book_rounded),
                    label: Text(l10n.mockOpenNotes),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(minimumSize: small),
                    onPressed: () => context.push(
                      AppRoutes.syllabus.replaceFirst(':examId', exam),
                    ),
                    icon: const Icon(Icons.quiz_outlined),
                    label: Text(l10n.mockPractiseTopic),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
