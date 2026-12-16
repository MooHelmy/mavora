import 'package:flutter/material.dart';

import '../onboarding_style.dart';
import 'art_common.dart';

/// Page 2 — "حوّل ملفك بكل سهولة"
class ConvertArt extends StatelessWidget {
  const ConvertArt({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox.fromSize(
        size: kArtSize,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned(left: 40, top: 292, child: ArtGlow(width: 320, height: 58, opacity: 0.7)),
            const Positioned.fill(child: CustomPaint(painter: _ArrowsPainter())),

            // MP4 file
            const Positioned(
              left: 4,
              top: 30,
              child: _FileCard(
                width: 132,
                height: 152,
                colors: [Color(0xFF1B2547), Color(0xFF0B1126)],
                foldColor: Color(0xFF39456F),
                border: Color(0x33FFFFFF),
                label: 'MP4',
                labelColor: Color(0xFF3F51E6),
                icon: Icons.play_arrow_rounded,
                iconColor: Colors.white,
                iconSize: 46,
              ),
            ),

            // MP3 file
            Positioned(
              left: 262,
              top: 128,
              child: Transform.rotate(
                angle: 0.07,
                child: const _FileCard(
                  width: 122,
                  height: 168,
                  colors: [Color(0xFFF6F7FF), Color(0xFFD4D9F2)],
                  foldColor: Color(0xFFBFC6E8),
                  border: Color(0x66FFFFFF),
                  label: 'MP3',
                  labelColor: Color(0xFF2BAE92),
                  icon: Icons.music_note_rounded,
                  iconColor: Color(0xFF2FB89A),
                  iconSize: 62,
                ),
              ),
            ),

            // sync disc
            const Positioned(left: 146, top: 132, child: _SyncDisc()),

            // sparkle strokes (top-right)
            const Positioned(
              left: 262,
              top: 40,
              child: SparkBurst(angles: [-88, -50, -12], lengths: [18, 24, 18], size: 72),
            ),
          ],
        ),
      ),
    );
  }
}

class _FileCard extends StatelessWidget {
  const _FileCard({
    required this.width,
    required this.height,
    required this.colors,
    required this.foldColor,
    required this.border,
    required this.label,
    required this.labelColor,
    required this.icon,
    required this.iconColor,
    required this.iconSize,
  });

  final double width;
  final double height;
  final List<Color> colors;
  final Color foldColor;
  final Color border;
  final String label;
  final Color labelColor;
  final IconData icon;
  final Color iconColor;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _DocPainter(colors: colors, foldColor: foldColor, border: border),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: height * 0.22,
            child: Icon(icon, color: iconColor, size: iconSize),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 16,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: labelColor,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(label, style: Ob.latin(24, weight: FontWeight.w800)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Document shape with a folded top-right corner.
class _DocPainter extends CustomPainter {
  _DocPainter({required this.colors, required this.foldColor, required this.border});

  final List<Color> colors;
  final Color foldColor;
  final Color border;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const r = 20.0;
    final fold = w * 0.28;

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

    // shadow
    canvas.drawPath(
      body.shift(const Offset(0, 8)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // body
    final rect = Offset.zero & size;
    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ).createShader(rect),
    );
    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = border,
    );

    // folded corner
    final foldPath = Path()
      ..moveTo(w - fold, 0)
      ..lineTo(w - fold, fold)
      ..lineTo(w, fold)
      ..close();
    canvas.drawPath(foldPath, Paint()..color = foldColor);
  }

  @override
  bool shouldRepaint(_DocPainter old) => false;
}

class _SyncDisc extends StatelessWidget {
  const _SyncDisc();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 108,
      height: 108,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Ob.sky, Ob.skyDeep],
        ),
        boxShadow: [
          BoxShadow(color: Ob.skyDeep.withValues(alpha: 0.6), blurRadius: 26, spreadRadius: 2),
        ],
      ),
      child: Container(
        decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF0B1630)),
        child: const Icon(Icons.sync_rounded, color: Colors.white, size: 58),
      ),
    );
  }
}

/// The two curved arrows between the files.
class _ArrowsPainter extends CustomPainter {
  const _ArrowsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final top = Path()
      ..moveTo(128, 98)
      ..cubicTo(176, 70, 238, 82, 262, 124);
    final bottom = Path()
      ..moveTo(62, 196)
      ..cubicTo(52, 262, 118, 292, 188, 284);

    for (final p in [top, bottom]) {
      _stroke(canvas, p);
      _head(canvas, p);
    }
  }

  void _stroke(Canvas canvas, Path p) {
    final shader = const LinearGradient(
      colors: [Ob.skyDeep, Ob.sky],
    ).createShader(p.getBounds());

    canvas.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 9
        ..color = Ob.sky.withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 6
        ..shader = shader,
    );
  }

  void _head(Canvas canvas, Path p) {
    final m = p.computeMetrics().first;
    final t = m.getTangentForOffset(m.length)!;
    final d = t.vector;
    final n = Offset(-d.dy, d.dx);
    final tip = t.position + d * 9;
    final a = t.position - d * 9 + n * 12;
    final b = t.position - d * 9 - n * 12;
    final head = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..close();
    canvas.drawPath(
      head,
      Paint()
        ..color = Ob.sky.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawPath(head, Paint()..color = Ob.sky);
  }

  @override
  bool shouldRepaint(_ArrowsPainter old) => false;
}
