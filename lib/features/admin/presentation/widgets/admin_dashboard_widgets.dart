import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';

/// Admin dashboard building blocks (navy-and-white SaaS style). Data always
/// comes from the caller (live `/admin/overview` + server-verified access);
/// nothing here holds numbers of its own.

const double _radius = 16;

/// Card surface shared by every dashboard block: white (dark: surface),
/// subtle border and soft navy shadow.
class AdminCard extends StatelessWidget {
  const AdminCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
  });
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: dark ? scheme.surfaceContainer : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      shadowColor: AppColors.cardShadow,
      elevation: dark ? 0 : 2,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Pastel square behind an icon.
class AdminIconTile extends StatelessWidget {
  const AdminIconTile(this.icon, this.color, {super.key, this.size = 40});
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    // Dark theme: lighten the colour so navy / deep tones stay visible.
    final c = Theme.of(context).brightness == Brightness.dark
        ? Color.lerp(color, AppColors.white, 0.35)!
        : color;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: c, size: size * 0.55),
    );
  }
}

/// Top of the dashboard: back control, ExamGenius AI branding and title.
class AdminDashboardHeader extends StatelessWidget {
  const AdminDashboardHeader({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final canPop = Navigator.of(context).canPop();
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 16, 4),
      child: Row(
        children: [
          if (canPop)
            IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => Navigator.of(context).maybePop(),
            )
          else
            const SizedBox(width: 12),
          const AppLogo(size: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.appName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: AppFontWeights.semiBold,
                  ),
                ),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.h3.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? scheme.onSurface
                          : AppColors.homeNavy,
                    ),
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

/// Role card from the server-verified access: Super Admin (full access) or
/// Admin (with its assigned permissions).
class SuperAdminProfileCard extends StatelessWidget {
  const SuperAdminProfileCard({
    super.key,
    required this.role,
    required this.detail,
    required this.superAdmin,
  });
  final String role;
  final String detail;
  final bool superAdmin;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('adminRoleCard'),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(_radius),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.accent, AppColors.primaryDark, AppColors.homeNavy],
      ),
      boxShadow: const [
        BoxShadow(
          color: AppColors.cardShadow,
          blurRadius: 16,
          offset: Offset(0, 6),
        ),
      ],
    ),
    child: Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            superAdmin
                ? Icons.workspace_premium_rounded
                : Icons.shield_outlined,
            color: AppColors.gold,
            size: 28,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                role,
                style: AppTextStyles.h3.copyWith(color: AppColors.white),
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.white.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
        Icon(
          Icons.verified_rounded,
          color: AppColors.white.withValues(alpha: 0.9),
        ),
      ],
    ),
  );
}

/// "Overview" / "Manage" headings with a short accent bar.
class AdminSectionHeader extends StatelessWidget {
  const AdminSectionHeader(this.title, {super.key});
  final String title;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 10),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 18,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                title,
                style: AppTextStyles.h3.copyWith(
                  fontSize: AppFontSizes.xl,
                  color: dark
                      ? Theme.of(context).colorScheme.onSurface
                      : AppColors.homeNavy,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One KPI: icon tile, value, label (label never relies on colour alone).
class AdminMetricCard extends StatelessWidget {
  const AdminMetricCard({
    super.key,
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
    this.compact = false,
  });
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  /// Narrow card (small phones): icon above the text.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      label: '$label: $value',
      child: ExcludeSemantics(
        child: AdminCard(
          child: Builder(
            builder: (context) {
              final text = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      style: AppTextStyles.h2.copyWith(color: scheme.onSurface),
                    ),
                  ),
                  Text(
                    label,
                    style: AppTextStyles.caption.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              );
              // Narrow cards (small phones): icon on top so the label gets
              // the full width and words never break mid-way.
              if (compact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AdminIconTile(icon, color, size: 34),
                    const SizedBox(height: 8),
                    text,
                  ],
                );
              }
              return Row(
                children: [
                  AdminIconTile(icon, color),
                  const SizedBox(width: 10),
                  Expanded(child: text),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Two widgets side by side with equal height (no fixed heights: rows grow
/// with the text); one column on very narrow screens.
class AdminPairGrid extends StatelessWidget {
  const AdminPairGrid({super.key, required this.children, this.gap = 10});
  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      // Two columns down to very narrow screens; stack only below that.
      final single = c.maxWidth < 260;
      if (single) {
        return Column(
          children: [
            for (final (i, w) in children.indexed) ...[
              if (i > 0) SizedBox(height: gap),
              w,
            ],
          ],
        );
      }
      return Column(
        children: [
          for (var i = 0; i < children.length; i += 2) ...[
            if (i > 0) SizedBox(height: gap),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: children[i]),
                  SizedBox(width: gap),
                  Expanded(
                    child: i + 1 < children.length
                        ? children[i + 1]
                        : const SizedBox(),
                  ),
                ],
              ),
            ),
          ],
        ],
      );
    },
  );
}

/// Approved vs to-review questions, with a donut of the two real counts.
class QuestionStatusCard extends StatelessWidget {
  const QuestionStatusCard({
    super.key,
    required this.approved,
    required this.toReview,
  });
  final int approved;
  final int toReview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final total = approved + toReview;
    final pct = total == 0 ? 0 : (approved * 100 / total).round();
    return AdminCard(
      key: const Key('adminQuestionStatus'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardTitle(
            Icons.quiz_outlined,
            AppColors.primary,
            l10n.adminQuestionStatus,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Semantics(
                label: l10n.adminApprovedShare(pct),
                child: SizedBox.square(
                  dimension: 84,
                  child: CustomPaint(
                    painter: _DonutPainter(
                      parts: [approved.toDouble(), toReview.toDouble()],
                      colors: const [AppColors.success, AppColors.warning],
                      track: scheme.surfaceContainerHighest,
                    ),
                    child: Center(
                      child: Text(
                        '$pct%',
                        style: AppTextStyles.labelBold.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _LegendValue(
                      AppColors.success,
                      l10n.adminStatBankApproved,
                      '$approved',
                    ),
                    const SizedBox(height: 10),
                    _LegendValue(
                      AppColors.warning,
                      l10n.adminStatBankPending,
                      '$toReview',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Full-length mocks: completed of started, with a progress bar.
class MockTestStatusCard extends StatelessWidget {
  const MockTestStatusCard({
    super.key,
    required this.completed,
    required this.started,
  });
  final int completed;
  final int started;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final ratio = started == 0 ? 0.0 : (completed / started).clamp(0.0, 1.0);
    return AdminCard(
      key: const Key('adminMockStatus'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardTitle(
            Icons.timer_outlined,
            AppColors.mockTests,
            l10n.adminMockStatus,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _BigNumber(
                  l10n.mockCompleted,
                  '$completed',
                  AppColors.success,
                ),
              ),
              Expanded(
                child: _BigNumber(
                  l10n.adminStarted,
                  '$started',
                  AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              color: AppColors.success,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.adminCompletionRate((ratio * 100).round()),
            style: AppTextStyles.caption.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact system status: icon, value, label (AI calls, papers, jobs).
class AdminStatusCard extends StatelessWidget {
  const AdminStatusCard({
    super.key,
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      label: '$label: $value',
      child: ExcludeSemantics(
        child: AdminCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          // Icon + value on top, the label with the full card width below
          // (no awkward breaks such as "(24 / h)").
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AdminIconTile(icon, color, size: 30),
                  const Spacer(),
                  Text(
                    value,
                    style: AppTextStyles.labelBold.copyWith(
                      color: color,
                      fontSize: AppFontSizes.xl,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One management destination: the whole card is tappable.
class AdminManageCard extends StatelessWidget {
  const AdminManageCard({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.onTap,
  });
  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: '$title. $description',
      child: ExcludeSemantics(
        child: AdminCard(
          onTap: onTap,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AdminIconTile(icon, color, size: 38),
                  const Spacer(),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: AppTextStyles.labelBold.copyWith(
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: AppTextStyles.caption.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  const _CardTitle(this.icon, this.color, this.title);
  final IconData icon;
  final Color color;
  final String title;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      AdminIconTile(icon, color, size: 32),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          title,
          style: AppTextStyles.labelBold.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    ],
  );
}

class _LegendValue extends StatelessWidget {
  const _LegendValue(this.color, this.label, this.value);
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: AppTextStyles.labelBold.copyWith(color: scheme.onSurface),
        ),
      ],
    );
  }
}

class _BigNumber extends StatelessWidget {
  const _BigNumber(this.label, this.value, this.color);
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(value, style: AppTextStyles.h2.copyWith(color: color)),
      Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ],
  );
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.parts,
    required this.colors,
    required this.track,
  });
  final List<double> parts;
  final List<Color> colors;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 12.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, 2 * math.pi, false, base..color = track);
    final total = parts.fold<double>(0, (a, b) => a + b);
    if (total <= 0) return;
    var start = -math.pi / 2;
    for (final (i, v) in parts.indexed) {
      final sweep = v / total * 2 * math.pi;
      if (sweep > 0) {
        canvas.drawArc(
          rect,
          start,
          sweep,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke
            ..strokeCap = StrokeCap.butt
            ..color = colors[i % colors.length],
        );
      }
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.parts.toString() != parts.toString() || old.track != track;
}

/// Loading placeholder with the dashboard's own shapes.
class AdminDashboardSkeleton extends StatelessWidget {
  const AdminDashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      Skeleton(height: 72),
      SizedBox(height: AppSpacing.sm),
      Skeleton(height: 72),
      SizedBox(height: AppSpacing.sm),
      Skeleton(height: 140),
    ],
  );
}
