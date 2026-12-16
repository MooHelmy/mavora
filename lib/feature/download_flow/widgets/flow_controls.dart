import 'package:flutter/material.dart';

import '../../home/home_style.dart';
import '../flow_palette.dart';

/// Rounded card that turns blue when [selected].
class FlowCard extends StatelessWidget {
  const FlowCard({
    super.key,
    required this.child,
    this.selected = false,
    this.radius = 20,
    this.height,
    this.padding,
    this.onTap,
    this.fill,
  });

  final Widget child;
  final bool selected;
  final double radius;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? fill;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final borderRadius = BorderRadius.circular(radius);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: height,
        padding: padding,
        decoration: BoxDecoration(
          color: selected ? p.selectedFill : (fill ?? p.card),
          borderRadius: borderRadius,
          border: Border.all(
            color: selected ? p.selectedBorder : p.cardBorder,
            width: selected ? 1.8 : 1.2,
          ),
          boxShadow: [
            if (selected && p.isDark)
              BoxShadow(
                color: p.selectedBorder.withValues(alpha: 0.25),
                blurRadius: 14,
              ),
            if (!p.isDark)
              BoxShadow(color: p.shadow, blurRadius: 14, offset: const Offset(0, 5)),
          ],
        ),
        child: child,
      ),
    );
  }
}

/// Round radio button used by every option list.
class FlowRadio extends StatelessWidget {
  const FlowRadio({super.key, required this.selected, this.size = 24});

  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final ring = p.isDark ? const Color(0xFF5CC8FF) : p.accent;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected && !p.isDark ? p.accent : Colors.transparent,
        border: Border.all(color: selected ? ring : p.radioIdle, width: 2.2),
      ),
      child: selected
          ? Container(
              width: size * 0.42,
              height: size * 0.42,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            )
          : null,
    );
  }
}

/// Light-blue gradient call-to-action button.
class FlowPrimaryButton extends StatelessWidget {
  const FlowPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconAtStart = false,
    this.loading = false,
    this.height = 50,
  });

  static const _ink = Color(0xFF08183A);

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// `true` puts the icon on the right (start in RTL), `false` on the left.
  final bool iconAtStart;
  final bool loading;
  final double height;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height / 2);
    final dark = Theme.of(context).brightness == Brightness.dark;

    // greyed-out look when there is no action (and we are not loading)
    final disabled = onPressed == null && !loading;
    final ink = disabled
        ? (dark ? const Color(0xFF7C93B8) : const Color(0xFFEEF2F9))
        : _ink;

    final iconWidget = loading
        ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.6, color: _ink),
          )
        : (icon == null
            ? null
            // textDirection: ltr keeps arrows/chevrons pointing like the design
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
                : const [Color(0xFF86CBFF), Color(0xFF3F9EFF)],
          ),
          boxShadow: [
            if (!disabled)
              BoxShadow(
                color: const Color(0xFF3F9EFF).withValues(alpha: 0.32),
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

/// Rounded info strip with the (i) icon.
class FlowInfoPill extends StatelessWidget {
  const FlowInfoPill({
    super.key,
    required this.text,
    this.height = 38,
    this.radius = 19,
  });

  final String text;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: p.infoFill,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: p.infoBorder, width: 1.2),
      ),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.info_outline_rounded, color: p.accent, size: 22),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Hm.ar(12.5, weight: FontWeight.w500, color: p.text),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small "HD" / "SD" badge.
class FlowTag extends StatelessWidget {
  const FlowTag(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF45A8FF), Color(0xFF1F6FE8)],
        ),
      ),
      child: Text(text, style: Hm.latin(13, weight: FontWeight.w800, height: 1)),
    );
  }
}

/// Four-point sparkle.
class FlowSparkle extends StatelessWidget {
  const FlowSparkle({super.key, required this.size, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return CustomPaint(
      size: Size.square(size),
      painter: _SparklePainter(color ?? const Color(0xFF3FA0FF).withValues(alpha: p.isDark ? 1 : 0.9)),
    );
  }
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final c = w / 2;
    final path = Path()
      ..moveTo(c, 0)
      ..quadraticBezierTo(c, c, w, c)
      ..quadraticBezierTo(c, c, c, w)
      ..quadraticBezierTo(c, c, 0, c)
      ..quadraticBezierTo(c, c, c, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.color != color;
}

/// A heading with a leading icon, e.g. "⚙ جودة الفيديو المتاحة".
class FlowSectionTitle extends StatelessWidget {
  const FlowSectionTitle({super.key, required this.icon, required this.text, this.size = 18});

  final IconData icon;
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return Row(
      children: [
        Icon(icon, color: p.accent, size: 24),
        const SizedBox(width: 8),
        Text(text, style: Hm.ar(size, weight: FontWeight.w700, color: p.text)),
      ],
    );
  }
}
