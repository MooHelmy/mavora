import 'package:flutter/material.dart';

import '../../core/account_store.dart';
import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../downloads/download_item.dart' show dateAr;
import '../home/home_style.dart';
import '../notifications/notifications_screen.dart';
import '../studio/studio_store.dart';
import 'plans_screen.dart';
import 'profile_screen.dart' show CrownIcon;

/// "رصيد الذكاء الاصطناعي": balance, details and ways to get more.
class CreditsScreen extends StatelessWidget {
  const CreditsScreen({
    super.key,
    this.consumption,
    this.lastUser,
    this.expiry,
  });

  final String? consumption;
  final String? lastUser;
  final String? expiry;

  Future<void> _openRewards(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _RewardsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final dark = p.isDark;

    BoxDecoration box(Color fill, Color border, {Gradient? gradient}) => BoxDecoration(
          color: fill,
          gradient: gradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border, width: 1.2),
        );

    Widget divider() => Container(
          width: 1,
          height: 70,
          color: dark ? const Color(0xFF2A3D5C) : const Color(0xFFD9E6F8),
        );

    return ListenableBuilder(
      listenable: Listenable.merge([accountStore, studioStore]),
      builder: (context, _) {
        final effectiveConsumption = consumption ?? accountStore.consumptionLabel;
        final effectiveUsed = lastUser ?? '${accountStore.usedCredits} نقطة';
        final effectiveExpiry = expiry ?? dateAr(accountStore.subscription.renewalDate);
        final credits = studioStore.credits ?? accountStore.credits;

        return FlowScaffold(
          trailing: FlowTrailing.bell,
          plainHeader: true,
          headerGap: 20,
          background: ColoredBox(color: dark ? const Color(0xFF0F1A2A) : const Color(0xFFF7F9FE)),
          children: [
            Text(
              'رصيد الذكاء الاصطناعي',
              textAlign: TextAlign.center,
              style: Hm.ar(23, weight: FontWeight.w700, color: p.text, height: 1.3),
            ),
            const SizedBox(height: 6),
            Text(
              'استخدم رصيدك لإنجاز المزيد مع ميزات الذكاء الاصطناعي',
              textAlign: TextAlign.center,
              style: Hm.ar(13.5, color: p.textSecondary, height: 1.5),
            ),
            const SizedBox(height: 20),

            // ── balance ──
            Container(
              height: 122,
              decoration: box(
                p.card,
                dark ? const Color(0xFF2C4C7E) : const Color(0xFFCFE0FA),
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: dark
                      ? const [Color(0xFF1E3660), Color(0xFF15233D)]
                      : const [Color(0xFFD9E8FE), Color(0xFFE8F1FE)],
                ),
              ),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 22),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.diamond_rounded, color: Color(0xFF2F8BFF), size: 30),
                            const SizedBox(width: 10),
                            Text(
                              '$credits',
                              style: Hm.latin(40, weight: FontWeight.w800, color: p.text, height: 1.2),
                            ),
                          ],
                        ),
                        Text('رصيد متاح', style: Hm.ar(17, color: p.text, height: 1.6)),
                      ],
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: FittedBox(fit: BoxFit.scaleDown, child: _AiArt()),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 19),

            // ── details ──
            Container(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
              decoration: box(
                dark ? const Color(0xFF152032) : const Color(0xFFFAFCFF),
                dark ? const Color(0xFF233552) : const Color(0xFFDCE8FA),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Text('تفاصيل الرصيد', style: Hm.ar(16, weight: FontWeight.w700, color: p.text)),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _Stat(Icon(Icons.bolt_rounded, color: p.accent, size: 28), 'معدل الاستهلاك', effectiveConsumption)),
                      divider(),
                      Expanded(child: _Stat(CustomPaint(size: const Size(24, 26), painter: _CoinsPainter(p.accent)), 'المستخدم', effectiveUsed)),
                      divider(),
                      Expanded(child: _Stat(Icon(Icons.calendar_month_rounded, color: p.accent, size: 27), 'تاريخ التجديد', effectiveExpiry)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // ── get more ──
            Text('كيفية الحصول على المزيد؟', style: Hm.ar(17, weight: FontWeight.w700, color: p.text)),
            const SizedBox(height: 8),
            _Option(
              icon: const CrownIcon(size: 26),
              tint: dark ? const Color(0xFF1A3A66) : const Color(0xFFD6EAFF),
              title: 'الترقية إلى الباقة المميزة',
              onTap: () => PlansScreen.open(context),
            ),
            const SizedBox(height: 6),
            _Option(
              icon: Icon(Icons.card_giftcard_rounded,
                  color: dark ? const Color(0xFFC9A6FF) : const Color(0xFF7C4DFF), size: 26),
              tint: dark ? const Color(0xFF302752) : const Color(0xFFE9DFFF),
              title: 'مكافآت وأنشطة خاصة',
              onTap: () => _openRewards(context),
            ),
            const SizedBox(height: 18),

            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              decoration: box(
                dark ? const Color(0xFF15233A) : const Color(0xFFDCEBFE),
                dark ? const Color(0xFF263C60) : const Color(0xFFD3E4FC),
              ),
              child: Row(
                children: [
                  Icon(dark ? Icons.info_outline_rounded : Icons.info_rounded, color: p.accent, size: 38),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'يمكنك استخدام رصيد الذكاء الاصطناعي في\nميزات مثل الترجمة الذكية وإنشاء الترجمات.',
                      style: Hm.ar(13, color: p.text, height: 1.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RewardsSheet extends StatelessWidget {
  const _RewardsSheet();

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return ListenableBuilder(
      listenable: accountStore,
      builder: (context, _) {
        final canClaim = accountStore.canClaimDailyReward;
        final wait = accountStore.timeUntilNextReward;
        final hours = wait.inHours;
        final mins = wait.inMinutes.remainder(60);

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.of(context).padding.bottom + 24),
            decoration: BoxDecoration(
              color: p.isDark ? const Color(0xFF0E1A30) : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
              border: Border.all(color: p.cardBorder, width: 1.2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: p.radioIdle.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('المكافآت اليومية', style: Hm.ar(20, weight: FontWeight.w700, color: p.text)),
                const SizedBox(height: 6),
                Text(
                  'احصل على رصيد مجاني يوميًا لاستخدامه في استوديو الترجمة بالذكاء الاصطناعي.',
                  style: Hm.ar(14, color: p.textSecondary, height: 1.5),
                ),
                const SizedBox(height: 16),
                FlowCard(
                  radius: 18,
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: const Color(0xFF7C4DFF).withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.card_giftcard_rounded, color: Color(0xFF7C4DFF), size: 26),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('مكافأة الدخول اليومي', style: Hm.ar(15.5, weight: FontWeight.w700, color: p.text)),
                            Text(
                              canClaim
                                  ? '+15 نقطة رصيد متاحة الآن'
                                  : 'متاح مجددًا بعد $hours س و $mins د',
                              style: Hm.ar(13, color: p.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                FlowPrimaryButton(
                  label: canClaim ? 'استلام 15 نقطة الآن' : 'تم الاستلام اليوم',
                  icon: Icons.auto_awesome_rounded,
                  onPressed: canClaim
                      ? () {
                          final added = accountStore.claimDailyReward(amount: 15);
                          if (added > 0) {
                            notificationsStore.add(
                              AppNotification(
                                id: 'reward-${DateTime.now().millisecondsSinceEpoch}',
                                title: 'مكافأة يومية',
                                body: 'تمت إضافة $added نقطة إلى رصيد الذكاء الاصطناعي.',
                                time: DateTime.now(),
                                icon: Icons.card_giftcard_rounded,
                                color: const Color(0xFF7C4DFF),
                              ),
                            );
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  behavior: SnackBarBehavior.floating,
                                  content: Directionality(
                                    textDirection: TextDirection.rtl,
                                    child: Text('تمت إضافة $added نقطة إلى رصيدك!'),
                                  ),
                                ),
                              );
                          }
                        }
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.icon, this.label, this.value);

  final Widget icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return Column(
      children: [
        SizedBox(height: 30, child: Center(child: icon)),
        const SizedBox(height: 6),
        Text(label, style: Hm.ar(12.5, color: p.textSecondary, height: 1.5)),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: Hm.ar(14, weight: FontWeight.w700, color: p.text, height: 1.6)),
        ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.icon, required this.tint, required this.title, required this.onTap});

  final Widget icon;
  final Color tint;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return FlowCard(
      radius: 14,
      height: 50,
      onTap: onTap,
      fill: p.isDark ? const Color(0xFF152032) : const Color(0xFFFAFCFF),
      padding: const EdgeInsets.symmetric(horizontal: 9),
      child: Row(
        children: [
          Container(
            width: 37,
            height: 37,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(10)),
            child: icon,
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(title, style: Hm.ar(15.5, weight: FontWeight.w700, color: p.text))),
          Icon(Icons.chevron_right_rounded, color: p.icon, size: 30),
        ],
      ),
    );
  }
}

class _CoinsPainter extends CustomPainter {
  const _CoinsPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    for (var i = 0; i < 3; i++) {
      canvas.drawRRect(
        RRect.fromLTRBR(w * 0.04, h * i * 0.34, w * 0.96, h * (i * 0.34 + 0.29),
            Radius.elliptical(w * 0.4, h * 0.11)),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_CoinsPainter old) => old.color != color;
}

/// The tilted "AI" chip with its orbit ring and sparkles.
class _AiArt extends StatelessWidget {
  const _AiArt();

  @override
  Widget build(BuildContext context) => const SizedBox(
        width: 156,
        height: 112,
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _AiArtPainter())),
            Positioned(left: 4, top: 24, child: FlowSparkle(size: 15)),
            Positioned(left: 24, top: 6, child: FlowSparkle(size: 7)),
            Positioned(right: 6, top: 76, child: FlowSparkle(size: 12)),
          ],
        ),
      );
}

class _AiArtPainter extends CustomPainter {
  const _AiArtPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);

    // half of the orbit: the back one is drawn before the chip
    void orbit(double start) {
      canvas.save();
      canvas.rotate(-0.24);
      final rect = Rect.fromCenter(center: const Offset(0, 6), width: 148, height: 46);
      canvas.drawArc(
        rect,
        start,
        3.1416,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.5
          ..strokeCap = StrokeCap.round
          ..shader = const LinearGradient(
            colors: [Color(0xFF4FB4FF), Color(0xFFE3F4FF), Color(0xFF5A8CFF)],
          ).createShader(rect),
      );
      canvas.restore();
    }

    orbit(3.1416);

    canvas.save();
    canvas.rotate(-0.2);
    final pin = Paint()..color = const Color(0xFF4E7BF5);
    for (var i = 0; i < 5; i++) {
      final t = -27.0 + i * 12;
      for (final r in [
        Rect.fromLTWH(t, -46, 6, 12),
        Rect.fromLTWH(t, 34, 6, 14),
        Rect.fromLTWH(-47, t, 14, 6),
        Rect.fromLTWH(33, t, 12, 6),
      ]) {
        canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(2.5)), pin);
      }
    }

    final face = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 74, height: 74),
      const Radius.circular(15),
    );
    // glow, side (depth), then face
    canvas.drawRRect(
      face.inflate(6),
      Paint()
        ..color = const Color(0x665E6BFF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    canvas.drawRRect(face.shift(const Offset(-4, 6)), Paint()..color = const Color(0xFF3A35B8));
    canvas.drawRRect(
      face,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8FA2FF), Color(0xFF5A45E6)],
        ).createShader(face.outerRect),
    );
    canvas.drawRRect(
      face.deflate(8),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = const Color(0x80C9D2FF),
    );

    final text = TextPainter(
      text: const TextSpan(
        text: 'AI',
        style: TextStyle(color: Colors.white, fontSize: 33, fontWeight: FontWeight.w900, height: 1),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, Offset(-text.width / 2, -text.height / 2));
    text.dispose();
    canvas.restore();

    orbit(0);
  }

  @override
  bool shouldRepaint(_AiArtPainter old) => false;
}
