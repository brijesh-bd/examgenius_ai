import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_error_text.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../practice_test/domain/practice_models.dart';
import '../../../practice_test/presentation/widgets/practice_question_card.dart';
import '../providers/mock_exam_controller.dart';
import '../widgets/cbt_palette.dart';
import '../widgets/mock_widgets.dart';
import 'mock_result_screen.dart';

/// hh:mm:ss, as on the real CBT screen.
String formatHms(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.inHours)}:${two(d.inMinutes.remainder(60))}:${two(d.inSeconds.remainder(60))}';
}

/// Full-length CBT exam screen. Answers never contain the key; the clock,
/// section windows and final score are owned by the backend.
class MockExamScreen extends ConsumerStatefulWidget {
  const MockExamScreen({super.key, required this.session});

  final PracticeSession? session;

  @override
  ConsumerState<MockExamScreen> createState() => _MockExamScreenState();
}

class _MockExamScreenState extends ConsumerState<MockExamScreen> {
  late final AppLifecycleListener _lifecycle;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    // Backgrounded / closing: push the latest answers to the server now.
    _lifecycle = AppLifecycleListener(
      onPause: _flush,
      onHide: _flush,
      onDetach: _flush,
    );
  }

  void _flush() {
    final s = widget.session;
    if (s != null) ref.read(mockExamProvider(s).notifier).saveNow();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _confirmLeave() async {
    final l10n = context.l10n;
    final leave = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.mockLeaveTitle),
        content: Text(l10n.mockLeaveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l10n.mockContinueTest),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(l10n.mockLeave),
          ),
        ],
      ),
    );
    if (leave == true && mounted) {
      _flush();
      context.pop();
    }
  }

  Future<void> _confirmSubmit(MockExamState st, MockExamController c) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dc) => AlertDialog(
        title: Text(l10n.mockSubmitConfirmTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SummaryRow(label: l10n.mockSumTotal, value: st.total),
              _SummaryRow(
                label: l10n.mockSumAnswered,
                value: st.answeredCount,
                color: AppColors.success,
              ),
              _SummaryRow(
                label: l10n.mockSumNotAnswered,
                value: st.notAnsweredCount,
                color: AppColors.error,
              ),
              _SummaryRow(
                label: l10n.mockSumMarked,
                value: st.markedCount,
                color: AppColors.accent,
              ),
              _SummaryRow(
                label: l10n.mockSumNotVisited,
                value: st.notVisitedCount,
              ),
              const SizedBox(height: 12),
              Text(l10n.mockSubmitConfirmBody, style: AppTextStyles.body),
            ],
          ),
        ),
        actions: [
          TextButton(
            key: const ValueKey('mock-continue-test'),
            onPressed: () => Navigator.pop(dc, false),
            child: Text(l10n.mockContinueTest),
          ),
          FilledButton(
            key: const ValueKey('mock-final-submit'),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(dc, true),
            child: Text(l10n.mockFinalSubmit),
          ),
        ],
      ),
    );
    if (ok == true) await c.submit();
  }

  void _openPalette(MockExamState st, MockExamController c) {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.75,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Consumer(
              builder: (context, ref, _) {
                final live = ref.watch(mockExamProvider(widget.session!));
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.questionPalette, style: AppTextStyles.h3),
                    const SizedBox(height: 12),
                    _palette(
                      live,
                      c,
                      onPicked: () => Navigator.of(sheet).pop(),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _palette(
    MockExamState st,
    MockExamController c, {
    VoidCallback? onPicked,
  }) {
    final sections = st.session.mock?.sections ?? const <MockSection>[];
    final ranges = c.sectionRanges;
    return CbtPalette(
      state: st,
      sections: ranges,
      sectionNames: ranges.length == sections.length
          ? [for (final s in sections) s.name]
          : const [],
      openRange: c.openRange,
      onTap: (i) {
        c.goTo(i);
        onPicked?.call();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = widget.session;
    if (session == null || session.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: StateMessage(
          icon: Icons.error_outline_rounded,
          title: l10n.mockClosedBody,
          actionLabel: l10n.mockBackToMocks,
          onAction: () => context.go(AppRoutes.mockTests),
        ),
      );
    }
    final provider = mockExamProvider(session);
    final st = ref.watch(provider);
    final c = ref.read(provider.notifier);

    // Submitted (manually or at time-out): open the scorecard once.
    ref.listen(provider.select((s) => s.result), (_, result) {
      if (result != null && !_navigated) {
        _navigated = true;
        context.pushReplacement(
          AppRoutes.mockResult,
          extra: MockResultArgs(result: result, session: session),
        );
      }
    });

    final q = st.question;
    final sections = session.mock?.sections ?? const <MockSection>[];
    final sectionName =
        st.sectionIndex != null && st.sectionIndex! < sections.length
        ? sections[st.sectionIndex!].name
        : q.section ?? q.subjectName;
    final wide = MediaQuery.sizeOf(context).width >= 840;

    return PopScope(
      canPop: st.result != null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: l10n.mockLeave,
            icon: const Icon(Icons.close_rounded),
            onPressed: _confirmLeave,
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                session.examName,
                style: AppTextStyles.labelBold,
                overflow: TextOverflow.ellipsis,
              ),
              if (session.mock?.stage != null)
                Text(
                  session.mock!.stage!,
                  style: AppTextStyles.caption,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
          actions: [
            if (!wide)
              IconButton(
                tooltip: l10n.questionPalette,
                icon: const Icon(Icons.grid_view_rounded),
                onPressed: () => _openPalette(st, c),
              ),
          ],
        ),
        body: Stack(
          children: [
            Column(
              children: [
                _HeaderBar(state: st, sectionName: sectionName),
                if (st.saveFailed)
                  MaterialBanner(
                    content: Text(
                      l10n.mockSaveOffline,
                      style: AppTextStyles.bodySmall,
                    ),
                    leading: const Icon(
                      Icons.cloud_off_rounded,
                      color: AppColors.warning,
                    ),
                    actions: [
                      TextButton(onPressed: c.saveNow, child: Text(l10n.retry)),
                    ],
                  ),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.only(bottom: 24),
                          children: [
                            ResponsiveCenter(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (q.marks != null)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Text(
                                        l10n.mockQuestionMarks(
                                          marksText(q.marks!),
                                          marksText(q.negative ?? 0),
                                        ),
                                        style: AppTextStyles.caption,
                                        textAlign: TextAlign.end,
                                      ),
                                    ),
                                  PracticeQuestionCard(
                                    key: ValueKey('mock-q-${q.id}'),
                                    question: q,
                                    number: st.current + 1,
                                    selected: st.selected,
                                    onSelect: c.select,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (wide)
                        SizedBox(
                          width: 340,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(16),
                            child: _palette(st, c),
                          ),
                        ),
                    ],
                  ),
                ),
                _ActionBar(
                  state: st,
                  controller: c,
                  onSubmit: () => _confirmSubmit(st, c),
                ),
              ],
            ),
            if (st.submitting ||
                st.timeUp ||
                st.submitError != null ||
                st.closed)
              _SubmitOverlay(state: st, controller: c),
          ],
        ),
      ),
    );
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({required this.state, required this.sectionName});
  final MockExamState state;
  final String? sectionName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final low = state.remaining <= const Duration(minutes: 5);
    return Material(
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.mockQuestionOf(state.current + 1, state.total),
                    style: AppTextStyles.labelBold,
                  ),
                ),
                Semantics(
                  liveRegion: false,
                  child: Text(
                    l10n.mockTimeRemaining(formatHms(state.remaining)),
                    key: const ValueKey('mock-time-remaining'),
                    style: AppTextStyles.labelBold.copyWith(
                      color: low ? AppColors.error : AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            if (sectionName != null) ...[
              const SizedBox(height: 4),
              Text(
                state.sectionRemaining != null
                    ? l10n.mockSectionTime(
                        sectionName!,
                        formatHms(state.sectionRemaining!),
                      )
                    : sectionName!,
                key: const ValueKey('mock-section-line'),
                style: AppTextStyles.bodySmall.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: state.total == 0 ? 0 : state.answeredCount / state.total,
              minHeight: 4,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.state,
    required this.controller,
    required this.onSubmit,
  });
  final MockExamState state;
  final MockExamController controller;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = controller;
    final busy = state.locked;
    const small = Size(0, 48);
    ButtonStyle outlined() => OutlinedButton.styleFrom(
      minimumSize: small,
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
    return Material(
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey('mock-mark'),
                      style: outlined(),
                      onPressed: busy ? null : c.toggleMark,
                      icon: Icon(
                        state.isMarked
                            ? Icons.flag_rounded
                            : Icons.outlined_flag_rounded,
                      ),
                      label: Text(
                        state.isMarked
                            ? l10n.mockUnmarkReview
                            : l10n.mockMarkReview,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey('mock-clear'),
                      style: outlined(),
                      onPressed: busy || state.selected == null
                          ? null
                          : c.clearResponse,
                      icon: const Icon(Icons.backspace_outlined),
                      label: Text(
                        l10n.mockClearResponse,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('mock-previous'),
                      style: outlined(),
                      onPressed: busy || !c.canGoPrevious ? null : c.previous,
                      child: Text(
                        l10n.mockPrevious,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('mock-next'),
                      style: outlined(),
                      onPressed: busy || !c.canGoNext ? null : c.next,
                      child: Text(
                        l10n.mockNext,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      key: const ValueKey('mock-save-next'),
                      style: FilledButton.styleFrom(minimumSize: small),
                      onPressed: busy ? null : c.saveAndNext,
                      child: Text(
                        l10n.mockSaveNext,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const ValueKey('mock-submit'),
                  style: FilledButton.styleFrom(
                    minimumSize: small,
                    backgroundColor: AppColors.success,
                    foregroundColor: AppColors.white,
                  ),
                  onPressed: busy ? null : onSubmit,
                  icon: const Icon(Icons.send_rounded),
                  label: Text(l10n.mockSubmitTest),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubmitOverlay extends StatelessWidget {
  const _SubmitOverlay({required this.state, required this.controller});
  final MockExamState state;
  final MockExamController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = state.submitError;
    Widget body;
    if (state.closed) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_outline_rounded, size: 40),
          const SizedBox(height: 12),
          Text(
            l10n.mockClosedBody,
            textAlign: TextAlign.center,
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => context.go(AppRoutes.mockTests),
            child: Text(l10n.mockBackToMocks),
          ),
        ],
      );
    } else if (error != null && !state.submitting) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 40,
            color: AppColors.warning,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.mockSubmitFailedRetry,
            textAlign: TextAlign.center,
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 4),
          Text(
            apiErrorText(l10n, error),
            textAlign: TextAlign.center,
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey('mock-submit-retry'),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => controller.submit(auto: state.timeUp),
            child: Text(l10n.retry),
          ),
        ],
      );
    } else {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            state.timeUp ? l10n.mockTimeUpSubmitting : l10n.submittingTest,
            textAlign: TextAlign.center,
            style: AppTextStyles.label,
          ),
        ],
      );
    }
    return Positioned.fill(
      child: ColoredBox(
        color: AppColors.headline.withValues(alpha: 0.45),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(padding: const EdgeInsets.all(24), child: body),
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value, this.color});
  final String label;
  final int value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Icon(
          Icons.circle,
          size: 10,
          color: color ?? Theme.of(context).colorScheme.outline,
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: AppTextStyles.body)),
        Text('$value', style: AppTextStyles.labelBold),
      ],
    ),
  );
}
