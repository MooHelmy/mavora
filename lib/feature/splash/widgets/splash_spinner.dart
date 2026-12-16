import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/app_colors.dart';

/// Loader from the design: a faint full ring with a bright arc on top of it,
/// rotating continuously. Honors "reduce motion" by staying still.
class SplashSpinner extends StatefulWidget {
  const SplashSpinner({super.key, required this.size, required this.isDark});

  final double size;
  final bool isDark;

  @override
  State<SplashSpinner> createState() => _SplashSpinnerState();
}

class _SplashSpinnerState extends State<SplashSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: RotationTransition(
        turns: _controller,
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _SpinnerPainter(isDark: widget.isDark),
        ),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  _SpinnerPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.095;
    final rect = (Offset.zero & size).deflate(stroke / 2);

    // Faint track (full ring)
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = AppColors.spinner.withValues(alpha: isDark ? 0.20 : 0.30),
    );

    // Bright arc, ~110°, with a tail that fades out
    const sweep = math.pi * 0.62;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke
        ..shader = SweepGradient(
          startAngle: 0,
          endAngle: sweep,
          colors: [
            AppColors.spinner.withValues(alpha: 0.35),
            AppColors.spinner,
          ],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_SpinnerPainter old) => old.isDark != isDark;
}
