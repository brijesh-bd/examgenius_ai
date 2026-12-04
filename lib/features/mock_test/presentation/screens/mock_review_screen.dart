import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../practice_test/domain/practice_result.dart';
import '../../../practice_test/presentation/widgets/review_question_card.dart';
import '../widgets/mock_widgets.dart';

/// Question-wise answer review after submission: one question at a time,
/// filters (all / incorrect / unattempted / correct), Previous / Next, the
/// subject and topic, and the marks this answer earned.
class MockReviewScreen extends StatefulWidget {
  const MockReviewScreen({super.key, required this.result});
  final PracticeResult? result;

  @override
  State<MockReviewScreen> createState() => _MockReviewScreenState();
}

class _MockReviewScreenState extends State<MockReviewScreen> {
  ReviewFilter _filter = ReviewFilter.all;
  int _pos = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = widget.result;
    if (r == null) {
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
    final items = _filter.apply(r.reviews);
    final pos = items.isEmpty ? 0 : _pos.clamp(0, items.length - 1);
    String label(ReviewFilter f) => switch (f) {
      ReviewFilter.all => l10n.filterAll,
      ReviewFilter.correct => l10n.statusCorrect,
      ReviewFilter.incorrect => l10n.statusIncorrect,
      ReviewFilter.unattempted => l10n.statusUnattempted,
    };
    const order = [
      ReviewFilter.all,
      ReviewFilter.incorrect,
      ReviewFilter.unattempted,
      ReviewFilter.correct,
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.mockViewReview)),
      body: Column(
        children: [
          ResponsiveCenter(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final f in order)
                  ChoiceChip(
                    key: ValueKey('review-filter-${f.name}'),
                    label: Text(
                      l10n.filterWithCount(label(f), f.apply(r.reviews).length),
                    ),
                    selected: _filter == f,
                    onSelected: (_) => setState(() {
                      _filter = f;
                      _pos = 0;
                    }),
                  ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? StateMessage(
                    icon: Icons.filter_alt_off_outlined,
                    title: l10n.filterAll,
                  )
                : ListView(
                    padding: const EdgeInsets.only(bottom: 16),
                    children: [
                      ResponsiveCenter(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _MetaLine(review: items[pos].$2),
                            const SizedBox(height: 8),
                            ReviewQuestionCard(
                              key: ValueKey(
                                'review-${items[pos].$2.questionId}',
                              ),
                              number: items[pos].$1,
                              review: items[pos].$2,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
          if (items.isNotEmpty)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: const ValueKey('review-previous'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                        ),
                        onPressed: pos > 0
                            ? () => setState(() => _pos = pos - 1)
                            : null,
                        child: Text(l10n.mockPrevious),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '${pos + 1} / ${items.length}',
                        style: AppTextStyles.labelBold,
                      ),
                    ),
                    Expanded(
                      child: FilledButton(
                        key: const ValueKey('review-next'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 48),
                        ),
                        onPressed: pos < items.length - 1
                            ? () => setState(() => _pos = pos + 1)
                            : null,
                        child: Text(l10n.mockNext),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Subject · topic and marks awarded for this answer.
class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.review});
  final QuestionReview review;

  @override
  Widget build(BuildContext context) {
    final r = review;
    final awarded = r.marksAwarded;
    final color = awarded == null || awarded == 0
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : (awarded > 0 ? AppColors.success : AppColors.error);
    return Row(
      children: [
        Expanded(
          child: Text(
            [?r.subjectName, r.topicName].join(' · '),
            style: AppTextStyles.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (awarded != null)
          Text(
            awarded > 0
                ? '+${marksText(awarded)}'
                : (awarded < 0 ? '−${marksText(-awarded)}' : '0'),
            key: const ValueKey('review-marks'),
            style: AppTextStyles.labelBold.copyWith(color: color),
          ),
      ],
    );
  }
}
