import 'package:flutter/material.dart';

import '../onboarding_style.dart';

/// Background of the onboarding design (dark or light):
///  • a soft circle centered on the top-left corner
///  • a soft wave in the bottom-right corner
class OnboardingBackground extends StatelessWidget {
  const OnboardingBackground({super.key});

  @override
  Widget build(BuildContext context) {
    Ob.sync(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Ob.bgTop, Ob.bg],
        ),
      ),
      child: SizedBox.expand(child: CustomPaint(painter: _Painter(Ob.circle))),
    );
  }
}

class _Painter extends CustomPainter {
  const _Painter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()..color = color;

    // Top-left circle: reaches ~31% of the width and ~20% of the height
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: w * 0.62, height: h * 0.40),
      paint,
    );

    // Bottom-right wave
    final wave = Path()
      ..moveTo(w, h * 0.80)
      ..cubicTo(w * 0.92, h * 0.82, w * 0.82, h * 0.90, w * 0.74, h)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(wave, paint);
  }

  @override
  bool shouldRepaint(_Painter old) => old.color != color;
}
