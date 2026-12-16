import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../download_flow/flow_palette.dart';
import '../../onboarding/widgets/art_common.dart' show SparkBurst;

// ── Reusable pieces ─────────────────────────────────────────────────────────

/// A document with a folded corner and an icon (the blue / purple file icons).
class FileBadge extends StatelessWidget {
  const FileBadge({
    super.key,
    required this.width,
    required this.colors,
    this.icon,
    this.iconColor = Colors.white,
    this.angle = 0,
    this.shadow = true,
    this.child,
  });

  /// Blue file.
  static const blue = [Color(0xFF4DA6FF), Color(0xFF1F63E6)];

  /// Purple file.
  static const purple = [Color(0xFFA796FF), Color(0xFF6C58E8)];

  final double width;
  final List<Color> colors;
  final IconData? icon;
  final Color iconColor;
  final double angle;
  final bool shadow;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final height = width * 1.18;
    return Transform.rotate(
      angle: angle,
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(child: CustomPaint(painter: _DocPainter(colors, shadow))),
            Padding(
              padding: EdgeInsets.only(top: width * 0.1),
              child: child ?? (icon == null ? null : Icon(icon, color: iconColor, size: width * 0.5)),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocPainter extends CustomPainter {
  const _DocPainter(this.colors, this.shadow);

  final List<Color> colors;
  final bool shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final fold = w * 0.3;
    final r = w * 0.14;

    final body = Path()
      ..moveTo(r, 0)
      ..lineTo(w - fold, 0)
      ..lineTo(w, fold)
      ..lineTo(w, h - r)
      ..quadraticBezierTo(w, h, w - r, h)
      ..lineTo(r, h)
      ..quadraticBezierTo(0, h, 0, h - r)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();

    if (shadow) {
      canvas.drawPath(
        body.shift(Offset(0, h * 0.06)),
        Paint()
          ..color = colors.last.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }

    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ).createShader(Offset.zero & size),
    );

    final foldPath = Path()
      ..moveTo(w - fold, 0)
      ..lineTo(w - fold, fold)
      ..lineTo(w, fold)
      ..close();
    canvas.drawPath(foldPath, Paint()..color = Color.lerp(colors.first, Colors.white, 0.5)!);
  }

  @override
  bool shouldRepaint(_DocPainter old) => old.colors != colors;
}

/// Soft cloud behind the illustrations.
class CloudBlob extends StatelessWidget {
  const CloudBlob({super.key, required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return CustomPaint(size: Size(width, height), painter: _CloudPainter(p.isDark));
  }
}

class _CloudPainter extends CustomPainter {
  const _CloudPainter(this.dark);

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final top = dark ? const Color(0xFF1B3F73) : const Color(0xFFD6E8FB);
    final bottom = dark ? const Color(0xFF0F2548) : const Color(0xFFEAF3FE);

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [top.withValues(alpha: dark ? 0.75 : 0.85), bottom],
      ).createShader(Offset.zero & size);

    canvas.drawOval(Rect.fromLTWH(w * 0.02, h * 0.38, w * 0.96, h * 0.58), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.10, h * 0.16, w * 0.36, h * 0.62), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.34, h * 0.02, w * 0.38, h * 0.70), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.58, h * 0.14, w * 0.34, h * 0.62), paint);
  }

  @override
  bool shouldRepaint(_CloudPainter old) => old.dark != dark;
}

/// Three leaves leaning to one side. [flip] mirrors them for the right side.
class LeafCluster extends StatelessWidget {
  const LeafCluster({super.key, required this.width, required this.height, this.flip = false});

  final double width;
  final double height;
  final bool flip;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return Transform.flip(
      flipX: flip,
      child: CustomPaint(size: Size(width, height), painter: _LeavesPainter(p.isDark)),
    );
  }
}

class _LeavesPainter extends CustomPainter {
  const _LeavesPainter(this.dark);

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final base = Offset(w * 0.82, h);

    final colors = dark
        ? const [Color(0xFF2A6BC4), Color(0xFF123C80)]
        : const [Color(0xFFD3E6FC), Color(0xFF9CC8F6)];

    void leaf(double angle, double len, double lw) {
      canvas.save();
      canvas.translate(base.dx, base.dy);
      canvas.rotate(angle);
      final path = Path()
        ..cubicTo(-lw, -len * 0.25, -lw, -len * 0.75, 0, -len)
        ..cubicTo(lw, -len * 0.75, lw, -len * 0.25, 0, 0);
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ).createShader(Rect.fromLTWH(-lw, -len, lw * 2, len)),
      );
      canvas.drawLine(
        Offset.zero,
        Offset(0, -len * 0.85),
        Paint()
          ..color = Colors.white.withValues(alpha: dark ? 0.15 : 0.55)
          ..strokeWidth = 1.2,
      );
      canvas.restore();
    }

    leaf(-1.25, h * 0.70, w * 0.16);
    leaf(-0.85, h * 0.92, w * 0.19);
    leaf(-0.42, h * 0.78, w * 0.16);
    leaf(-0.05, h * 0.55, w * 0.12);
  }

  @override
  bool shouldRepaint(_LeavesPainter old) => old.dark != dark;
}

/// Dark clapperboard with a white play triangle.
class ClapperBoard extends StatelessWidget {
  const ClapperBoard({super.key, required this.width});

  final double width;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(width, width * 0.86), painter: const _ClapperPainter());
}

class _ClapperPainter extends CustomPainter {
  const _ClapperPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    // body
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, h * 0.30, w, h * 0.70),
      Radius.circular(w * 0.08),
    );
    canvas.drawRRect(
      body.shift(Offset(0, h * 0.04)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF223566), Color(0xFF0E1735)],
        ).createShader(rect),
    );

    // striped clapper bar
    canvas.save();
    canvas.translate(0, h * 0.28);
    canvas.rotate(-0.2);
    final barH = h * 0.2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, -barH, w, barH), Radius.circular(w * 0.04)),
      Paint()..color = const Color(0xFF16224A),
    );
    const stripes = 7;
    final sw = w / stripes;
    for (var i = 0; i < stripes; i += 2) {
      final x = i * sw;
      final stripe = Path()
        ..moveTo(x, 0)
        ..lineTo(x + sw, 0)
        ..lineTo(x + sw + sw * 0.5, -barH)
        ..lineTo(x + sw * 0.5, -barH)
        ..close();
      canvas.drawPath(stripe, Paint()..color = Colors.white.withValues(alpha: 0.92));
    }
    canvas.restore();

    // play triangle
    final cx = w * 0.5;
    final cy = h * 0.66;
    final play = Path()
      ..moveTo(cx - w * 0.09, cy - w * 0.13)
      ..lineTo(cx + w * 0.16, cy)
      ..lineTo(cx - w * 0.09, cy + w * 0.13)
      ..close();
    canvas.drawPath(play, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_ClapperPainter old) => false;
}

/// Draws [path] as a gradient stroke with an arrow head at its end.
void paintArrow(
  Canvas canvas,
  Path path, {
  List<Color> colors = const [Color(0xFF2B7BFF), Color(0xFF4DB8FF)],
  double width = 6,
  double head = 10,
}) {
  final bounds = path.getBounds();
  final shaderRect = Rect.fromLTWH(bounds.left, bounds.top, math.max(bounds.width, 1), math.max(bounds.height, 1));

  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..shader = LinearGradient(colors: colors).createShader(shaderRect),
  );

  final m = path.computeMetrics().first;
  final t = m.getTangentForOffset(m.length)!;
  final d = t.vector;
  final n = Offset(-d.dy, d.dx);
  final tip = t.position + d * head * 0.9;
  final a = t.position - d * head * 0.6 + n * head;
  final b = t.position - d * head * 0.6 - n * head;
  canvas.drawPath(
    Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..close(),
    Paint()..color = colors.last,
  );
}

class _ArrowsPainter extends CustomPainter {
  const _ArrowsPainter(this.build);

  final List<Path> Function() build;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in build()) {
      paintArrow(canvas, p);
    }
  }

  @override
  bool shouldRepaint(_ArrowsPainter old) => false;
}

// ── Heroes (designed on a 360 x 170 canvas, scaled to fit) ──────────────────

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

/// "تم التحويل بنجاح": blue music file + green check, leaves and sparkles.
class ConvertSuccessHero extends StatelessWidget {
  const ConvertSuccessHero({super.key, this.height = 140});

  final double height;

  @override
  Widget build(BuildContext context) {
    return _Hero(
      height: height,
      children: [
        const Positioned(left: 12, top: 88, child: CloudBlob(width: 336, height: 78)),
        const Positioned(left: 14, top: 62, child: LeafCluster(width: 130, height: 96)),
        const Positioned(right: 14, top: 62, child: LeafCluster(width: 130, height: 96, flip: true)),
        const Positioned(
          left: 128,
          top: 8,
          child: FileBadge(width: 96, colors: FileBadge.blue, icon: Icons.music_note_rounded, angle: -0.03),
        ),
        Positioned(
          left: 192,
          top: 82,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF3CCB6B), Color(0xFF1C9B45)],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 3),
              boxShadow: [
                BoxShadow(color: const Color(0xFF1C9B45).withValues(alpha: 0.4), blurRadius: 12),
              ],
            ),
            child: const Icon(Icons.check_rounded, color: Colors.white, size: 32),
          ),
        ),
        const Positioned(
          left: 224,
          top: -6,
          child: SparkBurst(angles: [-70, -38, -8], lengths: [14, 18, 14], size: 60),
        ),
      ],
    );
  }
}

/// "تحويل الوسائط": camera file → clapperboard → music file.
class ConvertHomeHero extends StatelessWidget {
  const ConvertHomeHero({super.key, this.height = 150});

  final double height;

  @override
  Widget build(BuildContext context) {
    return _Hero(
      height: height,
      children: [
        const Positioned(left: 8, top: 34, child: CloudBlob(width: 344, height: 128)),
        Positioned.fill(
          child: CustomPaint(
            painter: _ArrowsPainter(() => [
                  Path()
                    ..moveTo(70, 66)
                    ..cubicTo(78, 30, 112, 14, 150, 18),
                  Path()
                    ..moveTo(246, 126)
                    ..cubicTo(236, 158, 188, 164, 150, 148),
                ]),
          ),
        ),
        Positioned(
          left: 30,
          top: 66,
          child: Transform.rotate(
            angle: -0.35,
            child: Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF4DA6FF), Color(0xFF1F63E6)],
                ),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF1F63E6).withValues(alpha: 0.4), blurRadius: 14),
                ],
              ),
              child: const Icon(Icons.videocam_rounded, color: Colors.white, size: 38),
            ),
          ),
        ),
        Positioned(
          left: 112,
          top: 20,
          child: Transform.rotate(angle: -0.12, child: const ClapperBoard(width: 128)),
        ),
        const Positioned(
          left: 252,
          top: 40,
          child: FileBadge(width: 62, colors: FileBadge.purple, icon: Icons.music_note_rounded, angle: 0.28),
        ),
      ],
    );
  }
}

/// "اختيار الوسائط": a folder with a video, a song and a document.
class PickerHero extends StatelessWidget {
  const PickerHero({super.key, this.height = 140});

  final double height;

  @override
  Widget build(BuildContext context) {
    return _Hero(
      height: height,
      children: [
        const Positioned(left: 26, top: 66, child: CloudBlob(width: 308, height: 98)),
        const Positioned(left: 8, top: 56, child: LeafCluster(width: 120, height: 100)),
        const Positioned(right: 8, top: 56, child: LeafCluster(width: 120, height: 100, flip: true)),

        // folder back
        Positioned(
          left: 108,
          top: 70,
          child: Container(
            width: 146,
            height: 78,
            decoration: BoxDecoration(
              color: const Color(0xFF2A6FE0),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        // things sticking out of the folder
        Positioned(
          left: 100,
          top: 24,
          child: Transform.rotate(
            angle: -0.16,
            child: Container(
              width: 70,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF4DA6FF), Color(0xFF1F63E6)],
                ),
              ),
              child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 34),
            ),
          ),
        ),
        Positioned(
          left: 150,
          top: 2,
          child: Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFBCAEFF), Color(0xFF8E7BF0)],
              ),
              boxShadow: [
                BoxShadow(color: const Color(0xFF8E7BF0).withValues(alpha: 0.35), blurRadius: 10),
              ],
            ),
            child: const Icon(Icons.music_note_rounded, color: Colors.white, size: 36),
          ),
        ),
        Positioned(
          left: 202,
          top: 20,
          child: Transform.rotate(
            angle: 0.2,
            child: Container(
              width: 48,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF4DA6FF), Color(0xFF2A6FE0)],
                ),
              ),
              child: const Icon(Icons.notes_rounded, color: Colors.white, size: 30),
            ),
          ),
        ),

        // folder front
        Positioned(
          left: 104,
          top: 84,
          child: CustomPaint(size: const Size(154, 66), painter: const _FolderFrontPainter()),
        ),
      ],
    );
  }
}

class _FolderFrontPainter extends CustomPainter {
  const _FolderFrontPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.1, 0)
      ..lineTo(w * 0.9, 0)
      ..quadraticBezierTo(w, 0, w * 0.97, h * 0.15)
      ..lineTo(w * 0.86, h * 0.92)
      ..quadraticBezierTo(w * 0.85, h, w * 0.78, h)
      ..lineTo(w * 0.22, h)
      ..quadraticBezierTo(w * 0.15, h, w * 0.14, h * 0.92)
      ..lineTo(w * 0.03, h * 0.15)
      ..quadraticBezierTo(0, 0, w * 0.1, 0)
      ..close();

    canvas.drawPath(
      path.shift(Offset(0, h * 0.06)),
      Paint()
        ..color = const Color(0xFF1F63E6).withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF58AEFF), Color(0xFF2A74E6)],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_FolderFrontPainter old) => false;
}

/// "جاري تحويل الملف": video file ⇄ music file with circular arrows.
class ConvertingHero extends StatelessWidget {
  const ConvertingHero({super.key, this.height = 150});

  final double height;

  @override
  Widget build(BuildContext context) {
    return _Hero(
      height: height,
      children: [
        const Positioned(left: 14, top: 40, child: CloudBlob(width: 332, height: 126)),
        Positioned.fill(
          child: CustomPaint(
            painter: _ArrowsPainter(() {
              const center = Offset(180, 78);
              final rect = Rect.fromCenter(center: center, width: 84, height: 84);
              return [
                Path()..addArc(rect, -2.7, 2.2),
                Path()..addArc(rect, 0.45, 2.2),
              ];
            }),
          ),
        ),
        const Positioned(
          left: 56,
          top: 24,
          child: FileBadge(width: 82, colors: FileBadge.blue, icon: Icons.play_arrow_rounded, angle: -0.14),
        ),
        const Positioned(
          left: 226,
          top: 22,
          child: FileBadge(width: 82, colors: FileBadge.purple, icon: Icons.music_note_rounded, angle: 0.16),
        ),
      ],
    );
  }
}
