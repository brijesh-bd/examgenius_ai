import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_error_text.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../practice_test/domain/practice_models.dart';
import '../../../subscription/domain/subscription_models.dart';
import '../../../subscription/presentation/widgets/upgrade_sheet.dart';
import '../../domain/mock_test_models.dart';

String reportReasonText(AppLocalizations l10n, ReportReason r) => switch (r) {
  ReportReason.wrongAnswer => l10n.reportWrongAnswer,
  ReportReason.unclear => l10n.reportUnclear,
  ReportReason.wrongLanguage => l10n.reportWrongLanguage,
  ReportReason.wrongTopic => l10n.reportWrongTopic,
  ReportReason.duplicate => l10n.reportDuplicate,
  ReportReason.other => l10n.reportOther,
};

String difficultyText(AppLocalizations l10n, MockDifficulty d) => switch (d) {
  MockDifficulty.mixed => l10n.mockMixed,
  MockDifficulty.easy => l10n.difficultyEasy,
  MockDifficulty.medium => l10n.difficultyMedium,
  MockDifficulty.hard => l10n.difficultyHard,
};

String mockKindTitle(AppLocalizations l10n, MockKind k) => switch (k) {
  MockKind.full => l10n.mockFullLength,
  MockKind.subject => l10n.mockSubjectWise,
  MockKind.chapter => l10n.mockChapterWise,
  MockKind.custom => l10n.mockCustom,
};

/// 2 → "2", 0.25 → "0.25".
String marksText(double v) => v == v.roundToDouble()
    ? v.toStringAsFixed(0)
    : '${double.parse(v.toStringAsFixed(2))}';

/// Opens the test engine with a session the backend prepared: full-length
/// tests run on the CBT exam screen; older subject / chapter / custom tests
/// (resumed from history) keep the practice engine.
void openMockTest(BuildContext context, PracticeSession session) =>
    session.mock?.kind == MockKind.full
    ? context.push(AppRoutes.mockExam, extra: session)
    : context.push(AppRoutes.mockTest, extra: PreparedSource(session));

/// Shows why a test could not start. For MOCK_INSUFFICIENT it shows the
/// available count and, when allowed, offers to start with that many.
/// Returns true when the student chose "Start with N questions".
Future<bool> showMockStartError(
  BuildContext context,
  Object error, {
  required bool allowPartial,
  int minCount = 5,
}) async {
  final l10n = context.l10n;
  // Daily mock limit of the plan → the shared upgrade sheet.
  final limit = PlanLimitHit.from(error);
  if (limit != null) {
    await showUpgradeSheet(context, limit);
    return false;
  }
  if (error is ApiException && error.code == 'MOCK_INSUFFICIENT') {
    final available = (error.details['available'] as num? ?? 0).toInt();
    final requested = (error.details['requested'] as num? ?? 0).toInt();
    final canPartial = allowPartial && available >= minCount;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        icon: const Icon(
          Icons.inventory_2_outlined,
          color: AppColors.secondary,
        ),
        title: Text(l10n.mockInsufficientTitle),
        content: Text(l10n.mockInsufficientBody(available, requested)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l10n.mockTryOther),
          ),
          if (canPartial)
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: () => Navigator.pop(c, true),
              child: Text(l10n.mockStartWith(available)),
            ),
        ],
      ),
    );
    return ok ?? false;
  }
  if (!context.mounted) return false;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(switch (error) {
          ApiException(code: 'PATTERN_UNAVAILABLE') =>
            l10n.mockPatternUnverified,
          // Unpublished or replaced by an admin since the list was loaded.
          ApiException(code: 'PAPER_UNAVAILABLE') => l10n.mockPaperUnavailable,
          _ => apiErrorText(l10n, error),
        }),
      ),
    );
  return false;
}

/// Coloured icon + title + subtitle tile used for the four test types.
class MockKindTile extends StatelessWidget {
  const MockKindTile({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.labelBold),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              trailing ??
                  Icon(
                    Icons.chevron_right_rounded,
                    color: onTap == null
                        ? scheme.outline
                        : scheme.onSurfaceVariant,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
