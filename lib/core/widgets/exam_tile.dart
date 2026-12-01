import 'package:flutter/material.dart';

import '../theme/app_typography.dart';

/// Responsive grid of equal-height [ExamTile]s: 3 columns on phones, 6 on
/// wide screens. Height grows with the text scale so nothing overflows.
class ExamTileGrid extends StatelessWidget {
  const ExamTileGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, c) => GridView(
        shrinkWrap: true,
        // No inherited safe-area padding (it added a gap above the grid).
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: c.maxWidth >= 600 ? 6 : 3,
          mainAxisSpacing: 14,
          crossAxisSpacing: 10,
          // Fixed chrome (icon, arrow, padding) + title and two subtitle lines.
          mainAxisExtent: 118 + 72 * textScale,
        ),
        children: children,
      ),
    );
  }
}

/// Tinted card: rounded-square icon, bold title, two-line subtitle, a faint
/// [watermark] illustration bottom-left, soft waves and an arrow button
/// bottom-right (or a check mark when [selected] is non-null).
class ExamTile extends StatelessWidget {
  const ExamTile({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
    this.subtitle,
    this.selected,
    this.watermark,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  /// Large faint icon in the bottom-left corner (decorative).
  final IconData? watermark;

  /// `null` = navigation card (arrow); true/false = selectable card (check).
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isOn = selected ?? false;
    final surface = scheme.surface;
    final bg = Color.lerp(
      surface,
      color,
      isOn ? 0.22 : (isDark ? 0.18 : 0.09),
    )!;
    final bgTop = Color.lerp(surface, color, isDark ? 0.10 : 0.02)!;
    final radius = BorderRadius.circular(22);

    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: color.withValues(alpha: isOn ? 1 : 0.6),
                width: isOn ? 2 : 1.4,
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [bgTop, bg],
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.16),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _WavePainter(color)),
                  ),
                  if (watermark != null)
                    Positioned(
                      left: 10,
                      bottom: 10,
                      child: ExcludeSemantics(
                        child: Icon(
                          watermark,
                          size: 40,
                          color: color.withValues(alpha: 0.22),
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 14, 4, 10),
                    child: Column(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color.lerp(color, Colors.white, 0.18)!,
                                color,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: color.withValues(alpha: 0.35),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(icon, color: Colors.white, size: 24),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.homeTileTitle.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        if (subtitle != null && subtitle!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            subtitle!,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.homeTileSub.copyWith(
                              color: scheme.onSurface.withValues(alpha: 0.78),
                            ),
                          ),
                        ],
                        const Spacer(),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: isOn ? color : scheme.surface,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: color.withValues(alpha: 0.25),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Icon(
                              selected == null
                                  ? Icons.arrow_forward_rounded
                                  : (isOn
                                        ? Icons.check_rounded
                                        : Icons.add_rounded),
                              size: 18,
                              color: isOn ? Colors.white : color,
                            ),
                          ),
                        ),
                      ],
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

/// Two soft overlapping waves along the bottom of each tile.
class _WavePainter extends CustomPainter {
  _WavePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    Path wave(double a, double b, double c) => Path()
      ..moveTo(0, h * a)
      ..quadraticBezierTo(w * 0.32, h * b, w * 0.62, h * c)
      ..quadraticBezierTo(w * 0.85, h * (c + 0.09), w, h * (a + 0.02))
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      wave(0.74, 0.66, 0.80),
      Paint()..color = color.withValues(alpha: 0.08),
    );
    canvas.drawPath(
      wave(0.86, 0.80, 0.92),
      Paint()..color = color.withValues(alpha: 0.14),
    );
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.color != color;
}
