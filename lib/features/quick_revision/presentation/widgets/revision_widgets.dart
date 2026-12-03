import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../study_notes/presentation/widgets/note_blocks.dart';
import '../../domain/revision_models.dart';

/// Numbered textbook section heading (full width, no card).
class RevisionSectionHeading extends StatelessWidget {
  const RevisionSectionHeading({
    super.key,
    required this.number,
    required this.title,
  });
  final int number;
  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Hairline between sections: clear separation, still one page.
          if (number > 1)
            Divider(
              height: 22,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$number.',
                style: AppTextStyles.h3.copyWith(color: AppColors.primary),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: AppTextStyles.h3)),
            ],
          ),
        ],
      ),
    ),
  );
}

/// A rule / concept; grammar rules also show a correct and an incorrect
/// example (v2 copies), each marked with an icon and a label.
class RevisionRule extends StatelessWidget {
  const RevisionRule({
    super.key,
    required this.heading,
    required this.body,
    this.correct = '',
    this.incorrect = '',
  });
  final String heading;
  final String body;
  final String correct;
  final String incorrect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget example(String text, bool ok) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            ok ? Icons.check_circle_outline_rounded : Icons.cancel_outlined,
            size: 18,
            color: ok ? AppColors.success : AppColors.error,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text:
                        '${ok ? l10n.revCorrectExample : l10n.revIncorrectExample}: ',
                    style: AppTextStyles.labelBold.copyWith(
                      color: ok ? AppColors.success : AppColors.error,
                    ),
                  ),
                  TextSpan(
                    text: text,
                    style: ok
                        ? null
                        : const TextStyle(
                            decoration: TextDecoration.lineThrough,
                          ),
                  ),
                ],
              ),
              style: AppTextStyles.body,
            ),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(heading, style: AppTextStyles.labelBold),
          const SizedBox(height: 4),
          NoteText(body),
          if (correct.isNotEmpty) example(correct, true),
          if (incorrect.isNotEmpty) example(incorrect, false),
        ],
      ),
    );
  }
}

/// "Time-sensitive facts as of March 2025" — shown above dated facts.
class AsOfNote extends StatelessWidget {
  const AsOfNote({super.key, required this.date});
  final String date;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Icon(
          Icons.event_note_outlined,
          size: 18,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            context.l10n.revAsOf(date),
            style: AppTextStyles.bodySmall.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    ),
  );
}

/// One formula, visually distinct from paragraphs: name, formula, meaning,
/// symbols, conditions, solved example (steps) and shortcut.
class FormulaCard extends StatelessWidget {
  const FormulaCard({super.key, required this.number, required this.formula});
  final int number;
  final RevisionFormula formula;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final f = formula;
    Widget label(String t) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Text(
        t,
        style: AppTextStyles.labelBold.copyWith(color: scheme.onSurfaceVariant),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('$number. ${f.name}', style: AppTextStyles.labelBold),
        const SizedBox(height: 8),
        // The formula itself: highlighted box; long formulas wrap (never clipped).
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border(
              left: BorderSide(color: AppColors.primary, width: 4),
            ),
          ),
          child: SelectableText(
            f.formula,
            style: AppTextStyles.h3.copyWith(
              fontFamily: 'monospace',
              height: 1.4,
            ),
          ),
        ),
        label(l10n.revMeaning),
        NoteText(f.meaning),
        if (f.symbols.isNotEmpty) ...[
          label(l10n.revSymbols),
          // Aligned symbol column → meaning (and SI unit when given).
          Table(
            columnWidths: const {
              0: IntrinsicColumnWidth(),
              1: FlexColumnWidth(),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.top,
            children: [
              for (final s in f.symbols)
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 12, bottom: 6),
                      child: Text(
                        s.symbol,
                        style: AppTextStyles.labelBold.copyWith(
                          fontFamily: 'monospace',
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: s.meaning),
                            if (s.unit.isNotEmpty)
                              TextSpan(
                                text: '  (${s.unit})',
                                style: TextStyle(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                        style: AppTextStyles.body,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
        if (f.conditions.isNotEmpty) ...[
          label(l10n.revConditions),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.rule_rounded,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(child: NoteText(f.conditions)),
              ],
            ),
          ),
        ],
        label(l10n.revExample),
        SolvedExample(
          problem: f.exampleProblem,
          steps: f.exampleSteps,
          answer: f.exampleAnswer,
        ),
        if (f.shortcut.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.bolt_rounded,
                  color: AppColors.secondary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${l10n.revShortcut}: ',
                          style: AppTextStyles.labelBold,
                        ),
                        TextSpan(text: f.shortcut),
                      ],
                    ),
                    style: AppTextStyles.body,
                  ),
                ),
              ],
            ),
          ),
        const Divider(height: 28),
      ],
    );
  }
}

/// Problem → numbered steps → answer.
class SolvedExample extends StatelessWidget {
  const SolvedExample({
    super.key,
    required this.problem,
    required this.steps,
    required this.answer,
    this.number,
    this.title = '',
  });

  final int? number;
  final String title;
  final String problem;
  final List<String> steps;
  final String answer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (number != null || title.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                [
                  if (number != null) '${l10n.revExample} $number',
                  if (title.isNotEmpty) title,
                ].join(' — '),
                style: AppTextStyles.labelBold,
              ),
            ),
          NoteText(problem),
          const SizedBox(height: 6),
          for (final (i, s) in steps.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24,
                    child: Text('${i + 1}.', style: AppTextStyles.labelBold),
                  ),
                  Expanded(child: Text(s, style: AppTextStyles.body)),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${l10n.revAnswer}: ',
                  style: AppTextStyles.labelBold,
                ),
                TextSpan(
                  text: answer,
                  style: AppTextStyles.labelBold.copyWith(
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DefinitionRow extends StatelessWidget {
  const DefinitionRow({
    super.key,
    required this.term,
    required this.definition,
  });
  final String term;
  final String definition;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '$term: ', style: AppTextStyles.labelBold),
          TextSpan(text: definition),
        ],
      ),
      style: AppTextStyles.body,
    ),
  );
}

class ReactionRow extends StatelessWidget {
  const ReactionRow({super.key, required this.equation, required this.note});
  final String equation;
  final String note;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: SelectableText(
            equation,
            style: AppTextStyles.body.copyWith(fontFamily: 'monospace'),
          ),
        ),
        if (note.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(note, style: AppTextStyles.bodySmall),
          ),
      ],
    ),
  );
}

class TimelineRow extends StatelessWidget {
  const TimelineRow({super.key, required this.when, required this.event});
  final String when;
  final String event;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 96,
          child: Text(
            when,
            style: AppTextStyles.labelBold.copyWith(color: AppColors.primary),
          ),
        ),
        Expanded(child: Text(event, style: AppTextStyles.body)),
      ],
    ),
  );
}

/// Separate points, one per line (never run together).
class BulletList extends StatelessWidget {
  const BulletList({super.key, required this.items, this.icon, this.color});
  final List<String> items;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final t in items)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: icon == null
                    ? const Text('•  ', style: TextStyle(height: 1))
                    : Icon(icon, size: 16, color: color),
              ),
              if (icon != null) const SizedBox(width: 8),
              Expanded(child: NoteText(t)),
            ],
          ),
        ),
    ],
  );
}

class LastMinuteBox extends StatelessWidget {
  const LastMinuteBox({super.key, required this.items});
  final List<String> items;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
    decoration: BoxDecoration(
      color: AppColors.accent.withValues(alpha: 0.07),
      borderRadius: BorderRadius.circular(12),
    ),
    child: BulletList(
      items: items,
      icon: Icons.check_rounded,
      color: AppColors.accent,
    ),
  );
}

/// Rapid revision quiz: pick an option to see the answer + explanation.
class RapidQuiz extends StatefulWidget {
  const RapidQuiz({super.key, required this.items});
  final List<RevisionQuizItem> items;

  @override
  State<RapidQuiz> createState() => _RapidQuizState();
}

class _RapidQuizState extends State<RapidQuiz> {
  final Map<int, int> _picked = {};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final correct = _picked.entries
        .where((e) => widget.items[e.key].correctIndex == e.value)
        .length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_picked.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              l10n.revQuizScore(correct, _picked.length),
              style: AppTextStyles.labelBold,
            ),
          ),
        for (final (i, q) in widget.items.indexed)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Q${i + 1}. ${q.question}',
                  style: AppTextStyles.labelBold,
                ),
                const SizedBox(height: 8),
                for (final (j, o) in q.options.indexed)
                  Builder(
                    builder: (context) {
                      final picked = _picked[i];
                      final reveal = picked != null;
                      final isCorrect = j == q.correctIndex;
                      final mark = reveal && (isCorrect || picked == j);
                      final color = !reveal
                          ? scheme.outlineVariant
                          : isCorrect
                          ? AppColors.success
                          : (picked == j
                                ? AppColors.error
                                : scheme.outlineVariant);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            alignment: Alignment.centerLeft,
                            minimumSize: const Size.fromHeight(48),
                            side: BorderSide(color: color, width: mark ? 2 : 1),
                          ),
                          onPressed: reveal
                              ? null
                              : () => setState(() => _picked[i] = j),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${String.fromCharCode(65 + j)}. $o',
                                  style: AppTextStyles.body,
                                ),
                              ),
                              if (mark)
                                Icon(
                                  isCorrect
                                      ? Icons.check_circle_rounded
                                      : Icons.cancel_rounded,
                                  size: 20,
                                  color: color,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                if (_picked[i] != null && q.explanation.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 2, bottom: 6),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest.withValues(
                        alpha: 0.5,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(q.explanation, style: AppTextStyles.bodySmall),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
