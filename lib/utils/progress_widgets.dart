import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// Glassmorphic card matching the app's existing dark cyber aesthetic.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? borderRadius;
  final Color? borderColor;
  final double borderWidth;
  final List<Color>? gradientColors;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
    this.borderColor,
    this.borderWidth = 1.0,
    this.gradientColors,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? 24.r;
    final container = Container(
      margin: margin,
      padding: padding ?? EdgeInsets.all(28.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors ??
              [
                Colors.white.withOpacity(0.11),
                Colors.white.withOpacity(0.03),
              ],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ?? Colors.white.withOpacity(0.14),
          width: borderWidth,
        ),
      ),
      child: child,
    );

    if (onTap == null) return container;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        splashColor: Colors.blueAccent.withOpacity(0.15),
        highlightColor: Colors.white.withOpacity(0.04),
        child: container,
      ),
    );
  }
}

/// Subtle ambient cyber glow backdrop matching HomeScreen.
class CyberAmbientGlow extends StatelessWidget {
  final Color? accentColor;

  const CyberAmbientGlow({super.key, this.accentColor});

  @override
  Widget build(BuildContext context) {
    final accent = accentColor ?? Colors.blueAccent;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Container(
          height: 520.h,
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -1.0),
              radius: 1.1,
              colors: [
                accent.withOpacity(0.18),
                const Color(0xFF232526).withOpacity(0.28),
                Colors.transparent,
              ],
              stops: const [0.0, 0.45, 1.0],
            ),
          ),
        ),
      ),
    );
  }
}

/// Animated gradient circular progress ring drawn with CustomPainter.
class CircularProgressRing extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final double size;
  final double strokeWidth;
  final List<Color> gradientColors;
  final Color trackColor;
  final Widget? center;
  final Duration duration;

  const CircularProgressRing({
    super.key,
    required this.progress,
    required this.size,
    this.strokeWidth = 10,
    this.gradientColors = const [Colors.blueAccent, Color(0xFF00E5FF)],
    this.trackColor = const Color(0x26FFFFFF),
    this.center,
    this.duration = const Duration(milliseconds: 900),
  });

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: clamped),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(size, size),
                painter: _RingPainter(
                  progress: animatedValue,
                  strokeWidth: strokeWidth,
                  gradientColors: gradientColors,
                  trackColor: trackColor,
                ),
              ),
              if (center != null) center!,
            ],
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final List<Color> gradientColors;
  final Color trackColor;

  _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.gradientColors,
    required this.trackColor,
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

    if (progress <= 0.001) return;

    final sweepAngle = 2 * math.pi * progress;

    // Soft glow behind active arc
    final glowPaint = Paint()
      ..color = gradientColors.last.withOpacity(0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 4
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    canvas.drawArc(rect, -math.pi / 2, sweepAngle, false, glowPaint);

    final shader = SweepGradient(
      startAngle: -math.pi / 2,
      endAngle: 1.5 * math.pi,
      colors: [gradientColors.first, gradientColors.last, gradientColors.first],
      stops: const [0.0, 0.7, 1.0],
      transform: const GradientRotation(-math.pi / 2),
    ).createShader(rect);

    final progressPaint = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi / 2, sweepAngle, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.trackColor != trackColor;
  }
}

/// Animated linear gradient progress bar.
class GradientProgressBar extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final double height;
  final List<Color> gradientColors;
  final Color? trackColor;
  final Duration duration;

  const GradientProgressBar({
    super.key,
    required this.progress,
    this.height = 8,
    this.gradientColors = const [Colors.blueAccent, Color(0xFF00E5FF)],
    this.trackColor,
    this.duration = const Duration(milliseconds: 700),
  });

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        return Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            color: trackColor ?? Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(height),
          ),
          alignment: Alignment.centerLeft,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: clamped),
            duration: duration,
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              final fillWidth = maxWidth * value;
              if (fillWidth <= 0) return const SizedBox.shrink();
              return Container(
                height: height,
                width: fillWidth,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: gradientColors),
                  borderRadius: BorderRadius.circular(height),
                  boxShadow: [
                    BoxShadow(
                      color: gradientColors.last.withOpacity(0.35),
                      blurRadius: 6,
                      offset: const Offset(0, 0),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

/// Small colored status pill used in cards and headers.
class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 9.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.16),
        borderRadius: BorderRadius.circular(34.r),
        border: Border.all(color: color.withOpacity(0.45), width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: color, size: 36.sp),
            SizedBox(width: 10.w),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 30.sp,
              fontFamily: 'osemibold',
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}
