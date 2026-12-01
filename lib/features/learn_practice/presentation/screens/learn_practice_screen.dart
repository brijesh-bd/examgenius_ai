import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_error_text.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../dashboard/presentation/providers/dashboard_providers.dart';
import '../../domain/learn_models.dart';
import '../providers/learn_providers.dart';
import '../widgets/learn_widgets.dart';

/// Practice tab: learning mode (not a mock test). Exam → stage (official
/// stages only) → mode → subject / chapter → difficulty → count.
class LearnPracticeScreen extends ConsumerStatefulWidget {
  const LearnPracticeScreen({super.key});

  @override
  ConsumerState<LearnPracticeScreen> createState() =>
      _LearnPracticeScreenState();
}

class _LearnPracticeScreenState extends ConsumerState<LearnPracticeScreen> {
  LearnMode _mode = LearnMode.chapter;
  String? _subjectId;
  final Set<String> _topicIds = {};
  String _difficulty = 'mixed';
  int _count = 10;
  bool _starting = false;

  bool get _needsSubject =>
      _mode == LearnMode.chapter || _mode == LearnMode.subject;

  bool _ready() => switch (_mode) {
    LearnMode.chapter => _topicIds.isNotEmpty,
    LearnMode.subject => _subjectId != null,
    _ => true,
  };

  Future<void> _start(LearnScope scope, {LearnStartRequest? request}) async {
    final l10n = context.l10n;
    final req =
        request ??
        LearnStartRequest(
          examId: scope.examId,
          mode: _mode,
          language: scope.language,
          stage: scope.stage,
          subjectId: _mode == LearnMode.chapter ? null : _subjectId,
          topicIds: _mode == LearnMode.chapter ? _topicIds.toList() : const [],
          difficulty: _difficulty,
          count: _count,
        );
    setState(() => _starting = true);
    try {
      final s = await ref.read(learnRepositoryProvider).start(req);
      if (!mounted) return;
      if (s.shortBy > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.learnShortBy(s.questions.length))),
        );
      }
      context.push(AppRoutes.learnSessionPath(s.sessionId));
    } on Object catch (e) {
      if (!mounted) return;
      if (isUnseenExhausted(e)) {
        final revise = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: Text(l10n.learnExhaustedTitle),
            content: Text(l10n.learnExhaustedBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: Text(l10n.learnOtherTopic),
              ),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: () => Navigator.pop(c, true),
                child: Text(l10n.learnRevise),
              ),
            ],
          ),
        );
        if (revise == true && mounted) {
          return _start(scope, request: req.withRepeat());
        }
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_startError(l10n, e))));
      }
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  String _startError(AppLocalizations l10n, Object e) {
    if (e is ApiException) {
      switch (e.code) {
        case 'NO_WEAK_TOPICS':
          final n = (e.details['minAttempts'] as num?)?.toInt() ?? 10;
          return l10n.learnNoWeak(n);
        case 'LEARN_EMPTY':
          return _mode == LearnMode.bookmarked
              ? l10n.learnEmptyBookmarked
              : l10n.learnEmptyWrong;
        case 'BANK_EMPTY':
          return l10n.learnBankEmpty;
      }
    }
    return apiErrorText(l10n, e);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scope = ref.watch(learnScopeProvider);
    final options = ref.watch(learnOptionsProvider(scope));
    final catalog = ref.watch(examCatalogProvider).value ?? const [];
    final exams = [for (final c in catalog) ...c.exams];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navPractice)),
      body: ResponsiveCenter(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Text(l10n.learnSubtitle, style: AppTextStyles.bodySmall),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: ValueKey('learn-exam-${scope.examId}-${exams.length}'),
              initialValue: exams.any((e) => e.id == scope.examId)
                  ? scope.examId
                  : null,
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
                if (id == null) return;
                ref.read(learnScopeProvider.notifier).setExam(id);
                setState(() {
                  _subjectId = null;
                  _topicIds.clear();
                });
              },
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'en', label: Text(l10n.english)),
                ButtonSegment(value: 'hi', label: Text(l10n.hindi)),
              ],
              selected: {scope.language},
              onSelectionChanged: (v) =>
                  ref.read(learnScopeProvider.notifier).setLanguage(v.first),
            ),
            options.when(
              loading: () => const Padding(
                padding: EdgeInsets.only(top: 16),
                child: Column(
                  children: [
                    Skeleton(height: 48),
                    SizedBox(height: 8),
                    Skeleton(height: 120),
                  ],
                ),
              ),
              error: (e, _) => StateMessage(
                icon: Icons.wifi_off_rounded,
                title: apiErrorText(l10n, e),
                actionLabel: l10n.retry,
                onAction: () => ref.invalidate(learnOptionsProvider(scope)),
              ),
              data: (o) => _form(context, scope, o),
            ),
            const SizedBox(height: 24),
            LearnPerformanceCard(examId: scope.examId),
          ],
        ),
      ),
    );
  }

  Widget _form(BuildContext context, LearnScope scope, LearnOptions o) {
    final l10n = context.l10n;
    final subject = o.subjects.where((s) => s.id == _subjectId).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (o.stages.isNotEmpty) ...[
          LearnLabel(l10n.learnStage),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text(l10n.learnAllStages),
                selected: scope.stage == null,
                onSelected: (_) =>
                    ref.read(learnScopeProvider.notifier).setStage(null),
              ),
              for (final s in o.stages)
                ChoiceChip(
                  label: Text(s.name),
                  selected: scope.stage == s.id,
                  onSelected: (_) =>
                      ref.read(learnScopeProvider.notifier).setStage(s.id),
                ),
            ],
          ),
        ],
        LearnLabel(l10n.learnMode),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in LearnMode.values)
              ChoiceChip(
                label: Text(learnModeText(l10n, m)),
                selected: _mode == m,
                onSelected: (_) => setState(() => _mode = m),
              ),
          ],
        ),
        if (_needsSubject || _mode == LearnMode.mixed) ...[
          LearnLabel(l10n.learnSubject),
          DropdownButtonFormField<String?>(
            key: ValueKey('learn-subject-${o.examId}-$_mode'),
            initialValue: subject?.id,
            isExpanded: true,
            hint: Text(
              _mode == LearnMode.mixed
                  ? l10n.learnAllSubjects
                  : l10n.learnSelectSubject,
            ),
            items: [
              if (_mode == LearnMode.mixed)
                DropdownMenuItem<String?>(child: Text(l10n.learnAllSubjects)),
              for (final s in o.subjects)
                DropdownMenuItem<String?>(
                  value: s.id,
                  child: Text(
                    '${s.name} (${s.available})',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (id) => setState(() {
              _subjectId = id;
              _topicIds.clear();
            }),
          ),
        ],
        if (_mode == LearnMode.chapter && subject != null) ...[
          LearnLabel(l10n.learnChapter),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in subject.topics)
                FilterChip(
                  label: Text('${t.name} (${t.available})'),
                  selected: _topicIds.contains(t.id),
                  onSelected: (on) => setState(
                    () => on ? _topicIds.add(t.id) : _topicIds.remove(t.id),
                  ),
                ),
            ],
          ),
        ],
        LearnLabel(l10n.learnDifficulty),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final d in kLearnDifficulties)
              ChoiceChip(
                label: Text(learnDifficultyText(l10n, d)),
                selected: _difficulty == d,
                onSelected: (_) => setState(() => _difficulty = d),
              ),
          ],
        ),
        LearnLabel(l10n.learnCount),
        Wrap(
          spacing: 8,
          children: [
            for (final n in const [5, 10, 20, 30])
              ChoiceChip(
                label: Text('$n'),
                selected: _count == n,
                onSelected: (_) => setState(() => _count = n),
              ),
          ],
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: l10n.learnStart,
          icon: Icons.play_arrow_rounded,
          loading: _starting,
          onPressed: _ready() && !_starting ? () => _start(scope) : null,
        ),
      ],
    );
  }
}
