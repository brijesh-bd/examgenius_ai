import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../practice_test/presentation/widgets/result_charts.dart';
import '../../../question_generator/presentation/widgets/generator_options.dart';
import '../../domain/library_models.dart';

/// One saved practice set: tinted header (category icon, exam, subjects,
/// topic chips), facts row (difficulty, questions, language), date + score,
/// then Review / Practice Again / History / Delete buttons.
class LibrarySetCard extends StatelessWidget {
  const LibrarySetCard({
    super.key,
    required this.set,
    required this.onReview,
    required this.onPracticeAgain,
    required this.onHistory,
    required this.onDelete,
    this.icon = Icons.menu_book_rounded,
    this.color = AppColors.accent,
  });

  final LibrarySet set;
  final VoidCallback onReview;
  final VoidCallback onPracticeAgain;
  final VoidCallback onHistory;
  final VoidCallback onDelete;

  /// Category icon and colour for the header tile.
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final s = set;
    final st = s.stats;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat.yMMMd(locale).add_jm().format(s.createdAt);
    const maxTopics = 3;
    final extra = s.topics.length - maxTopics;
    const radius = 20.0;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Header ─────────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.07),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(radius),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [color.withValues(alpha: 0.75), color],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: AppColors.white, size: 30),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.examName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelBold.copyWith(
                          fontSize: AppFontSizes.xl,
                          fontWeight: AppFontWeights.extraBold,
                        ),
                      ),
                      Text(
                        s.subjects.map((x) => x.name).join(' – '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      if (s.topics.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final t in s.topics.take(maxTopics))
                              _TopicChip(label: t.name, color: color),
                            if (extra > 0)
                              _TopicChip(
                                label: '+$extra',
                                color: color,
                                bold: true,
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          // ── Facts ──────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _DifficultyPill(
                      label: s.difficulty.label(l10n),
                      color: s.difficulty.color,
                    ),
                  ),
                ),
                Expanded(
                  child: _Fact(
                    icon: Icons.fact_check_outlined,
                    value: l10n.questionsShort(s.questionCount),
                    color: AppColors.primary,
                  ),
                ),
                Expanded(
                  child: _Fact(
                    icon: Icons.translate_rounded,
                    value: s.language == 'hi' ? l10n.hindi : l10n.english,
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
          ),
          // ── Date | Score ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _LabelledValue(
                      icon: Icons.edit_calendar_outlined,
                      iconColor: scheme.onSurfaceVariant,
                      label: l10n.setDateLabel,
                      value: date,
                    ),
                  ),
                  VerticalDivider(
                    width: 20,
                    color: scheme.outlineVariant,
                  ),
                  Expanded(
                    child: st.attempted
                        ? _LabelledValue(
                            icon: Icons.emoji_events_outlined,
                            iconColor: AppColors.secondary,
                            label: l10n.setScoreLabel,
                            value: l10n.scoreWithAttempts(
                              scoreText(st.latestScore ?? 0),
                              scoreText(st.latestMaxScore ?? 0),
                              st.attempts,
                            ),
                            valueColor: AppColors.libraryIndigo,
                          )
                        : _LabelledValue(
                            icon: Icons.emoji_events_outlined,
                            iconColor: scheme.onSurfaceVariant,
                            label: l10n.setScoreLabel,
                            value: l10n.notAttempted,
                          ),
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: scheme.outlineVariant),
          // ── Actions ────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _OutlineAction(
                        icon: Icons.assignment_turned_in_outlined,
                        label: l10n.reviewPractice,
                        color: AppColors.libraryIndigo,
                        onTap: onReview,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _OutlineAction(
                        icon: Icons.restart_alt_rounded,
                        label: l10n.practiceAgain,
                        color: AppColors.libraryIndigo,
                        onTap: onPracticeAgain,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _OutlineAction(
                        icon: Icons.history_rounded,
                        label: l10n.viewHistory,
                        color: AppColors.libraryIndigo,
                        onTap: onHistory,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _OutlineAction(
                        icon: Icons.delete_outline_rounded,
                        label: l10n.deletePractice,
                        color: AppColors.error,
                        onTap: onDelete,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopicChip extends StatelessWidget {
  const _TopicChip({
    required this.label,
    required this.color,
    this.bold = false,
  });

  final String label;
  final Color color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 220),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.caption.copyWith(
          color: Color.lerp(color, AppColors.headline, 0.35),
          fontWeight: bold ? AppFontWeights.bold : AppFontWeights.semiBold,
        ),
      ),
    );
  }
}

class _DifficultyPill extends StatelessWidget {
  const _DifficultyPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.signal_cellular_alt_rounded, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.labelBold.copyWith(
              color: Color.lerp(color, AppColors.headline, 0.3),
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.value, required this.color});

  final IconData icon;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: value,
      child: ExcludeSemantics(
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelBold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabelledValue extends StatelessWidget {
  const _LabelledValue({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 24, color: iconColor),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.label.copyWith(
                  fontSize: AppFontSizes.sm,
                  color: valueColor,
                  fontWeight: valueColor == null
                      ? AppFontWeights.medium
                      : AppFontWeights.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OutlineAction extends StatelessWidget {
  const _OutlineAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        minimumSize: const Size(0, 46),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        side: BorderSide(color: color.withValues(alpha: 0.45)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: AppTextStyles.label,
      ),
      icon: Icon(icon, size: 20),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
