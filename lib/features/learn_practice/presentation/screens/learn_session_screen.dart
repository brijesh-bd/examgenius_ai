import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../mock_test/domain/mock_test_models.dart' show ReportReason;
import '../../../mock_test/presentation/widgets/mock_widgets.dart'
    show reportReasonText;
import '../../../practice_test/presentation/widgets/question_visual_renderer.dart';
import '../providers/learn_providers.dart';
import '../widgets/learn_widgets.dart';

/// One learning session: answer → instant feedback → next. No timer, no
/// palette, no negative marking. The answer key arrives only after answering.
class LearnSessionScreen extends ConsumerWidget {
  const LearnSessionScreen({super.key, required this.sessionId});
  final String sessionId;

  Future<bool> _confirmExit(BuildContext context) async {
    final l10n = context.l10n;
    return await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: Text(l10n.learnExitTitle),
            content: Text(l10n.learnExitBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: Text(l10n.learnStay),
              ),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: () => Navigator.pop(c, true),
                child: Text(l10n.learnLeave),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _report(BuildContext context, LearnSessionController c) async {
    final l10n = context.l10n;
    final reason = await showModalBottomSheet<ReportReason>(
      context: context,
      builder: (s) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(l10n.reportQuestion, style: AppTextStyles.labelBold),
            ),
            for (final r in ReportReason.values)
              ListTile(
                title: Text(reportReasonText(l10n, r)),
                onTap: () => Navigator.pop(s, r),
              ),
          ],
        ),
      ),
    );
    if (reason == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await c.report(reason);
      messenger.showSnackBar(SnackBar(content: Text(l10n.reportSent)));
    } on Object catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorText(l10n, e))));
    }
  }

  Future<void> _finish(
    BuildContext context,
    WidgetRef ref,
    LearnSessionState s,
  ) async {
    final l10n = context.l10n;
    final c = ref.read(learnSessionProvider(sessionId).notifier);
    try {
      await c.finish();
    } on Object {
      // The summary is computed from answers already saved; finishing is best-effort.
    }
    if (!context.mounted) return;
    final sum = s.session.summary;
    await showDialog<void>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l10n.learnSummaryTitle),
        content: LearnStatsRow(
          attempted: sum.attempted,
          correct: sum.correct,
          incorrect: sum.incorrect,
          accuracy: sum.accuracy,
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(d),
            child: Text(l10n.learnDone),
          ),
        ],
      ),
    );
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(learnSessionProvider(sessionId));
    final c = ref.read(learnSessionProvider(sessionId).notifier);
    ref.listen(learnSessionProvider(sessionId), (_, next) {
      final e = next.value?.error;
      if (e != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(apiErrorText(l10n, e))));
      }
    });
    final s = async.value;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        if (s == null || await _confirmExit(context)) nav.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            s == null
                ? l10n.navPractice
                : l10n.learnQuestionOf(s.index + 1, s.session.questions.length),
          ),
          actions: [
            if (s != null) ...[
              IconButton(
                tooltip: s.session.bookmarks.contains(s.question.id)
                    ? l10n.learnRemoveBookmark
                    : l10n.learnBookmark,
                icon: Icon(
                  s.session.bookmarks.contains(s.question.id)
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: s.session.bookmarks.contains(s.question.id)
                      ? AppColors.accent
                      : null,
                ),
                onPressed: () => c.toggleBookmark().catchError((Object e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(apiErrorText(l10n, e))),
                    );
                  }
                }),
              ),
              IconButton(
                tooltip: l10n.reportQuestion,
                icon: const Icon(Icons.flag_outlined),
                onPressed: () => _report(context, c),
              ),
            ],
          ],
        ),
        body: async.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Skeleton(height: 80),
                SizedBox(height: 12),
                Skeleton(height: 200),
              ],
            ),
          ),
          error: (e, _) => StateMessage(
            icon: Icons.wifi_off_rounded,
            title: apiErrorText(l10n, e),
            actionLabel: l10n.retry,
            onAction: () => ref.invalidate(learnSessionProvider(sessionId)),
          ),
          data: (s) => _body(context, ref, s, c),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    WidgetRef ref,
    LearnSessionState s,
    LearnSessionController c,
  ) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final q = s.question;
    final fb = s.feedback;
    final total = s.session.questions.length;
    return Column(
      children: [
        LinearProgressIndicator(
          value: s.session.feedback.length / total,
          minHeight: 3,
        ),
        Expanded(
          child: ResponsiveCenter(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                if (q.topicName.isNotEmpty)
                  Text(q.topicName, style: AppTextStyles.bodySmall),
                const SizedBox(height: 6),
                Text('${s.index + 1}. ${q.question}', style: AppTextStyles.h3),
                if (q.visual != null || q.visualBroken) ...[
                  const SizedBox(height: 12),
                  QuestionVisualRenderer(
                    visual: q.visual,
                    broken: q.visualBroken,
                  ),
                ],
                const SizedBox(height: 16),
                for (final (i, o) in q.options.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _OptionTile(
                      label: '${String.fromCharCode(65 + i)}. $o',
                      selected: fb == null
                          ? s.pending == i
                          : fb.selectedIndex == i,
                      state: fb == null
                          ? null
                          : i == fb.correctIndex
                          ? true
                          : (i == fb.selectedIndex ? false : null),
                      onTap: fb == null ? () => c.pick(i) : null,
                      outline: scheme.outlineVariant,
                    ),
                  ),
                if (fb != null) ...[
                  const Divider(height: 24),
                  LearnFeedbackView(feedback: fb, options: q.options),
                ],
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                OutlinedButton(
                  // Theme buttons are full-width; in a Row they need a finite minimum.
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(96, 52),
                  ),
                  onPressed: s.index > 0 ? () => c.goTo(s.index - 1) : null,
                  child: Text(l10n.learnPrevious),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: fb == null
                      ? PrimaryButton(
                          label: l10n.learnCheck,
                          loading: s.busy,
                          onPressed: s.pending == null || s.busy
                              ? null
                              : c.check,
                        )
                      : PrimaryButton(
                          label: s.isLast ? l10n.learnFinish : l10n.learnNext,
                          onPressed: s.isLast
                              ? () => _finish(context, ref, s)
                              : () => c.goTo(s.index + 1),
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.state,
    required this.onTap,
    required this.outline,
  });
  final String label;
  final bool selected;

  /// true = correct answer, false = the student's wrong pick, null = neutral.
  final bool? state;
  final VoidCallback? onTap;
  final Color outline;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      true => AppColors.success,
      false => AppColors.error,
      null => selected ? AppColors.primary : outline,
    };
    return Semantics(
      selected: selected,
      button: onTap != null,
      child: Material(
        color: color.withValues(alpha: state == null && !selected ? 0 : 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: color,
            width: selected || state != null ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(child: Text(label, style: AppTextStyles.body)),
                  if (state == true)
                    const Icon(Icons.check_rounded, color: AppColors.success),
                  if (state == false)
                    const Icon(Icons.close_rounded, color: AppColors.error),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
