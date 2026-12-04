import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../library/presentation/providers/library_providers.dart';
import '../../../practice_test/domain/practice_models.dart';
import '../../domain/mock_test_models.dart';
import '../providers/mock_setup_controller.dart';
import '../widgets/mock_widgets.dart';

/// What the instructions screen needs (route `extra`).
class MockInstructionsArgs {
  const MockInstructionsArgs({
    required this.pattern,
    required this.examId,
    required this.examName,
    required this.language,
    this.paper,
  });
  final ExamPattern pattern;

  /// Published paper being started (null = older on-the-fly start).
  final MockPaper? paper;
  final String examId;
  final String examName;
  final String language;
}

/// Pre-exam instructions: pattern, marking, rules, acknowledgement, and the
/// start confirmation. The test (and its server clock) is created only after
/// "Yes, Start Test".
class MockInstructionsScreen extends ConsumerStatefulWidget {
  const MockInstructionsScreen({super.key, required this.args});
  final MockInstructionsArgs? args;

  @override
  ConsumerState<MockInstructionsScreen> createState() =>
      _MockInstructionsScreenState();
}

class _MockInstructionsScreenState
    extends ConsumerState<MockInstructionsScreen> {
  bool _ack = false;
  MockStartRequest? _request; // one request object = one idempotency key

  Future<void> _start(MockInstructionsArgs a) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.mockStartMockTest),
        content: Text(l10n.mockStartConfirmBody),
        actions: [
          TextButton(
            key: const ValueKey('mock-start-cancel'),
            onPressed: () => Navigator.pop(c, false),
            child: Text(l10n.mockCancel),
          ),
          FilledButton(
            key: const ValueKey('mock-start-yes'),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(c, true),
            child: Text(l10n.mockYesStart),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    // Retrying after a failure reuses the same request (and requestKey), so
    // repeated taps or retries never create a second attempt.
    final request = _request ??= MockStartRequest(
      examId: a.examId,
      kind: MockKind.full,
      language: a.language,
      patternId: a.pattern.id,
      paperId: a.paper?.id,
    );
    final s = await ref.read(mockStartProvider.notifier).start(request);
    if (!mounted) return;
    if (s != null) {
      context.pushReplacement(AppRoutes.mockExam, extra: s);
    } else if (ref.read(mockStartProvider).error case final e?) {
      final gone = e is ApiException && e.code == 'PAPER_UNAVAILABLE';
      // The paper was unpublished meanwhile: reload the list and go back to it.
      if (gone) ref.read(libraryRevisionProvider.notifier).bump();
      await showMockStartError(context, e, allowPartial: false);
      if (gone && mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = widget.args;
    if (a == null) {
      return Scaffold(
        appBar: AppBar(),
        body: StateMessage(
          icon: Icons.error_outline_rounded,
          title: l10n.mockNoPattern,
          actionLabel: l10n.mockBackToMocks,
          onAction: () => context.go(AppRoutes.mockTests),
        ),
      );
    }
    final p = a.pattern;
    final starting = ref.watch(mockStartProvider).isLoading;
    final scheme = Theme.of(context).colorScheme;
    final marking = <String>{
      for (final s in p.sections)
        '${marksText(s.marksPerQuestion)}/${marksText(s.negativePerQuestion)}',
    };
    final uniform = marking.length == 1 ? p.sections.first : null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.mockInstructionsTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          ResponsiveCenter(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(a.examName, style: AppTextStyles.h2),
                Text(
                  p.stage,
                  style: AppTextStyles.label.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (a.paper != null)
                  Text(
                    a.paper!.title,
                    key: const ValueKey('mock-paper-title'),
                    style: AppTextStyles.labelBold,
                  ),
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _Fact(
                          icon: Icons.help_outline_rounded,
                          label: l10n.mockInstrQuestions,
                          value: '${p.totalQuestions ?? 0}',
                        ),
                        _Fact(
                          icon: Icons.star_outline_rounded,
                          label: l10n.mockInstrMarks,
                          value: marksText(p.totalMarks ?? 0),
                        ),
                        _Fact(
                          icon: Icons.timer_outlined,
                          label: l10n.mockInstrDuration,
                          value: l10n.mockInstrMinutes(p.durationMinutes ?? 0),
                        ),
                        _Fact(
                          icon: Icons.schedule_rounded,
                          label: p.sectionalTiming
                              ? l10n.mockSectionalTiming
                              : l10n.mockOverallTiming,
                          value: '',
                        ),
                        _Fact(
                          icon: Icons.translate_rounded,
                          label: l10n.mockInstrLanguage,
                          value: a.language == 'hi' ? l10n.hindi : l10n.english,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SectionHeader(title: l10n.mockInstrDistribution),
                const SizedBox(height: 8),
                Card(
                  margin: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final s in p.sections)
                        ListTile(
                          dense: true,
                          title: Text(s.name, style: AppTextStyles.label),
                          subtitle: Text(
                            [
                              l10n.mockInstrSectionRow(
                                s.questions,
                                marksText(s.marksPerQuestion * s.questions),
                              ),
                              if (s.minutes != null && p.sectionalTiming)
                                l10n.mockInstrMinutes(s.minutes!),
                              if (uniform == null)
                                l10n.mockMarking(
                                  marksText(s.marksPerQuestion),
                                  marksText(s.negativePerQuestion),
                                ),
                            ].join(' · '),
                            style: AppTextStyles.bodySmall,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SectionHeader(title: l10n.mockInstrMarking),
                const SizedBox(height: 8),
                if (uniform != null) ...[
                  Text(
                    l10n.mockInstrCorrect(marksText(uniform.marksPerQuestion)),
                    style: AppTextStyles.body,
                  ),
                  Text(
                    uniform.negativePerQuestion == 0
                        ? l10n.mockNegativeNone
                        : l10n.mockInstrWrong(
                            marksText(uniform.negativePerQuestion),
                          ),
                    style: AppTextStyles.body,
                  ),
                ] else
                  for (final s in p.sections)
                    Text(
                      '${s.name}: ${l10n.mockMarking(marksText(s.marksPerQuestion), marksText(s.negativePerQuestion))}',
                      style: AppTextStyles.body,
                    ),
                Text(l10n.mockInstrBlank, style: AppTextStyles.body),
                const SizedBox(height: 16),
                SectionHeader(title: l10n.mockInstrImportant),
                const SizedBox(height: 8),
                for (final line in [
                  l10n.mockInstr1,
                  l10n.mockInstr2,
                  if (p.sectionalTiming)
                    l10n.mockInstrSectional
                  else
                    l10n.mockInstrOverall,
                  l10n.mockInstr4,
                  l10n.mockInstr5,
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 6),
                          child: Icon(
                            Icons.circle,
                            size: 6,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(line, style: AppTextStyles.body)),
                      ],
                    ),
                  ),
                if (p.sourceTitle != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.mockVerifiedSource(
                      p.sourceTitle!,
                      p.verifiedOn ?? '—',
                    ),
                    style: AppTextStyles.caption.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                CheckboxListTile(
                  key: const ValueKey('mock-ack'),
                  value: _ack,
                  onChanged: starting
                      ? null
                      : (v) => setState(() => _ack = v ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.mockAcknowledge, style: AppTextStyles.body),
                ),
                const SizedBox(height: 8),
                PrimaryButton(
                  key: const ValueKey('mock-start'),
                  label: l10n.mockStartMockTest,
                  icon: Icons.play_arrow_rounded,
                  loading: starting,
                  onPressed: _ack && !starting && p.ready
                      ? () => _start(a)
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: AppTextStyles.body)),
        if (value.isNotEmpty) Text(value, style: AppTextStyles.labelBold),
      ],
    ),
  );
}
