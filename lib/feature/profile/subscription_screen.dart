import 'package:flutter/material.dart';

import '../download_flow/flow_palette.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../home/home_style.dart';
import 'plans_screen.dart';

/// "تفاصيل الاشتراك": the plan the user is subscribed to, its benefits,
/// and manage / cancel actions.
class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({
    super.key,
    this.planName = 'الباقة الشهرية',
    this.renewal = 'تجديد في 25 يناير 2026',
    this.active = true,
    this.features = const ['ميزات متقدمة', 'دعم أولوية', 'بدون إعلانات'],
    this.onManage,
    this.onCancel,
  });

  // demo values: pass the real ones from your API
  final String planName;
  final String renewal;
  final bool active;
  final List<String> features;

  final VoidCallback? onManage;

  final VoidCallback? onCancel;

  static Future<void> open(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const SubscriptionScreen()));

  void _soon(BuildContext context, [String message = 'قريبًا']) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Directionality(
              textDirection: TextDirection.rtl,
              child: Text(message),
            ),
          ),
        );

  Future<void> _confirmCancel(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final p = FlowPalette.of(ctx);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: p.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              'إلغاء الاشتراك؟',
              style: Hm.ar(18, weight: FontWeight.w700, color: p.text),
            ),
            content: Text(
              'ستفقد مزايا الباقة عند انتهاء الفترة الحالية.',
              style: Hm.ar(15, color: p.textSecondary, height: 1.5),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text('تراجع', style: Hm.ar(15, color: p.textSecondary)),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(
                  'إلغاء الاشتراك',
                  style: Hm.ar(
                    15,
                    weight: FontWeight.w700,
                    color: const Color(0xFFE5303F),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (ok != true || !context.mounted) return;
    if (onCancel != null) {
      onCancel!();
    } else {
      _soon(context, 'سيتم تفعيل الإلغاء بعد ربط الدفع');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final dark = p.isDark;

    return FlowScaffold(
      trailing: FlowTrailing.bell,
      plainHeader: true,
      headerGap: 20,
      background: ColoredBox(
        color: dark ? const Color(0xFF0F1A2A) : const Color(0xFFF7F9FE),
      ),
      children: [
        Text(
          'تفاصيل الاشتراك',
          textAlign: TextAlign.center,
          style: Hm.ar(26, weight: FontWeight.w700, color: p.text, height: 1.3),
        ),
        const SizedBox(height: 4),
        Text(
          'معلومات اشتراكك الحالية',
          textAlign: TextAlign.center,
          style: Hm.ar(15, color: p.textSecondary, height: 1.5),
        ),
        const SizedBox(height: 20),

        // ── current plan ──
        Container(
          height: 134,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: dark ? const Color(0xFF2C4C7E) : const Color(0xFFD3E4FC),
              width: 1.2,
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? const [Color(0xFF1D3459), Color(0xFF14243D)]
                  : const [Color(0xFFDCEAFF), Color(0xFFEAF2FF)],
            ),
          ),
          child: Stack(
            children: [
              // RTL: first = right
              Row(
                children: [
                  const _SubCrown(),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 14),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            planName,
                            style: Hm.ar(
                              22,
                              weight: FontWeight.w700,
                              color: p.text,
                              height: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.calendar_month_outlined,
                                color: p.icon,
                                size: 20,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                renewal,
                                style: Hm.ar(14.5, color: p.text, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Positioned(left: 0, top: 14, child: _StatusBadge(active: active)),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ── benefits ──
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF152032) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: dark ? const Color(0xFF233552) : const Color(0xFFE6EEFA),
              width: 1.2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'مزايا الاشتراك',
                style: Hm.ar(18, weight: FontWeight.w700, color: p.text),
              ),
              const SizedBox(height: 10),
              for (final f in features)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF3B8DF8),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(f, style: Hm.ar(16, color: p.text, height: 1.4)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // ── actions ──
        _ActionButton(
          icon: Icons.settings_rounded,
          label: 'إدارة الاشتراك',
          fill: dark ? const Color(0xFF3B9BFF) : const Color(0xFFD9E8FF),
          border: dark ? const Color(0xFF3B9BFF) : const Color(0xFF3B8DF8),
          color: dark ? Colors.white : const Color(0xFF1F5FD6),
          onTap: onManage ?? () => _soon(context),
        ),
        const SizedBox(height: 10),
        _ActionButton(
          icon: Icons.delete_outline_rounded,
          label: 'إلغاء الاشتراك',
          fill: dark ? const Color(0xFF4B2234) : const Color(0xFFFDE4E4),
          border: dark ? const Color(0xFFB5465A) : const Color(0xFFF28B8B),
          color: dark ? const Color(0xFFFF7A84) : const Color(0xFFE5303F),
          onTap: () => _confirmCancel(context),
        ),
        const SizedBox(height: 12),
        const FlowInfoPill(
          text: 'يمكنك إلغاء الاشتراك في أي وقت',
          height: 48,
          radius: 14,
        ),
        const SizedBox(height: 6),
        TextButton.icon(
          onPressed: () => PlansScreen.open(context),
          icon: Icon(
            Icons.workspace_premium_outlined,
            color: p.accent,
            size: 22,
          ),
          label: Text(
            'عرض جميع الباقات وتغيير الباقة',
            style: Hm.ar(15, weight: FontWeight.w700, color: p.accent),
          ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final dark = FlowPalette.of(context).isDark;
    final green = dark ? const Color(0xFF1F9D6B) : const Color(0xFFDDF7E8);
    final grey = dark ? const Color(0xFF3A4660) : const Color(0xFFE6EAF2);
    final ink = active
        ? (dark ? Colors.white : const Color(0xFF16A34A))
        : (dark ? const Color(0xFFB4BED2) : const Color(0xFF5B6781));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: active ? green : grey,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active
                  ? (dark ? const Color(0xFF9CF2C8) : const Color(0xFF16A34A))
                  : ink,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            active ? 'نشط' : 'منتهي',
            style: Hm.ar(
              13.5,
              weight: FontWeight.w600,
              color: ink,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.fill,
    required this.border,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color fill;
  final Color border;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return SizedBox(
      height: 54,
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: border, width: 1.3),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 26),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: Hm.ar(17, weight: FontWeight.w700, color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Blue-violet crown with sparkles.
class _SubCrown extends StatelessWidget {
  const _SubCrown();

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 96,
    height: 92,
    child: Stack(
      children: [
        Positioned.fill(child: CustomPaint(painter: _SubCrownPainter())),
        Positioned(
          right: 2,
          top: 4,
          child: FlowSparkle(size: 17, color: Color(0xFF5BB0FF)),
        ),
        Positioned(
          left: 6,
          top: 22,
          child: FlowSparkle(size: 8, color: Color(0xFF9CC8FF)),
        ),
      ],
    ),
  );
}

class _SubCrownPainter extends CustomPainter {
  const _SubCrownPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.translate(w / 2, h / 2 + 4);
    canvas.rotate(0.1);
    canvas.translate(-w / 2, -h / 2);

    // coordinates on a 96 × 92 board
    final body = Path()
      ..moveTo(14, 70)
      ..lineTo(8, 28)
      ..lineTo(32, 46)
      ..lineTo(48, 16)
      ..lineTo(64, 46)
      ..lineTo(88, 28)
      ..lineTo(82, 70)
      ..close();
    final rect = const Rect.fromLTWH(8, 16, 80, 54);

    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7FD0FF), Color(0xFF5A7BF2), Color(0xFF7A62E8)],
        ).createShader(rect),
    );
    // facets
    canvas.drawPath(
      Path()
        ..moveTo(32, 46)
        ..lineTo(48, 16)
        ..lineTo(48, 62)
        ..close(),
      Paint()..color = const Color(0x33FFFFFF),
    );
    canvas.drawPath(
      Path()
        ..moveTo(64, 46)
        ..lineTo(48, 62)
        ..lineTo(82, 70)
        ..lineTo(88, 28)
        ..close(),
      Paint()..color = const Color(0x22301C8F),
    );
    // base band
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(12, 66, 72, 14),
        const Radius.circular(7),
      ),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF5E8DF5), Color(0xFF3F55D8)],
        ).createShader(const Rect.fromLTWH(12, 66, 72, 14)),
    );
    // jewels
    final jewel = Paint()..color = const Color(0xFFD6ECFF);
    canvas.drawCircle(const Offset(8, 26), 5, jewel);
    canvas.drawCircle(const Offset(48, 13), 5, jewel);
    canvas.drawCircle(const Offset(88, 26), 5, jewel);
    canvas.drawCircle(
      const Offset(48, 50),
      4.5,
      Paint()..color = const Color(0xFFB9DBFF),
    );
  }

  @override
  bool shouldRepaint(_SubCrownPainter old) => false;
}
