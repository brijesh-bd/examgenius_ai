import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';

/// Status of one palette cell (exam-style colours):
/// green answered · red visited but not answered · purple marked for review ·
/// grey not visited. The current question gets a ring on top of its colour.
enum PaletteStatus { answered, notAnswered, marked, notVisited }

/// Numbered grid of all questions. Tap a number to jump to it.
class QuestionPalette extends StatelessWidget {
  const QuestionPalette({
    super.key,
    required this.total,
    required this.current,
    required this.statusOf,
    required this.onTap,
    this.answeredMarkedOf,
  });

  final int total;
  final int current;
  final PaletteStatus Function(int index) statusOf;
  final ValueChanged<int> onTap;

  /// Marked for review AND answered (counts as an answer): purple with a tick.
  final bool Function(int index)? answeredMarkedOf;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const PaletteLegend(),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var i = 0; i < total; i++)
              _Cell(
                number: i + 1,
                status: statusOf(i),
                isCurrent: i == current,
                answered: answeredMarkedOf?.call(i) ?? false,
                onTap: () => onTap(i),
              ),
          ],
        ),
      ],
    );
  }
}

/// Colour key for the palette.
class PaletteLegend extends StatelessWidget {
  const PaletteLegend({super.key});

  @override
  Widget build(BuildContext context) {
    Widget item(PaletteStatus s) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: paletteColor(context, s),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(paletteLabel(context, s), style: AppTextStyles.bodySmall),
      ],
    );
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [for (final s in PaletteStatus.values) item(s)],
    );
  }
}

String paletteLabel(BuildContext context, PaletteStatus s) {
  final l10n = context.l10n;
  return switch (s) {
    PaletteStatus.answered => l10n.paletteAnswered,
    PaletteStatus.notAnswered => l10n.paletteNotAnswered,
    PaletteStatus.marked => l10n.paletteMarked,
    PaletteStatus.notVisited => l10n.paletteNotVisited,
  };
}

Color paletteColor(BuildContext context, PaletteStatus s) => switch (s) {
  PaletteStatus.answered => AppColors.success,
  PaletteStatus.notAnswered => AppColors.error,
  PaletteStatus.marked => AppColors.accent,
  PaletteStatus.notVisited => Theme.of(
    context,
  ).colorScheme.surfaceContainerHighest,
};

class _Cell extends StatelessWidget {
  const _Cell({
    required this.number,
    required this.status,
    required this.isCurrent,
    required this.answered,
    required this.onTap,
  });

  final int number;
  final PaletteStatus status;
  final bool isCurrent;
  final bool answered;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = paletteColor(context, status);
    final onColor = status == PaletteStatus.notVisited
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : AppColors.white;
    final label = [
      paletteLabel(context, status),
      if (answered) l10n.paletteAnswered,
      if (isCurrent) l10n.paletteCurrent,
    ].join(', ');
    return Semantics(
      button: true,
      selected: isCurrent,
      label: '${l10n.questionNumber(number)}, $label',
      child: ExcludeSemantics(
        child: Material(
          color: color,
          shape: CircleBorder(
            side: isCurrent
                ? const BorderSide(color: AppColors.primary, width: 3)
                : BorderSide.none,
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox.square(
              dimension: 48,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    '$number',
                    style: AppTextStyles.labelBold.copyWith(color: onColor),
                  ),
                  if (answered)
                    const Positioned(
                      right: 6,
                      bottom: 6,
                      child: Icon(
                        Icons.check_circle,
                        size: 14,
                        color: AppColors.success,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the palette in a bottom sheet; returns after the student picks a
/// question or dismisses the sheet.
Future<void> showQuestionPaletteSheet(
  BuildContext context, {
  required int total,
  required int current,
  required PaletteStatus Function(int index) statusOf,
  required ValueChanged<int> onTap,
  bool Function(int index)? answeredMarkedOf,
  Widget? summary,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.l10n.questionPalette, style: AppTextStyles.h3),
              if (summary != null) ...[const SizedBox(height: 8), summary],
              const SizedBox(height: 14),
              QuestionPalette(
                total: total,
                current: current,
                statusOf: statusOf,
                answeredMarkedOf: answeredMarkedOf,
                onTap: (i) {
                  Navigator.of(sheetContext).pop();
                  onTap(i);
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
