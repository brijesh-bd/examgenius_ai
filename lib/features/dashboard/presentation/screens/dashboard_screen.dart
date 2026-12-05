import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routes/app_router.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/exam_tile.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/exam_category_cards.dart';

/// Current Affairs tile on Home. Hidden for now (2026-12-03) until verified
/// records are added; the screen, route (/current-affairs) and backend stay.
/// Set to true to show it again.
const kShowCurrentAffairs = false;

/// Faint corner illustrations per exam category (unknown ids: the category icon).
const _categoryWatermarks = <String, IconData>{
  'railway': Icons.train_rounded,
  'ssc': Icons.account_balance_rounded,
  'banking': Icons.savings_rounded,
};

/// Student home: navy greeting header + "Choose Your Exam" card grid.
/// Exam categories come from [examCatalogProvider]; module tiles follow them.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final catalog = ref.watch(examCatalogProvider);

    final modules = <Widget>[
      ExamTile(
        title: l10n.mockTests,
        subtitle: l10n.mockTestsSub,
        icon: Icons.assignment_turned_in_rounded,
        watermark: Icons.track_changes_rounded,
        color: AppColors.mockTests,
        onTap: () => context.push(AppRoutes.mockTests),
      ),
      ExamTile(
        title: l10n.aiStudyNotes,
        subtitle: l10n.aiStudyNotesSub,
        icon: Icons.auto_stories_rounded,
        watermark: Icons.menu_book_outlined,
        color: AppColors.studyNotes,
        onTap: () => context.push(AppRoutes.notes),
      ),
      if (kShowCurrentAffairs)
        ExamTile(
          title: l10n.currentAffairs,
          subtitle: l10n.currentAffairsSub,
          icon: Icons.newspaper_rounded,
          watermark: Icons.public_rounded,
          color: AppColors.currentAffairs,
          onTap: () => context.push(AppRoutes.currentAffairs),
        ),
      ExamTile(
        title: l10n.previousYearPapers,
        subtitle: l10n.previousYearSub,
        icon: Icons.description_rounded,
        watermark: Icons.article_outlined,
        color: AppColors.previousYear,
        onTap: () => context.openComingSoon(l10n.previousYearPapers),
      ),
    ];

    final List<Widget> categoryTiles = catalog.when(
      loading: () => const [
        Skeleton(height: 200),
        Skeleton(height: 200),
        Skeleton(height: 200),
      ],
      error: (_, _) => const [],
      data: (cats) => [
        for (final c in cats)
          () {
            final style = categoryStyle(context, c);
            return ExamTile(
              title: style.shortLabel,
              subtitle: c.exams
                  .take(4)
                  .map((e) => shortExamName(e.name))
                  .join(', '),
              icon: style.icon,
              watermark: _categoryWatermarks[c.id] ?? style.icon,
              color: style.color,
              onTap: () => context.push(AppRoutes.prepareFor(c.id)),
            );
          }(),
      ],
    );

    return Scaffold(
      backgroundColor: scheme.surfaceContainerLowest,
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(examCatalogProvider.future),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const _GreetingHeader(),
            ResponsiveCenter(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _SectionTitle(),
                  const SizedBox(height: 14),
                  if (catalog.value?.isEmpty ?? false)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: StateMessage(
                        icon: Icons.school_outlined,
                        title: l10n.comingSoon,
                      ),
                    ),
                  if (catalog.hasError && !catalog.isLoading)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: StateMessage(
                        icon: Icons.wifi_off_rounded,
                        title: l10n.errorGeneric,
                        actionLabel: l10n.retry,
                        onAction: () => ref.invalidate(examCatalogProvider),
                      ),
                    ),
                  ExamTileGrid(children: [...categoryTiles, ...modules]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Graduation-cap badge + "Choose Your Exam".
class _SectionTitle extends StatelessWidget {
  const _SectionTitle();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.school_rounded,
            color: AppColors.primaryDark,
            size: 30,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              context.l10n.homeChooseExam,
              style: AppTextStyles.homeSectionTitle.copyWith(
                color: scheme.onSurface,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GreetingHeader extends ConsumerWidget {
  const _GreetingHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final rawName = ref.watch(
      sessionProvider.select((u) => u?.name.trim() ?? ''),
    );
    final name = rawName.isEmpty
        ? l10n.defaultStudentName
        : rawName.split(RegExp(r'\s+')).first;
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? l10n.greetingMorning(name)
        : hour < 17
        ? l10n.greetingAfternoon(name)
        : l10n.greetingEvening(name);
    // The name is highlighted in gold wherever the translation places it.
    final at = greeting.indexOf(name);
    final spans = at < 0
        ? [TextSpan(text: greeting)]
        : [
            TextSpan(text: greeting.substring(0, at)),
            TextSpan(text: name, style: AppTextStyles.greetingName),
            TextSpan(text: greeting.substring(at + name.length)),
          ];

    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: AppColors.homeHeaderGradient,
            ),
            child: CustomPaint(
              painter: _HeaderWavePainter(scheme.surfaceContainerLowest),
            ),
          ),
        ),
        // Decorative open book, bottom-right.
        Positioned(
          right: 28,
          bottom: 34,
          child: ExcludeSemantics(
            child: Icon(
              Icons.menu_book_outlined,
              size: 92,
              color: AppColors.primary.withValues(alpha: 0.30),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: ResponsiveCenter(
            padding: const EdgeInsets.fromLTRB(22, 16, 18, 64),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // One line like the design; shrinks for long names.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text.rich(
                          TextSpan(children: spans),
                          maxLines: 1,
                          style: AppTextStyles.greeting,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.keepLearning,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.greetingSub,
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: 48,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.gold,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _CircleButton(
                  tooltip: l10n.profile,
                  onTap: () => context.push(AppRoutes.profile),
                  background: AppColors.white,
                  child: const Icon(
                    Icons.person_rounded,
                    color: AppColors.primaryDark,
                    size: 34,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Soft wave where the navy header meets the page.
class _HeaderWavePainter extends CustomPainter {
  _HeaderWavePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(0, h - 8)
      ..quadraticBezierTo(w * 0.18, h - 46, w * 0.45, h - 34)
      ..quadraticBezierTo(w * 0.75, h - 20, w, h - 40)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_HeaderWavePainter old) => old.color != color;
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.tooltip,
    required this.onTap,
    required this.background,
    required this.child,
  });
  final String tooltip;
  final VoidCallback onTap;
  final Color background;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        elevation: 4,
        shadowColor: AppColors.navyDeep.withValues(alpha: 0.4),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(dimension: 60, child: Center(child: child)),
        ),
      ),
    );
  }
}
