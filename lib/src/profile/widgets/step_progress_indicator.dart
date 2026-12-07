import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class StepProgressIndicator extends StatelessWidget {
  const StepProgressIndicator({
    super.key,
    required this.currentStep,
    this.totalSteps = 4,
    this.progress,
    this.size = 76,
  });

  final int currentStep;
  final int totalSteps;

  final double? progress;
  final double size;

  @override
  Widget build(BuildContext context) {
    final double resolvedProgress =
        (progress ?? (totalSteps > 0 ? currentStep / totalSteps : 0)).clamp(
          0.0,
          1.0,
        );

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _StepRingPainter(progress: resolvedProgress),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Step',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textColor,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                '$currentStep/$totalSteps',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepRingPainter extends CustomPainter {
  _StepRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const double strokeWidth = 3.5;
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (size.width - strokeWidth) / 2;

    final Paint fillPaint = Paint()
      ..color = const Color(0xFFFAF6EE)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, fillPaint);

    final Paint trackPaint = Paint()
      ..color = const Color(0xFFF3E8D2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final Paint progressPaint = Paint()
        ..color = AppColors.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StepRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
