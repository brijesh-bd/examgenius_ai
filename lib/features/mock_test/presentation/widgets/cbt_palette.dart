import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../providers/mock_exam_controller.dart';

/// Label of a CBT palette state.
String cbtStatusLabel(BuildContext context, CbtStatus s) {
  final l10n = context.l10n;
  return switch (s) {
    CbtStatus.notVisited => l10n.mockSumNotVisited,
    CbtStatus.notAnswered => l10n.mockSumNotAnswered,
    CbtStatus.answered => l10n.mockSumAnswered,
    CbtStatus.marked => l10n.mockSumMarked,
    CbtStatus.answeredMarked => l10n.cbtAnsweredMarked,
  };
}

Color cbtStatusColor(BuildContext context, CbtStatus s) => switch (s) {
  CbtStatus.notVisited => Theme.of(context).colorScheme.surfaceContainerHighest,
  CbtStatus.notAnswered => AppColors.error,
  CbtStatus.answered => AppColors.success,
  CbtStatus.marked => AppColors.accent,
  CbtStatus.answeredMarked => AppColors.accent,
};

/// Symbol drawn on the cell, so the state never depends on colour alone.
IconData? cbtStatusIcon(CbtStatus s) => switch (s) {
  CbtStatus.notVisited => null,
  CbtStatus.notAnswered => Icons.remove_rounded,
  CbtStatus.answered => Icons.check_rounded,
  CbtStatus.marked => Icons.flag_rounded,
  CbtStatus.answeredMarked => Icons.flag_rounded,
};

/// One palette cell: number, state colour, a symbol, and a green dot for
/// "answered & marked" (the answer will be evaluated).
class CbtCell extends StatelessWidget {
  const CbtCell({
    super.key,
    required this.number,
    required this.status,
    required this.isCurrent,
    this.enabled = true,
    this.onTap,
  });

  final int number;
  final CbtStatus status;
  final bool isCurrent;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = cbtStatusColor(context, status);
    final onColor = status == CbtStatus.notVisited
        ? scheme.onSurface
        : AppColors.white;
    final icon = cbtStatusIcon(status);
    return Semantics(
      button: true,
      enabled: enabled,
      selected: isCurrent,
      label: '$number, ${cbtStatusLabel(context, status)}',
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(
                status == CbtStatus.marked || status == CbtStatus.answeredMarked
                    ? 24
                    : 10,
              ),
              border: Border.all(
                color: isCurrent ? scheme.primary : Colors.transparent,
                width: 3,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  '$number',
                  style: AppTextStyles.labelBold.copyWith(color: onColor),
                ),
                if (icon != null)
                  Positioned(
                    right: 3,
                    top: 2,
                    child: Icon(icon, size: 12, color: onColor),
                  ),
                if (status == CbtStatus.answeredMarked)
                  Positioned(
                    right: 4,
                    bottom: 4,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.white, width: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Legend: every state with its colour, symbol and label.
class CbtLegend extends StatelessWidget {
  const CbtLegend({super.key, this.counts});

  /// Optional count per state, shown after the label.
  final Map<CbtStatus, int>? counts;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        for (final s in CbtStatus.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform.scale(
                scale: 0.6,
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 48,
                  child: CbtCell(
                    number: 0,
                    status: s,
                    isCurrent: false,
                    enabled: true,
                  ),
                ),
              ),
              Text(
                counts == null
                    ? cbtStatusLabel(context, s)
                    : '${cbtStatusLabel(context, s)} (${counts![s] ?? 0})',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
      ],
    );
  }
}

/// Grid of questions grouped by section; only the open section is tappable
/// in sectional-timed tests.
class CbtPalette extends StatelessWidget {
  const CbtPalette({
    super.key,
    required this.state,
    required this.sections,
    required this.sectionNames,
    required this.openRange,
    required this.onTap,
  });

  final MockExamState state;
  final List<SectionRange> sections;
  final List<String> sectionNames;
  final SectionRange openRange;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final counts = <CbtStatus, int>{};
    for (var i = 0; i < state.total; i++) {
      counts.update(state.statusAt(i), (n) => n + 1, ifAbsent: () => 1);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        CbtLegend(counts: counts),
        for (final (si, r) in sections.indexed) ...[
          const SizedBox(height: 16),
          if (si < sectionNames.length)
            Text(sectionNames[si], style: AppTextStyles.labelBold),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = r.start; i < r.end; i++)
                CbtCell(
                  key: ValueKey('cbt-cell-$i'),
                  number: i + 1,
                  status: state.statusAt(i),
                  isCurrent: i == state.current,
                  enabled: i >= openRange.start && i < openRange.end,
                  onTap: () => onTap(i),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
