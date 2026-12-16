import 'package:flutter/material.dart';

import '../../download_flow/flow_palette.dart';
import '../home_style.dart';

/// Gold banner: crown + AI credits balance + "ترقية إلى Premium" button.
class CreditsBanner extends StatelessWidget {
  const CreditsBanner({super.key, required this.credits, this.onUpgrade});

  final int credits;
  final VoidCallback? onUpgrade;

  @override
  Widget build(BuildContext context) {
    final dark = FlowPalette.of(context).isDark;
    final gold = dark ? const Color(0xFFF1C232) : const Color(0xFFD9A400);
    final goldText = dark ? Hm.gold : const Color(0xFF9A6F00);
    final ink = dark ? Colors.white : const Color(0xFF3A2E0B);

    return Container(
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: dark
              ? const [Color(0xFF2E2610), Color(0xFF1A1A22)]
              : const [Color(0xFFFFF3CF), Color(0xFFFFFBEE)],
        ),
        border: Border.all(
          color: dark ? const Color(0xFF6F5A27) : const Color(0xFFE9D08A),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          // "ترقية إلى Premium" (right side in RTL)
          GestureDetector(
            onTap: onUpgrade,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 135,
              height: 35,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: gold, width: 1.6),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.chevron_right_rounded,
                    color: ink,
                    size: 20,
                    textDirection: TextDirection.ltr,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'ترقية إلى ',
                              style: Hm.ar(14, weight: FontWeight.w700, color: goldText),
                            ),
                            TextSpan(
                              text: 'Premium',
                              style: Hm.latin(14, color: goldText),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 26),

          // divider
          Container(
            width: 1,
            height: 36,
            color: (dark ? Colors.white : const Color(0xFF8A6D1B)).withValues(alpha: 0.12),
          ),
          const SizedBox(width: 20),

          // balance
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'رصيد الذكاء الاصطناعي',
                    style: Hm.ar(
                      13,
                      color: dark ? const Color(0xFFD9D3C2) : const Color(0xFF7A6A3A),
                    ),
                  ),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '$credits',
                          style: Hm.latin(26, color: ink, height: 1.1),
                        ),
                        TextSpan(
                          text: ' رصيد',
                          style: Hm.ar(
                            14,
                            color: dark ? const Color(0xFFB5AE99) : const Color(0xFF8A7B4B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),

          // crown (left side)
          const CustomPaint(size: Size(34, 28), painter: _CrownPainter()),
        ],
      ),
    );
  }
}

class _CrownPainter extends CustomPainter {
  const _CrownPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    final body = Path()
      ..moveTo(w * 0.08, h * 0.86)
      ..lineTo(w * 0.02, h * 0.28)
      ..lineTo(w * 0.28, h * 0.56)
      ..lineTo(w * 0.50, h * 0.10)
      ..lineTo(w * 0.72, h * 0.56)
      ..lineTo(w * 0.98, h * 0.28)
      ..lineTo(w * 0.92, h * 0.86)
      ..close();

    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFE08A), Color(0xFFF2B01E)],
        ).createShader(rect),
    );

    // base band
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.06, h * 0.76, w * 0.88, h * 0.20),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFE9A412),
    );

    // jewels on the peaks
    final jewel = Paint()..color = const Color(0xFFFFEDB0);
    canvas.drawCircle(Offset(w * 0.03, h * 0.24), w * 0.065, jewel);
    canvas.drawCircle(Offset(w * 0.50, h * 0.07), w * 0.065, jewel);
    canvas.drawCircle(Offset(w * 0.97, h * 0.24), w * 0.065, jewel);
  }

  @override
  bool shouldRepaint(_CrownPainter old) => false;
}
