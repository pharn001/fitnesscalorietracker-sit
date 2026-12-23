import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/fresh_energy_theme.dart';

/// Standard Fresh Energy surface card:
/// 16px border radius, delicate soft shadow in Light mode, tonal border contrast in Dark mode.
class FreshCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final VoidCallback? onTap;

  const FreshCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.backgroundColor,
    this.borderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.fresh;
    final radius = BorderRadius.circular(t.radius);

    final box = Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? t.surface,
        borderRadius: radius,
        border: Border.all(color: borderColor ?? t.border, width: 1),
        boxShadow: t.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Padding(padding: padding, child: child),
              )
            : Padding(padding: padding, child: child),
      ),
    );

    return box;
  }
}

/// Friendly, warm empty state used whenever logs or history are empty.
class FreshEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? accentColor;

  const FreshEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.fresh;
    final highlight = accentColor ?? t.accent;
    final iconColor = highlight == t.water
        ? t.waterText
        : highlight == t.accentSecondary
            ? t.accentSecondaryText
            : highlight == t.overGoal
                ? t.overGoalText
                : t.accentText;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: t.surfaceSubtle,
        borderRadius: BorderRadius.circular(t.radius),
        border: Border.all(color: t.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: t.tint(highlight, opacity: t.isDark ? 0.20 : 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 26, color: iconColor),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: t.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: t.textSecondary,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(actionLabel!),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Reusable section title with optional trailing badge or link.
class FreshSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const FreshSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.fresh;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: t.textPrimary,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: 12,
                    color: t.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Smooth rounded linear progress bar powered by Fresh Energy tokens.
class FreshProgressBar extends StatelessWidget {
  final double value;
  final Color color;
  final double height;

  const FreshProgressBar({
    super.key,
    required this.value,
    required this.color,
    this.height = 8,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.fresh;
    final clamped = value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Container(
            height: height,
            width: double.infinity,
            color: t.surfaceSubtle,
            alignment: Alignment.centerLeft,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              height: height,
              width: constraints.maxWidth * clamped,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(height),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Radial Calorie Ring with rounded arc caps and soft orange over-goal styling.
class FreshCalorieRing extends StatelessWidget {
  final double progress;
  final bool isOverGoal;
  final String bigValue;
  final String label;
  final String subLabel;
  final double size;

  const FreshCalorieRing({
    super.key,
    required this.progress,
    required this.isOverGoal,
    required this.bigValue,
    required this.label,
    required this.subLabel,
    this.size = 186,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.fresh;
    final ringColor = isOverGoal ? t.overGoal : t.accent;
    final labelColor = isOverGoal ? t.overGoalText : t.accentText;

    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeOutCubic,
        builder: (context, animatedProgress, child) {
          return CustomPaint(
            painter: _CalorieRingPainter(
              progress: animatedProgress,
              trackColor: t.ringTrack,
              progressColor: ringColor,
              strokeWidth: 14,
            ),
            child: child,
          );
        },
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: t.tint(ringColor),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: labelColor,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    bigValue,
                    style: t.numberStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      color: t.textPrimary,
                      height: 1.05,
                      letterSpacing: -1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: t.textSecondary,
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

class _CalorieRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  const _CalorieRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final sweepAngle = 2 * math.pi * progress;
      final progressPaint = Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        rect,
        -math.pi / 2,
        sweepAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CalorieRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Option item for [FreshSegmentedControl].
class FreshSegmentOption<T> {
  final T value;
  final String label;
  final IconData? icon;

  const FreshSegmentOption({
    required this.value,
    required this.label,
    this.icon,
  });
}

/// Single-line, non-wrapping pill segmented selector themed with Fresh Energy tokens.
class FreshSegmentedControl<T> extends StatelessWidget {
  final List<FreshSegmentOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  const FreshSegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.fresh;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.surfaceSubtle,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: t.border),
      ),
      child: Row(
        children: options.map((opt) {
          final isSelected = opt.value == selected;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(opt.value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? t.accentButton : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (opt.icon != null) ...[
                        Icon(
                          opt.icon,
                          size: 15,
                          color: isSelected ? t.onAccentButton : t.textSecondary,
                        ),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        opt.label,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: isSelected ? t.onAccentButton : t.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Labeled form field container preventing Lao floating-label overlap on rounded boxes.
class FreshLabeledField extends StatelessWidget {
  final String label;
  final Widget child;

  const FreshLabeledField({
    super.key,
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.fresh;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: t.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

/// Clean Fresh Energy date navigation bar shared across Food and Workout screens.
class FreshDateBar extends StatelessWidget {
  final String formattedDate;
  final VoidCallback onPrevious;
  final VoidCallback onPickDate;
  final VoidCallback onNext;

  const FreshDateBar({
    super.key,
    required this.formattedDate,
    required this.onPrevious,
    required this.onPickDate,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.fresh;
    return FreshCard(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            tooltip: 'ມື້ກ່ອນໜ້າ',
            icon: Icon(Icons.chevron_left_rounded, color: t.textPrimary),
            onPressed: onPrevious,
          ),
          InkWell(
            onTap: onPickDate,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 16,
                    color: t.accentText,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formattedDate,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: t.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'ມື້ຖັດໄປ',
            icon: Icon(Icons.chevron_right_rounded, color: t.textPrimary),
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}
