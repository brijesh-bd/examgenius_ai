import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_text.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../practice_test/domain/practice_models.dart';
import '../../domain/mock_test_models.dart';
import '../providers/mock_setup_controller.dart';
import '../providers/mock_test_providers.dart';
import '../widgets/mock_widgets.dart';

/// Subject-wise / Chapter-wise / Custom test setup — same screen for every
/// exam; subjects and chapters come from the exam's syllabus.
class MockSetupScreen extends ConsumerWidget {
  const MockSetupScreen({super.key, required this.kind});
  final MockKind? kind;

  static const _counts = [10, 15, 20, 25, 30, 50, 75, 100];
  static const _durations = [10, 15, 20, 30, 45, 60, 90, 120];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final k = kind;
    if (k == null || k == MockKind.full) {
      return Scaffold(
        appBar: AppBar(),
        body: StateMessage(icon: Icons.quiz_outlined, title: l10n.errorGeneric),
      );
    }
    final scope = ref.watch(mockScopeProvider);
    final dash = ref.watch(mockDashboardProvider(scope));
    return Scaffold(
      appBar: AppBar(title: Text(mockKindTitle(l10n, k))),
      body: dash.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Skeleton(height: 48),
              SizedBox(height: 12),
              Skeleton(height: 200),
            ],
          ),
        ),
        error: (e, _) => StateMessage(
          icon: Icons.wifi_off_rounded,
          title: apiErrorText(l10n, e),
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(mockDashboardProvider(scope)),
        ),
        data: (d) => d.subjects.isEmpty
            ? StateMessage(
                icon: Icons.search_off_rounded,
                title: l10n.noQuestionsForSelection,
              )
            : _SetupBody(kind: k, dash: d, scope: scope),
      ),
    );
  }
}

class _SetupBody extends ConsumerWidget {
  const _SetupBody({
    required this.kind,
    required this.dash,
    required this.scope,
  });
  final MockKind kind;
  final MockDashboard dash;
  final MockScope scope;

  Future<void> _start(
    BuildContext context,
    WidgetRef ref,
    MockStartRequest request,
  ) async {
    final starter = ref.read(mockStartProvider.notifier);
    final s = await starter.start(request);
    if (!context.mounted) return;
    if (s != null) {
      openMockTest(context, s);
      return;
    }
    final e = ref.read(mockStartProvider).error;
    if (e == null) return;
    final partial = await showMockStartError(
      context,
      e,
      allowPartial: true,
      minCount: dash.minCount,
    );
    if (partial && context.mounted) {
      await _start(context, ref, request.withAcceptAvailable());
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final setup = ref.watch(mockSetupProvider(kind));
    final ctl = ref.read(mockSetupProvider(kind).notifier);
    final starting = ref.watch(mockStartProvider).isLoading;
    final available = setup.available(dash);
    final multiSubject = kind == MockKind.custom;
    final chosenSubjects = dash.subjects
        .where((s) => setup.subjectIds.contains(s.id))
        .toList();
    final showChapters = kind != MockKind.subject && chosenSubjects.isNotEmpty;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              ResponsiveCenter(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(dash.examName, style: AppTextStyles.bodySmall),
                    const SizedBox(height: 12),
                    SectionHeader(
                      title: multiSubject
                          ? l10n.mockSelectSubjects
                          : l10n.mockSelectSubject,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final s in dash.subjects)
                          FilterChip(
                            label: Text('${s.name} (${s.available.total})'),
                            selected: setup.subjectIds.contains(s.id),
                            onSelected: (_) => ctl.toggleSubject(s.id, s),
                          ),
                      ],
                    ),
                    if (showChapters) ...[
                      const SizedBox(height: 20),
                      SectionHeader(
                        title: kind == MockKind.chapter
                            ? l10n.mockSelectChapter
                            : l10n.mockSelectChaptersOptional,
                      ),
                      const SizedBox(height: 4),
                      for (final s in chosenSubjects) ...[
                        if (chosenSubjects.length > 1)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(s.name, style: AppTextStyles.labelBold),
                          ),
                        for (final c in s.chapters)
                          CheckboxListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            value: setup.topicIds.contains(c.id),
                            onChanged: (_) => ctl.toggleChapter(c.id),
                            title: Text(c.name),
                            secondary: Text(
                              '${c.available.total}',
                              style: AppTextStyles.caption,
                            ),
                          ),
                      ],
                    ],
                    const SizedBox(height: 20),
                    SectionHeader(title: l10n.difficultyLevel),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final d in MockDifficulty.values)
                          ChoiceChip(
                            label: Text(difficultyText(l10n, d)),
                            selected: setup.difficulty == d,
                            onSelected: (_) => ctl.setDifficulty(d),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SectionHeader(title: l10n.mockQuestionCount),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final n in MockSetupScreen._counts)
                          ChoiceChip(
                            label: Text('$n'),
                            selected: setup.count == n,
                            onSelected: (_) => ctl.setCount(n),
                          ),
                      ],
                    ),
                    if (kind == MockKind.custom) ...[
                      const SizedBox(height: 20),
                      SectionHeader(title: l10n.mockDuration),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final m in MockSetupScreen._durations)
                            ChoiceChip(
                              label: Text(l10n.mockMinutes(m)),
                              selected: setup.durationMinutes == m,
                              onSelected: (_) => ctl.setDuration(m),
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
        Material(
          elevation: 8,
          child: SafeArea(
            top: false,
            child: ResponsiveCenter(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (setup.complete)
                    Text(
                      l10n.mockSelectionAvailable(available),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption,
                    ),
                  const SizedBox(height: 8),
                  PrimaryButton(
                    label: l10n.mockStartTest,
                    icon: Icons.play_arrow_rounded,
                    loading: starting,
                    onPressed: setup.complete && !starting
                        ? () => _start(context, ref, setup.toRequest(scope))
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
