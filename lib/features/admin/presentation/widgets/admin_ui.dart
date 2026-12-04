import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'admin_dashboard_widgets.dart';

export 'admin_dashboard_widgets.dart';

/// Shared building blocks of every admin screen (same design language as the
/// Admin Dashboard: navy and white, rounded cards, pastel tones). Pure UI:
/// screens pass their real data and actions in.

/// Status colours with a meaning (always shown with a text label too).
enum AdminTone {
  neutral,
  info,
  success,
  warning,
  danger,
  ai;

  Color color(BuildContext context) => switch (this) {
    neutral => Theme.of(context).colorScheme.onSurfaceVariant,
    info => AppColors.primary,
    success => AppColors.success,
    warning => AppColors.warning,
    danger => AppColors.error,
    ai => AppColors.accent,
  };
}

/// App bar of every admin screen: back navigation, navy title, optional
/// subtitle and actions.
PreferredSizeWidget adminAppBar(
  BuildContext context, {
  required String title,
  String? subtitle,
  List<Widget>? actions,
}) {
  final scheme = Theme.of(context).colorScheme;
  final dark = Theme.of(context).brightness == Brightness.dark;
  return AppBar(
    centerTitle: false,
    backgroundColor: dark ? scheme.surface : AppColors.lightScaffold,
    surfaceTintColor: Colors.transparent,
    scrolledUnderElevation: 1,
    // Tight next to the back arrow; normal inset when there is none.
    titleSpacing: (ModalRoute.of(context)?.canPop ?? false) ? 0 : 16,
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.h3.copyWith(
            fontSize: AppFontSizes.xl,
            color: dark ? scheme.onSurface : AppColors.homeNavy,
          ),
        ),
        if (subtitle != null)
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
      ],
    ),
    actions: actions,
  );
}

/// Small rounded label: "Published", "Super Admin", "Failed" …
class AdminStatusBadge extends StatelessWidget {
  const AdminStatusBadge(this.label, this.tone, {super.key, this.icon});
  final String label;
  final AdminTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = tone.color(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: c),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: c,
                fontWeight: AppFontWeights.semiBold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One statistic for [AdminStatGrid].
typedef AdminStat = ({
  IconData icon,
  AdminTone tone,
  String value,
  String label,
});

/// Statistics in two columns (icon above the text on narrow cards).
class AdminStatGrid extends StatelessWidget {
  const AdminStatGrid(this.stats, {super.key});
  final List<AdminStat> stats;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final compact = (c.maxWidth - 10) / 2 < 150;
      return AdminPairGrid(
        children: [
          for (final s in stats)
            AdminMetricCard(
              compact: compact,
              icon: s.icon,
              color: s.tone.color(context),
              value: s.value,
              label: s.label,
            ),
        ],
      );
    },
  );
}

/// Search field in the admin style.
class AdminSearchBar extends StatelessWidget {
  const AdminSearchBar({
    super.key,
    required this.hint,
    required this.onChanged,
    this.controller,
    this.onSubmitted,
    this.fieldKey,
  });
  final String hint;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextEditingController? controller;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return TextField(
      key: fieldKey,
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search_rounded),
        filled: true,
        fillColor: dark ? scheme.surfaceContainer : AppColors.white,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
      ),
    );
  }
}

/// One filter option of [AdminFilterBar].
typedef AdminFilter = ({
  String label,
  bool selected,
  VoidCallback onTap,
  Key? key,
});

/// Horizontally scrolling filter chips (never overflows).
class AdminFilterBar extends StatelessWidget {
  const AdminFilterBar(this.filters, {super.key});
  final List<AdminFilter> filters;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final f in filters)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              key: f.key,
              label: Text(f.label),
              selected: f.selected,
              showCheckmark: false,
              onSelected: (_) => f.onTap(),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
      ],
    ),
  );
}

class AdminEmptyState extends StatelessWidget {
  const AdminEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.body,
  });
  final IconData icon;
  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: StateMessage(icon: icon, title: title, body: body),
  );
}

class AdminErrorState extends StatelessWidget {
  const AdminErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => StateMessage(
    icon: Icons.cloud_off_rounded,
    title: message,
    actionLabel: context.l10n.retry,
    onAction: onRetry,
  );
}

class AdminLoadingState extends StatelessWidget {
  const AdminLoadingState({super.key, this.blocks = 3});
  final int blocks;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < blocks; i++) ...[
        Skeleton(height: i == 0 ? 72 : 110),
        const SizedBox(height: 10),
      ],
    ],
  );
}

/// Action button sizes that work inside rows and dialogs (never full-width).
class AdminActionButton extends StatelessWidget {
  const AdminActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.primary = false,
    this.danger = false,
    this.loading = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool primary;
  final bool danger;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    const size = Size(0, 44);
    final child = loading
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(label);
    final onTap = loading ? null : onPressed;
    if (primary) {
      return FilledButton.icon(
        style: FilledButton.styleFrom(
          minimumSize: size,
          backgroundColor: danger ? AppColors.error : null,
        ),
        onPressed: onTap,
        icon: Icon(icon ?? Icons.check_rounded, size: 18),
        label: child,
      );
    }
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        minimumSize: size,
        foregroundColor: danger ? AppColors.error : null,
        side: danger ? const BorderSide(color: AppColors.error) : null,
      ),
      onPressed: onTap,
      icon: Icon(icon ?? Icons.chevron_right_rounded, size: 18),
      label: child,
    );
  }
}

/// Asks before a sensitive action; true = confirmed.
Future<bool> showAdminConfirmation(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool danger = false,
  Key? confirmKey,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        icon: Icon(
          danger ? Icons.warning_amber_rounded : Icons.help_outline_rounded,
          color: danger ? AppColors.error : AppColors.primary,
        ),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: Text(d.l10n.cancel),
          ),
          TextButton(
            key: confirmKey ?? const Key('adminConfirm'),
            style: danger
                ? TextButton.styleFrom(foregroundColor: AppColors.error)
                : null,
            onPressed: () => Navigator.pop(d, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    ) ??
    false;

/// A titled card grouping related details or actions.
class AdminDetailSection extends StatelessWidget {
  const AdminDetailSection({
    super.key,
    required this.title,
    required this.children,
    this.icon,
    this.tone = AdminTone.info,
  });
  final String title;
  final List<Widget> children;
  final IconData? icon;
  final AdminTone tone;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                AdminIconTile(icon!, tone.color(context), size: 30),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.labelBold.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    ),
  );
}

/// "Label ……… value" line inside a detail section.
class AdminInfoRow extends StatelessWidget {
  const AdminInfoRow(this.label, this.value, {super.key});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: AppTextStyles.bodySmall.copyWith(
                color: scheme.onSurface,
                fontWeight: AppFontWeights.semiBold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Page body: responsive width, padding, pull-to-refresh.
class AdminPage extends StatelessWidget {
  const AdminPage({super.key, required this.children, this.onRefresh});
  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final list = ResponsiveCenter(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: children,
      ),
    );
    return onRefresh == null
        ? list
        : RefreshIndicator(onRefresh: onRefresh!, child: list);
  }
}
