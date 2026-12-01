import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/learn_models.dart';
import '../providers/learn_providers.dart';

String learnModeText(AppLocalizations l10n, LearnMode m) => switch (m) {
  LearnMode.chapter => l10n.learnModeChapter,
  LearnMode.subject => l10n.learnModeSubject,
  LearnMode.mixed => l10n.learnModeMixed,
  LearnMode.weak => l10n.learnModeWeak,
  LearnMode.wrong => l10n.learnModeWrong,
  LearnMode.bookmarked => l10n.learnModeBookmarked,
};

/// Stored easy / medium / hard shown as Easy / Intermediate / Advanced.
String learnDifficultyText(AppLocalizations l10n, String d) => switch (d) {
  'easy' => l10n.learnEasy,
  'medium' => l10n.learnIntermediate,
  'hard' => l10n.learnAdvanced,
  _ => l10n.learnMixed,
};

String percentText(double? v) => v == null ? '—' : '${(v * 100).round()}%';

class LearnLabel extends StatelessWidget {
  const LearnLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 8),
    child: Text(text, style: AppTextStyles.labelBold),
  );
}

/// Attempted / correct / incorrect / accuracy in one row.
class LearnStatsRow extends StatelessWidget {
  const LearnStatsRow({
    super.key,
    required this.attempted,
    required this.correct,
    required this.incorrect,
    required this.accuracy,
  });
  final int attempted;
  final int correct;
  final int incorrect;
  final double? accuracy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget cell(String label, String value, [Color? color]) => Expanded(
      child: Column(
        children: [
          Text(value, style: AppTextStyles.h3.copyWith(color: color)),
          Text(
            label,
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
    return Row(
      children: [
        cell(l10n.learnAttempted, '$attempted'),
        cell(l10n.learnCorrectLabel, '$correct', AppColors.success),
        cell(l10n.learnIncorrectLabel, '$incorrect', AppColors.error),
        cell(l10n.learnAccuracy, percentText(accuracy)),
      ],
    );
  }
}

/// Practice performance for the exam: totals, weak topics, subjects.
class LearnPerformanceCard extends ConsumerWidget {
  const LearnPerformanceCard({super.key, required this.examId});
  final String examId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final perf = ref.watch(learnPerformanceProvider(examId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.learnPerformance),
        perf.when(
          loading: () => const Skeleton(height: 72),
          error: (e, _) => const SizedBox.shrink(),
          data: (p) => p.attempts == 0
              ? Text(l10n.learnNoAttempts, style: AppTextStyles.bodySmall)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LearnStatsRow(
                      attempted: p.attempts,
                      correct: p.correct,
                      incorrect: p.incorrect,
                      accuracy: p.accuracy,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      [
                        l10n.learnBookmarkedCount(p.bookmarked),
                        l10n.learnFrequentlyWrong(p.frequentlyWrong),
                      ].join(' · '),
                      style: AppTextStyles.bodySmall,
                    ),
                    if (p.weakTopics.isNotEmpty) ...[
                      LearnLabel(l10n.learnWeakTopics),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final t in p.weakTopics)
                            Chip(label: Text(t.name)),
                        ],
                      ),
                    ],
                    for (final s in p.subjects)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: Text(s.name),
                        trailing: Text(
                          '${percentText(s.accuracy)} · ${s.correct}/${s.attempts}',
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// After an answer: status, correct answer, explanation, steps, formula,
/// concept, tip and why the other options are wrong.
class LearnFeedbackView extends StatelessWidget {
  const LearnFeedbackView({
    super.key,
    required this.feedback,
    required this.options,
  });
  final LearnFeedback feedback;
  final List<String> options;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final f = feedback;
    final color = f.correct ? AppColors.success : AppColors.error;
    Widget block(String title, String body) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.labelBold),
          const SizedBox(height: 2),
          Text(body, style: AppTextStyles.body),
        ],
      ),
    );
    final why = f.wrongReasons;
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                f.correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: color,
              ),
              const SizedBox(width: 8),
              Text(
                f.correct ? l10n.learnCorrect : l10n.learnIncorrect,
                style: AppTextStyles.labelBold.copyWith(color: color),
              ),
            ],
          ),
          if (!f.correct && f.correctIndex < options.length)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l10n.learnCorrectAnswer(
                  '${String.fromCharCode(65 + f.correctIndex)}. ${options[f.correctIndex]}',
                ),
                style: AppTextStyles.body,
              ),
            ),
          if (f.explanation.isNotEmpty)
            block(l10n.learnExplanation, f.explanation),
          if (f.steps.isNotEmpty)
            block(
              l10n.learnSteps,
              [for (final (i, s) in f.steps.indexed) '${i + 1}. $s'].join('\n'),
            ),
          if (f.formula?.isNotEmpty ?? false)
            block(l10n.learnFormula, f.formula!),
          if (f.concept?.isNotEmpty ?? false)
            block(l10n.learnConcept, f.concept!),
          if (f.tip?.isNotEmpty ?? false) block(l10n.learnTip, f.tip!),
          if (why != null && why.length == options.length)
            block(
              l10n.learnWhyWrong,
              [
                for (final (i, r) in why.indexed)
                  if (i != f.correctIndex && r.trim().isNotEmpty)
                    '${String.fromCharCode(65 + i)}. $r',
              ].join('\n'),
            ),
        ],
      ),
    );
  }
}
