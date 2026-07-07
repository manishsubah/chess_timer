import 'dart:math';

import 'package:flutter/material.dart';

import 'package:chess_timer/app/constants/app_constants.dart';
import 'package:chess_timer/design_system/colors.dart';

class ArcTimerProgress extends StatelessWidget {
  const ArcTimerProgress({
    super.key,
    required this.progress,
    required this.isActive,
    required this.child,
    this.size = 240,
  });

  final double progress;
  final bool isActive;
  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ArcTimerPainter(
          progress: progress,
          isActive: isActive,
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _ArcTimerPainter extends CustomPainter {
  _ArcTimerPainter({
    required this.progress,
    required this.isActive,
  });

  final double progress;
  final bool isActive;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 8;
    const startAngle = AppConstants.arcStartAngle;
    const sweepAngle = AppConstants.arcSweepAngle;

    final trackPaint = Paint()
      ..color = isActive ? AppColors.arcTrack : AppColors.arcProgressInactive.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = isActive ? AppColors.arcProgressActive : AppColors.arcProgressInactive
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(rect, startAngle, sweepAngle, false, trackPaint);
    canvas.drawArc(
      rect,
      startAngle,
      sweepAngle * progress.clamp(0, 1),
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ArcTimerPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isActive != isActive;
  }
}
