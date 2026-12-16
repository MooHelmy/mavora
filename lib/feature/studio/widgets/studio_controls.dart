import 'package:flutter/material.dart';

import '../../convert/widgets/convert_art.dart' show FileBadge;
import '../../download_flow/flow_palette.dart';
import '../../home/home_style.dart';

/// White-on-blue call-to-action used by every studio screen.
///
/// Same behaviour as `FlowPrimaryButton`, but with the studio design's white
/// label and saturated blue gradient.
class StudioButton extends StatelessWidget {
  const StudioButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconAtStart = false,
    this.loading = false,
    this.height = 54,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// `true` puts the icon on the right (start in RTL), `false` on the left.
  final bool iconAtStart;
  final bool loading;
  final double height;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(height / 2);
    final disabled = onPressed == null && !loading;
    final ink = disabled
        ? (dark ? const Color(0xFF7C93B8) : const Color(0xFFEEF2F9))
        : Colors.white;

    final Widget? iconWidget = loading
        ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.6, color: Colors.white),
          )
        : (icon == null
            ? null
            : Icon(icon, color: ink, size: 26, textDirection: TextDirection.ltr));

    final text = Text(label, style: Hm.ar(19, weight: FontWeight.w700, color: ink));

    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: disabled
                ? (dark
                    ? const [Color(0xFF35507A), Color(0xFF2C446A)]
                    : const [Color(0xFFD3DAE8), Color(0xFFC4CCDD)])
                : const [Color(0xFF55B2FF), Color(0xFF2A8BFF)],
          ),
          boxShadow: [
            if (!disabled)
              BoxShadow(
                color: const Color(0xFF2A8BFF).withValues(alpha: 0.35),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: loading ? null : onPressed,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (iconWidget != null && iconAtStart) ...[iconWidget, const SizedBox(width: 10)],
                  text,
                  if (iconWidget != null && !iconAtStart) ...[const SizedBox(width: 10), iconWidget],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bold heading above a block ("اسم الملف الناتج", "اختر طريقة التصدير").
class StudioLabel extends StatelessWidget {
  const StudioLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return Text(text, style: Hm.ar(16.5, weight: FontWeight.w700, color: p.text, height: 1.3));
  }
}

/// Audio waveform with a sparkle (the "اكتشاف تلقائي" icon).
class WaveSparkIcon extends StatelessWidget {
  const WaveSparkIcon({super.key, this.width = 52, this.height = 44});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(width, height), painter: const _WaveSparkPainter());
}

class _WaveSparkPainter extends CustomPainter {
  const _WaveSparkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    const heights = [0.30, 0.55, 0.85, 0.60, 1.0, 0.70, 0.45, 0.25];
    final n = heights.length;
    final barW = w * 0.075;
    final step = (w * 0.80 - barW) / (n - 1);

    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = barW
      ..shader = const LinearGradient(
        colors: [Color(0xFF3FA0FF), Color(0xFF8E7BF0)],
      ).createShader(Rect.fromLTWH(0, 0, w * 0.8, h));

    final cy = h * 0.58;
    for (var i = 0; i < n; i++) {
      final x = barW / 2 + i * step;
      final half = h * 0.42 * heights[i];
      canvas.drawLine(Offset(x, cy - half), Offset(x, cy + half), paint);
    }

    // sparkle (top right)
    final c = Offset(w * 0.88, h * 0.16);
    final r = w * 0.12;
    final spark = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(spark, Paint()..color = const Color(0xFF7C6CF0));
  }

  @override
  bool shouldRepaint(_WaveSparkPainter old) => false;
}

/// Document icon with the format name written on it ("SRT" / "VTT").
class SubtitleFormatBadge extends StatelessWidget {
  const SubtitleFormatBadge({super.key, required this.label, this.second = false});

  final String label;

  /// The VTT badge uses a second tone, like in the design.
  final bool second;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    final List<Color> colors;
    final Color ink;
    if (p.isDark) {
      colors = second
          ? const [Color(0xFFF2F7FF), Color(0xFFD3E4FA)]
          : const [Color(0xFFA6DEFF), Color(0xFF6CC4FF)];
      ink = second ? const Color(0xFF1F63E6) : const Color(0xFF0D3A7A);
    } else {
      colors = second
          ? const [Color(0xFF3B86F0), Color(0xFF1B4FC4)]
          : const [Color(0xFF4DA6FF), Color(0xFF1F63E6)];
      ink = Colors.white;
    }

    return FileBadge(
      width: 42,
      colors: colors,
      shadow: false,
      child: Text(label, style: Hm.latin(11, weight: FontWeight.w800, color: ink, height: 1)),
    );
  }
}

/// Film strip with a play triangle ("حرق الترجمة داخل الفيديو").
class FilmStripIcon extends StatelessWidget {
  const FilmStripIcon({super.key, this.width = 58});

  final double width;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return CustomPaint(size: Size(width, width * 0.72), painter: _FilmPainter(p.isDark));
  }
}

class _FilmPainter extends CustomPainter {
  const _FilmPainter(this.dark);

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final body = dark ? const Color(0xFFE8F1FD) : const Color(0xFF1F63E6);
    final hole = dark ? const Color(0xFF1A3354) : Colors.white;
    final panel = dark ? const Color(0xFF2F7BEA) : const Color(0xFFEAF3FF);
    final play = dark ? Colors.white : const Color(0xFF1F63E6);

    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(w * 0.1)),
      Paint()..color = body,
    );

    // sprocket holes on both sides
    const holes = 4;
    final holeW = w * 0.09;
    final holeH = h * 0.13;
    final gap = (h - holes * holeH) / (holes + 1);
    for (var i = 0; i < holes; i++) {
      final y = gap + i * (holeH + gap);
      for (final x in [w * 0.045, w - w * 0.045 - holeW]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x, y, holeW, holeH), const Radius.circular(2)),
          Paint()..color = hole,
        );
      }
    }

    // centre frame
    final frame = Rect.fromLTWH(w * 0.20, h * 0.14, w * 0.60, h * 0.72);
    canvas.drawRRect(
      RRect.fromRectAndRadius(frame, Radius.circular(w * 0.05)),
      Paint()..color = panel,
    );

    final c = frame.center;
    final s = h * 0.17;
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - s * 0.6, c.dy - s)
        ..lineTo(c.dx + s, c.dy)
        ..lineTo(c.dx - s * 0.6, c.dy + s)
        ..close(),
      Paint()..color = play,
    );
  }

  @override
  bool shouldRepaint(_FilmPainter old) => old.dark != dark;
}
