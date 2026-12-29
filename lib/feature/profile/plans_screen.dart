import 'package:flutter/material.dart';

import '../../core/account_store.dart';
import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../download_flow/widgets/flow_scaffold.dart' show FlowLogo;
import '../home/home_style.dart';
import '../notifications/notifications_screen.dart';
import 'profile_screen.dart' show CrownIcon;
import 'widgets/profile_avatar.dart';

const _blue = Color(0xFF2F8BFF);
const _purple = Color(0xFF7C5CFF);

class _Plan {
  const _Plan(
    this.id,
    this.name,
    this.monthly,
    this.yearly,
    this.bonusCredits,
    this.accent,
    this.features, {
    this.noStudio = false,
  });

  final String id;
  final String name;
  final String monthly; // price per month when billed monthly
  final String yearly; // price per month when billed yearly (50% off)
  final int bonusCredits;
  final Color accent;
  final List<String> features;
  final bool noStudio;
}

const _plans = [
  _Plan('basic', 'الباقة الأساسية', r'$4.99', r'$2.49', 100, Color(0xFF1FB6D5), [
    'تحويل حتى 5 ملفات',
    'دقة قياسية (HD)',
    'دعم محدود',
    'AI Subtitle Studio',
  ], noStudio: true),
  _Plan('premium', 'الباقة المميزة', r'$9.99', r'$4.99', 500, _blue, [
    'تحويل حتى 50 ملف',
    'دقة عالية (Full HD)',
    'دعم أولوية',
    'AI Subtitle Studio',
  ]),
  _Plan('pro', 'الباقة الاحترافية', r'$19.99', r'$9.99', 1500, _purple, [
    'تحويل غير محدود',
    'دقة \u200E4K + HDR',
    'دعم أولوية مميز',
    'AI Subtitle Studio',
  ]),
];

/// "الباقات المميزة" — monthly / yearly switch and the three plans.
class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const PlansScreen()));

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  bool _yearly = true;

  Future<void> _choose(_Plan plan) async {
    final price = _yearly ? plan.yearly : plan.monthly;
    final confirmed = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _CheckoutSheet(
        plan: plan,
        price: price,
        yearly: _yearly,
      ),
    );
    if (confirmed == null || !mounted) return;

    accountStore.activateSubscription(
      planId: plan.id,
      planName: plan.name,
      isYearly: _yearly,
      paymentMethod: confirmed,
      features: plan.features,
      bonusCredits: plan.bonusCredits,
    );
    notificationsStore.add(
      AppNotification(
        id: 'sub-${DateTime.now().millisecondsSinceEpoch}',
        title: 'تم تفعيل الاشتراك',
        body: 'تمت ترقيتك إلى ${plan.name} وإضافة ${plan.bonusCredits} رصيد AI.',
        time: DateTime.now(),
        icon: Icons.workspace_premium_rounded,
        color: plan.accent,
      ),
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            'تم تفعيل ${plan.name} بنجاح (+${plan.bonusCredits} رصيد AI)',
            textDirection: TextDirection.rtl,
          ),
        ),
      );
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final dark = p.isDark;
    final panel = BoxDecoration(
      color: dark ? const Color(0xFF16243A) : const Color(0xFFF4F8FF),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: dark ? const Color(0xFF243753) : const Color(0xFFE3EEFC),
      ),
    );
    final line = dark ? const Color(0xFF2A3D5C) : const Color(0xFFD9E6F8);

    Widget feature(Widget icon, String text) => Expanded(
      child: Column(
        children: [
          SizedBox(height: 28, child: Center(child: icon)),
          Text(
            text,
            textAlign: TextAlign.center,
            style: Hm.ar(12, color: p.text, height: 1.45),
          ),
        ],
      ),
    );
    Widget sep() => Container(width: 1, height: 46, color: line);

    Widget segment(String text, bool yearly) {
      final on = _yearly == yearly;
      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _yearly = yearly),
          child: Container(
            alignment: Alignment.center,
            decoration: on
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF4DB8FF), _blue],
                    ),
                  )
                : null,
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: Hm.ar(
                12.5,
                weight: FontWeight.w700,
                color: on ? Colors.white : p.text,
                height: 1.35,
              ),
            ),
          ),
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: dark ? const Color(0xFF0B1426) : Colors.white,
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: dark
                  ? const [Color(0xFF0B1426), Color(0xFF0E1A31)]
                  : const [Color(0xFFFFFFFF), Color(0xFFF3F8FF)],
            ),
          ),
          child: SafeArea(
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 16),
                children: [
                  // header: back (left) · logo · avatar (right)
                  Row(
                    textDirection: TextDirection.ltr,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: p.icon,
                          textDirection: TextDirection.ltr,
                        ),
                      ),
                      const Expanded(child: Center(child: FlowLogo())),
                      const Padding(
                        padding: EdgeInsets.only(right: 6),
                        child: ProfileAvatar(size: 42),
                      ),
                    ],
                  ),
                  Divider(color: line, height: 14),

                  // hero (first = right: the crown)
                  Row(
                    children: [
                      const SizedBox(
                        width: 134,
                        height: 104,
                        child: CustomPaint(painter: _HeroPainter()),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              'الباقات المميزة',
                              style: Hm.ar(
                                27,
                                weight: FontWeight.w700,
                                color: p.text,
                              ),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'استمتع بتجربة كاملة مع جميع مميزات Mavora',
                                style: Hm.ar(12.5, color: p.textSecondary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: panel,
                    child: Row(
                      children: [
                        feature(
                          _tinted(_purple, const CrownIcon(size: 26)),
                          'جميع المميزات\nبدون قيود',
                        ),
                        sep(),
                        feature(
                          const Icon(
                            Icons.bolt_rounded,
                            color: _blue,
                            size: 28,
                          ),
                          'معالجة أسرع\nوفعالية أعلى',
                        ),
                        sep(),
                        feature(
                          const Icon(
                            Icons.headset_mic_rounded,
                            color: _blue,
                            size: 27,
                          ),
                          'دعم فني\nمباشر',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 13),

                  Center(
                    child: Container(
                      width: 228,
                      height: 42,
                      decoration: panel.copyWith(
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        children: [
                          segment('شهري', false),
                          segment('سنوي\n(يوفر 50%)', true),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  Row(
                    children: [
                      for (var i = 0; i < 3; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          flex: const [110, 130, 112][i],
                          child: _PlanCard(
                            index: i,
                            price: _yearly
                                ? _plans[i].yearly
                                : _plans[i].monthly,
                            onTap: () => _choose(_plans[i]),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),

                  // secure payment (first = right)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    padding: const EdgeInsets.all(10),
                    decoration: panel,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.verified_user_rounded,
                          color: _blue,
                          size: 32,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'دفع آمن وموثوق',
                                style: Hm.ar(
                                  14,
                                  weight: FontWeight.w700,
                                  color: p.text,
                                ),
                              ),
                              Text(
                                'جميع عمليات الدفع محمية بتقنيات تشفير متقدمة.',
                                style: Hm.ar(
                                  9.5,
                                  color: p.textSecondary,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Row(
                          textDirection: TextDirection.ltr,
                          children: [
                            _PayChip(
                              Text(
                                'VISA',
                                style: Hm.latin(
                                  11,
                                  weight: FontWeight.w900,
                                  color: p.text,
                                ).copyWith(fontStyle: FontStyle.italic),
                              ),
                            ),
                            const _PayChip(
                              SizedBox(
                                width: 23,
                                height: 15,
                                child: Stack(
                                  children: [
                                    Positioned(
                                      left: 0,
                                      child: CircleAvatar(
                                        radius: 7.5,
                                        backgroundColor: Color(0xFFEB001B),
                                      ),
                                    ),
                                    Positioned(
                                      right: 0,
                                      child: CircleAvatar(
                                        radius: 7.5,
                                        backgroundColor: Color(0xDDF79E1B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            _PayChip(
                              Row(
                                textDirection: TextDirection.ltr,
                                children: [
                                  Icon(Icons.apple, size: 13, color: p.text),
                                  Text(
                                    'Pay',
                                    style: Hm.latin(10.5, color: p.text),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _tinted(Color color, Widget child) => ColorFiltered(
  colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
  child: child,
);

class _PayChip extends StatelessWidget {
  const _PayChip(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 26,
    margin: const EdgeInsets.only(right: 4),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: FlowPalette.of(context).isDark
          ? const Color(0xFF1B2B45)
          : Colors.white,
      borderRadius: BorderRadius.circular(7),
    ),
    child: FittedBox(fit: BoxFit.scaleDown, child: child),
  );
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.index,
    required this.price,
    required this.onTap,
  });

  /// 0 basic · 1 popular · 2 pro
  final int index;
  final String price;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final dark = p.isDark;
    final plan = _plans[index];
    final popular = index == 1;
    final head = popular ? Colors.white : p.text;

    final colors = switch (index) {
      0 =>
        dark
            ? const [Color(0xFF172438), Color(0xFF172438)]
            : const [Color(0xFFF8FBFF), Color(0xFFF8FBFF)],
      1 =>
        dark
            ? const [Color(0xFF1B4C96), Color(0xFF12294F)]
            : const [Color(0xFF3F9BFF), Color(0xFFEEF6FF)],
      _ =>
        dark
            ? const [Color(0xFF262650), Color(0xFF1C2140)]
            : const [Color(0xFFF3EDFF), Color(0xFFF8F5FF)],
    };
    final border = switch (index) {
      0 => dark ? const Color(0xFF263A57) : const Color(0xFFE3EEFC),
      1 => const Color(0xFF3FA0FF),
      _ => dark ? const Color(0xFF3A3A6A) : const Color(0xFFE3D8FF),
    };

    final icon = switch (index) {
      0 => Transform.rotate(
        angle: -0.6,
        child: Icon(
          Icons.send_rounded,
          color: dark ? const Color(0xFF4DA8FF) : const Color(0xFF8FA3C4),
          size: 32,
          textDirection: TextDirection.ltr,
        ),
      ),
      1 => _tinted(
        dark ? const Color(0xFF5CC0FF) : Colors.white,
        const CrownIcon(size: 36),
      ),
      _ => const Icon(Icons.diamond_rounded, color: _purple, size: 36),
    };

    Widget fit(Widget child) => FittedBox(fit: BoxFit.scaleDown, child: child);

    final card = Container(
      height: popular ? 294 : 280,
      padding: const EdgeInsets.fromLTRB(6, 14, 6, 9),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: const Alignment(0, 0.1),
          colors: colors,
        ),
        border: Border.all(color: border, width: popular ? 1.6 : 1),
        boxShadow: [
          if (popular)
            BoxShadow(
              color: _blue.withValues(alpha: dark ? 0.55 : 0.3),
              blurRadius: 14,
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 36, child: Center(child: icon)),
          const SizedBox(height: 4),
          fit(
            Text(
              plan.name,
              style: Hm.ar(13.5, weight: FontWeight.w700, color: head),
            ),
          ),
          fit(
            Text(
              price,
              textDirection: TextDirection.ltr,
              style: Hm.latin(21, color: head),
            ),
          ),
          fit(Text('/ شهر', style: Hm.ar(11, color: head, height: 1.3))),
          Divider(color: p.textSecondary.withValues(alpha: 0.2), height: 13),
          for (var i = 0; i < plan.features.length; i++)
            SizedBox(
              height: 22,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: fit(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        plan.noStudio && i == 3
                            ? Icons.close_rounded
                            : Icons.check_rounded,
                        size: 14,
                        color: plan.noStudio && i == 3
                            ? p.radioIdle
                            : plan.accent,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        plan.features[i],
                        style: Hm.ar(
                          10.5,
                          color: plan.noStudio && i == 3 ? p.radioIdle : p.text,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const Spacer(),
          GestureDetector(
            onTap: onTap,
            child: Container(
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                gradient: index == 0
                    ? null
                    : LinearGradient(
                        colors: popular
                            ? const [Color(0xFF4DB8FF), _blue]
                            : const [Color(0xFFA78BFA), _purple],
                      ),
                border: index == 0 ? Border.all(color: _blue) : null,
              ),
              child: fit(
                Text(
                  'اختر هذه الباقة',
                  style: Hm.ar(
                    11.5,
                    weight: FontWeight.w700,
                    color: index == 0 ? _blue : Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (!popular) return card;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        card,
        Positioned(
          top: -12,
          left: 14,
          right: 14,
          child: Container(
            height: 22,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              gradient: const LinearGradient(
                colors: [Color(0xFFA78BFA), Color(0xFF5B6CF0)],
              ),
            ),
            child: fit(
              Row(
                children: [
                  const Icon(Icons.star_rounded, size: 13, color: Colors.white),
                  const SizedBox(width: 4),
                  Text(
                    'الأكثر شيوعًا',
                    style: Hm.ar(10.5, weight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Golden crown on two blue cushions, with sparkles.
class _HeroPainter extends CustomPainter {
  const _HeroPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // drawn on a 134 × 104 board
    canvas.drawOval(
      const Rect.fromLTWH(2, 8, 130, 94),
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x663F9BFF), Color(0x003F9BFF)],
        ).createShader(const Rect.fromLTWH(2, 8, 130, 94)),
    );

    void slab(double y, double half, Color top, Color side) {
      Path diamond(double dy) => Path()
        ..moveTo(67, y + dy - half * 0.34)
        ..lineTo(67 + half, y + dy)
        ..lineTo(67, y + dy + half * 0.34)
        ..lineTo(67 - half, y + dy)
        ..close();
      canvas.drawPath(diamond(8), Paint()..color = side);
      canvas.drawPath(diamond(0), Paint()..color = top);
    }

    slab(80, 50, const Color(0xFF4DA6FF), const Color(0xFF1F55C8));
    slab(68, 42, const Color(0xFF7FA8FF), const Color(0xFF3A5BE0));

    final crown = Path()
      ..moveTo(46, 66)
      ..lineTo(38, 30)
      ..lineTo(54, 43)
      ..lineTo(67, 17)
      ..lineTo(80, 43)
      ..lineTo(96, 30)
      ..lineTo(88, 66)
      ..quadraticBezierTo(67, 74, 46, 66)
      ..close();
    final gold = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFE08A), Color(0xFFF5A623)],
      ).createShader(const Rect.fromLTWH(38, 17, 58, 55));
    canvas.drawPath(crown, gold);
    // soft highlight on the left side of the crown
    canvas.drawPath(
      Path()
        ..moveTo(46, 66)
        ..lineTo(38, 30)
        ..lineTo(54, 43)
        ..lineTo(60, 32)
        ..lineTo(58, 68)
        ..close(),
      Paint()..color = const Color(0x33FFFFFF),
    );
    for (final c in const [Offset(38, 28), Offset(67, 15), Offset(96, 28)]) {
      canvas.drawCircle(c, 5, gold);
    }
    canvas.drawCircle(
      const Offset(67, 54),
      5,
      Paint()..color = const Color(0xFFFFF3CC),
    );

    for (final (c, r) in const [
      (Offset(22, 26), 8.0),
      (Offset(114, 52), 10.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy - r)
          ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
          ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
          ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
          ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r),
        Paint()..color = const Color(0xFFFFCF6E),
      );
    }
  }

  @override
  bool shouldRepaint(_HeroPainter old) => false;
}

class _CheckoutSheet extends StatefulWidget {
  const _CheckoutSheet({
    required this.plan,
    required this.price,
    required this.yearly,
  });

  final _Plan plan;
  final String price;
  final bool yearly;

  @override
  State<_CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<_CheckoutSheet> {
  static const _methods = ['VISA •••• 4242', 'Mastercard •••• 8821', 'Apple Pay / Google Pay'];
  String _selectedMethod = _methods.first;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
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
            Text('تأكيد الاشتراك', style: Hm.ar(20, weight: FontWeight.w700, color: p.text)),
            const SizedBox(height: 10),
            FlowCard(
              radius: 16,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.plan.name, style: Hm.ar(16.5, weight: FontWeight.w700, color: p.text)),
                        Text(
                          '${widget.yearly ? 'فوترة سنوية' : 'فوترة شهرية'} • +${widget.plan.bonusCredits} رصيد AI',
                          style: Hm.ar(13, color: p.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${widget.price}/شهر',
                    textDirection: TextDirection.ltr,
                    style: Hm.latin(17, weight: FontWeight.w700, color: widget.plan.accent),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text('وسيلة الدفع', style: Hm.ar(15, weight: FontWeight.w700, color: p.text)),
            const SizedBox(height: 8),
            for (final m in _methods) ...[
              FlowCard(
                radius: 14,
                height: 48,
                selected: _selectedMethod == m,
                onTap: () => setState(() => _selectedMethod = m),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    Icon(Icons.credit_card_rounded, color: p.accent, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(m, style: Hm.latin(14.5, weight: FontWeight.w500, color: p.text)),
                    ),
                    FlowRadio(selected: _selectedMethod == m),
                  ],
                ),
              ),
              const SizedBox(height: 6),
            ],
            const SizedBox(height: 10),
            FlowPrimaryButton(
              label: 'تفعيل الاشتراك الآن',
              icon: Icons.verified_rounded,
              onPressed: () => Navigator.of(context).pop(_selectedMethod),
            ),
          ],
        ),
      ),
    );
  }
}
