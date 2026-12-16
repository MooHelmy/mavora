import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../convert/widgets/convert_art.dart' show CloudBlob, LeafCluster;
import '../../download_flow/flow_palette.dart';
import '../../onboarding/widgets/art_common.dart' show SparkBurst;

/// Bright-blue clapperboard with a white play triangle.
class BlueClapper extends StatelessWidget {
  const BlueClapper({super.key, required this.width});

  final double width;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(width, width * 0.86), painter: const _BlueClapperPainter());
}

class _BlueClapperPainter extends CustomPainter {
  const _BlueClapperPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, h * 0.30, w, h * 0.70),
      Radius.circular(w * 0.09),
    );
    canvas.drawRRect(
      body.shift(Offset(0, h * 0.05)),
      Paint()
        ..color = const Color(0xFF1F63E6).withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4DA6FF), Color(0xFF1F63E6)],
        ).createShader(Offset.zero & size),
    );

    // striped bar
    canvas.save();
    canvas.translate(0, h * 0.28);
    canvas.rotate(-0.2);
    final barH = h * 0.2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, -barH, w, barH), Radius.circular(w * 0.04)),
      Paint()..color = const Color(0xFF2F78E8),
    );
    const stripes = 6;
    final sw = w / stripes;
    for (var i = 0; i < stripes; i += 2) {
      final x = i * sw + sw * 0.2;
      canvas.drawPath(
        Path()
          ..moveTo(x, 0)
          ..lineTo(x + sw, 0)
          ..lineTo(x + sw + sw * 0.5, -barH)
          ..lineTo(x + sw * 0.5, -barH)
          ..close(),
        Paint()..color = Colors.white.withValues(alpha: 0.92),
      );
    }
    canvas.restore();

    // play
    final cx = w * 0.5;
    final cy = h * 0.66;
    canvas.drawPath(
      Path()
        ..moveTo(cx - w * 0.09, cy - w * 0.14)
        ..lineTo(cx + w * 0.17, cy)
        ..lineTo(cx - w * 0.09, cy + w * 0.14)
        ..close(),
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_BlueClapperPainter old) => false;
}

/// Purple-blue "AI" processor chip.
class AiChip extends StatelessWidget {
  const AiChip({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: CustomPaint(painter: const _ChipPinsPainter())),
          Container(
            width: size * 0.78,
            height: size * 0.78,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(size * 0.16),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFA796FF), Color(0xFF5B5BEA)],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 2),
              boxShadow: [
                BoxShadow(color: const Color(0xFF6C58E8).withValues(alpha: 0.45), blurRadius: 14),
              ],
            ),
            child: Text(
              'AI',
              style: TextStyle(
                color: Colors.white,
                fontSize: size * 0.38,
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChipPinsPainter extends CustomPainter {
  const _ChipPinsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF9C8BFF);
    final w = size.width;
    const n = 4;
    final inner = w * 0.11;
    for (var i = 0; i < n; i++) {
      final t = w * (0.24 + i * 0.17);
      const len = 6.0;
      const thick = 3.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(t, inner - len, thick, len + 2), const Radius.circular(1.5)),
        paint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(t, w - inner - 2, thick, len + 2), const Radius.circular(1.5)),
        paint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(inner - len, t, len + 2, thick), const Radius.circular(1.5)),
        paint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(w - inner - 2, t, len + 2, thick), const Radius.circular(1.5)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_ChipPinsPainter old) => false;
}

class _Hero extends StatelessWidget {
  const _Hero({required this.height, required this.children});

  final double height;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: FittedBox(
        fit: BoxFit.contain,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 360,
            height: 170,
            child: Stack(clipBehavior: Clip.none, children: children),
          ),
        ),
      ),
    );
  }
}

/// Clapperboard + AI chip (processing and file-picker screens).
class StudioClapperHero extends StatelessWidget {
  const StudioClapperHero({super.key, this.height = 140});

  final double height;

  @override
  Widget build(BuildContext context) {
    return _Hero(
      height: height,
      children: const [
        Positioned(left: 18, top: 92, child: CloudBlob(width: 324, height: 74)),
        Positioned(left: 8, top: 52, child: LeafCluster(width: 128, height: 108)),
        Positioned(right: 8, top: 52, child: LeafCluster(width: 128, height: 108, flip: true)),
        Positioned(left: 104, top: 16, child: BlueClapper(width: 150)),
        Positioned(left: 238, top: 28, child: AiChip(size: 74)),
      ],
    );
  }
}

/// Video card with "CC" + translation bubble (studio home).
class StudioCcHero extends StatelessWidget {
  const StudioCcHero({super.key, this.height = 150});

  final double height;

  @override
  Widget build(BuildContext context) {
    return _Hero(
      height: height,
      children: [
        const Positioned(left: 16, top: 90, child: CloudBlob(width: 328, height: 76)),
        const Positioned(left: 6, top: 50, child: LeafCluster(width: 128, height: 108)),
        const Positioned(right: 6, top: 50, child: LeafCluster(width: 128, height: 108, flip: true)),

        // card behind (depth)
        Positioned(
          left: 82,
          top: 28,
          child: Container(
            width: 168,
            height: 112,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: const Color(0xFF1F63E6).withValues(alpha: 0.55),
            ),
          ),
        ),
        // main card
        Positioned(
          left: 70,
          top: 18,
          child: Container(
            width: 176,
            height: 118,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF4DA6FF), Color(0xFF1F63E6)],
              ),
              boxShadow: [
                BoxShadow(color: const Color(0xFF1F63E6).withValues(alpha: 0.4), blurRadius: 16),
              ],
            ),
            child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 64),
          ),
        ),
        // CC badge
        Positioned(
          left: 200,
          top: 98,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(9),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 8)],
            ),
            child: const Text(
              'CC',
              style: TextStyle(
                color: Color(0xFF1F63E6),
                fontWeight: FontWeight.w800,
                fontSize: 22,
                height: 1,
              ),
            ),
          ),
        ),
        // translate bubble
        Positioned(
          left: 232,
          top: 22,
          child: Transform.rotate(
            angle: 0.06,
            child: Container(
              width: 70,
              height: 68,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFA796FF), Color(0xFF6C58E8)],
                ),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF6C58E8).withValues(alpha: 0.4), blurRadius: 14),
                ],
              ),
              child: const Icon(Icons.translate_rounded, color: Colors.white, size: 42),
            ),
          ),
        ),
      ],
    );
  }
}

/// Small blue folder with a shadow, for the "no projects yet" state.
class EmptyFolderArt extends StatelessWidget {
  const EmptyFolderArt({super.key});

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return SizedBox(
      width: 150,
      height: 84,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            bottom: 0,
            child: Container(
              width: 140,
              height: 22,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(60),
                color: (p.isDark ? const Color(0xFF2A5FA8) : const Color(0xFFCFE3FA))
                    .withValues(alpha: 0.7),
              ),
            ),
          ),
          Positioned(
            top: 6,
            child: Transform.rotate(
              angle: -0.08,
              child: SizedBox(
                width: 92,
                height: 66,
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      top: 0,
                      child: Container(
                        width: 40,
                        height: 14,
                        decoration: const BoxDecoration(
                          color: Color(0xFF3F8EF0),
                          borderRadius: BorderRadius.vertical(top: Radius.circular(7)),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 10,
                      bottom: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFF6DB8FF), Color(0xFF3F8EF0)],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Positioned(
            left: 4,
            top: -16,
            child: SparkBurst(angles: [-170, -125], lengths: [8, 10], size: 44),
          ),
        ],
      ),
    );
  }
}

/// Circular progress ring with a blue→purple sweep.
class StudioRing extends StatelessWidget {
  const StudioRing({super.key, required this.progress, this.size = 112});

  final double progress;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return CustomPaint(
      size: Size.square(size),
      painter: _RingPainter(progress.clamp(0.02, 1.0), p.isDark),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.progress, this.dark);

  final double progress;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 12.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);

    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = (dark ? const Color(0xFF4DB8FF) : const Color(0xFF2F8BFF)).withValues(alpha: 0.14),
    );

    final sweep = math.pi * 2 * progress;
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
          endAngle: math.pi * 2,
          colors: const [Color(0xFF2F8BFF), Color(0xFF4DB8FF), Color(0xFF8E7BF0)],
          stops: const [0, 0.5, 1],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress || old.dark != dark;
}
