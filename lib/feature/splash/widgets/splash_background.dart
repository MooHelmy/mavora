import 'package:flutter/material.dart';

import '../../../core/app_colors.dart';

/// Decorative background from the design:
///  • a large soft circle (ellipse) centered on the top-left corner
///  • two layered waves in the bottom-right corner
///
/// All measurements are fractions of the screen so it scales to any phone.
/// Measured on the 470 x 946 mockup frame:
///  - top circle: reaches x = 47.5% on the top edge and y = 21.5% on the left edge
///  - back wave : right edge y = 73.5%  ->  bottom edge x = 39%
///  - front wave: right edge y = 82.6%  ->  bottom edge x = 61%
class SplashBackground extends StatelessWidget {
  const SplashBackground({super.key, required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CustomPaint(painter: _BackgroundPainter(isDark: isDark)),
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  _BackgroundPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final top = isDark ? AppColors.darkBlobTop : AppColors.lightBlobTop;
    final back = isDark ? AppColors.darkBlobBack : AppColors.lightBlobBack;
    final front = isDark ? AppColors.darkBlobFront : AppColors.lightBlobFront;

    // ── Top-left circle (soft gradient: fades toward the corner) ──
    final circle = Rect.fromCenter(
      center: Offset.zero,
      width: w * 0.95,
      height: h * 0.43,
    );
    canvas.drawOval(
      circle,
      Paint()
        ..shader = RadialGradient(
          center: Alignment.topLeft,
          radius: 1.0,
          colors: [top.withValues(alpha: 0.35), top],
          stops: const [0.2, 1.0],
        ).createShader(Rect.fromLTWH(0, 0, w * 0.475, h * 0.215)),
    );

    // ── Bottom-right wave (back) ──
    final backWave = Path()
      ..moveTo(w, h * 0.735)
      ..cubicTo(w * 0.80, h * 0.74, w * 0.62, h * 0.84, w * 0.39, h)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(backWave, Paint()..color = back);

    // ── Bottom-right wave (front) ──
    final frontWave = Path()
      ..moveTo(w, h * 0.826)
      ..cubicTo(w * 0.85, h * 0.83, w * 0.70, h * 0.90, w * 0.61, h)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(frontWave, Paint()..color = front);
  }

  @override
  bool shouldRepaint(_BackgroundPainter old) => old.isDark != isDark;
}
