import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../home/home_style.dart';
import '../settings/settings_pages.dart';
import '../settings/support_screen.dart';
import 'flow_palette.dart';
import 'widgets/flow_controls.dart';
import 'widgets/flow_scaffold.dart';

/// "الإعدادات" — notifications, privacy, appearance (light / dark), language,
/// account, about and support.
///
/// Notifications switch and appearance are live; every other row opens its page.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool get _notifications => appNotifications.value;

  void _setNotifications(bool v) => setState(() => appNotifications.value = v);

  void _about() {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final p = FlowPalette.of(ctx);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: p.card,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('Mavora', style: Hm.latin(20, color: p.text)),
            content: Text(
              'الإصدار 1.0.0\nتحميل وتحويل وترجمة الوسائط بالذكاء الاصطناعي.',
              style: Hm.ar(14, color: p.textSecondary, height: 1.6),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text('حسناً', style: Hm.ar(15, weight: FontWeight.w700, color: p.accent)),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      trailing: FlowTrailing.bell,
      plainHeader: true,
      headerGap: 6,
      horizontalPadding: 14,
      background: const _Background(),
      children: [
        const _Hero(),
        const SizedBox(height: 14),
        _SettingTile(
          icon: Icons.notifications_none_rounded,
          title: 'الإشعارات',
          subtitle: 'إدارة إشعاراتك وتفضيلات التنبيه',
          height: 74,
          onTap: () => _setNotifications(!_notifications),
          trailing: _Toggle(value: _notifications, onChanged: _setNotifications),
        ),
        const SizedBox(height: 5),
        _SettingTile(
          icon: Icons.verified_user_outlined,
          title: 'الخصوصية والأمان',
          subtitle: 'إعدادات الأمان والخصوصية',
          onTap: () => PrivacySecurityScreen.open(context),
        ),
        const SizedBox(height: 5),
        const _AppearanceCard(),
        const SizedBox(height: 5),
        _SettingTile(
          icon: Icons.language_rounded,
          title: 'اللغة والمنطقة',
          subtitle: 'العربية',
          onTap: () => LanguageScreen.open(context),
        ),
        const SizedBox(height: 5),
        _SettingTile(
          icon: Icons.tune_rounded,
          title: 'الخدمات والاتصال',
          subtitle: 'إعدادات التنزيل ومفتاح AI والخادم',
          onTap: () => ServiceSettingsScreen.open(context),
        ),
        const SizedBox(height: 5),
        _SettingTile(
          icon: Icons.delete_outline_rounded,
          title: 'إدارة الحساب',
          subtitle: 'حذف الحساب أو إيقافه مؤقتاً',
          onTap: () => AccountManagementScreen.open(context),
        ),
        const SizedBox(height: 5),
        _SettingTile(
          icon: Icons.info_outline_rounded,
          title: 'حول التطبيق',
          subtitle: 'الإصدار 1.0.0',
          onTap: _about,
        ),
        const SizedBox(height: 16),
        _SupportCard(onTap: () => SupportScreen.open(context)),
      ],
    );
  }
}

// ── background (plain gradient, the design has no waves here) ──

class _Background extends StatelessWidget {
  const _Background();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [Color(0xFF0F1928), Color(0xFF111B2C)]
              : const [Color(0xFFF8FAFE), Color(0xFFF2F6FE)],
        ),
      ),
    );
  }
}

// ── hero ────────────────────────────────────────────────────────────────────

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final tint = p.isDark ? const Color(0xFF12294D) : const Color(0xFFDCEAFB);

    return SizedBox(
      height: 96,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // tinted band that reaches the left edge of the screen
          Positioned(
            left: -14,
            right: 0,
            top: 0,
            bottom: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [tint, tint.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          Row(
        children: [

          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'الإعدادات',
                    style: Hm.ar(30, weight: FontWeight.w700, color: p.text, height: 1.25),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'قم بتخصيص تجربتك في تطبيق Mavora',
                    style: Hm.ar(13.5, color: p.text, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 150,
            height: 96,
            child: CustomPaint(painter: _GearsPainter(p.isDark)),
          ),
        ],
          ),
        ],
      ),
    );
  }
}

class _GearsPainter extends CustomPainter {
  const _GearsPainter(this.dark);

  final bool dark;

  Path _gear(Offset c, double outer, double inner, int teeth) {
    final path = Path();
    final step = math.pi * 2 / teeth;
    for (var i = 0; i < teeth; i++) {
      final a = i * step;
      final points = <(double, double)>[
        (a, inner),
        (a + step * 0.18, outer),
        (a + step * 0.42, outer),
        (a + step * 0.60, inner),
      ];
      for (var j = 0; j < points.length; j++) {
        final (angle, radius) = points[j];
        final o = Offset(c.dx + math.cos(angle) * radius, c.dy + math.sin(angle) * radius);
        if (i == 0 && j == 0) {
          path.moveTo(o.dx, o.dy);
        } else {
          path.lineTo(o.dx, o.dy);
        }
      }
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    void gear(
      Offset c,
      double outer,
      double inner,
      int teeth,
      List<Color> colors,
      double hole,
      double alpha,
    ) {
      canvas.drawPath(
        _gear(c, outer, inner, teeth),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [for (final color in colors) color.withValues(alpha: alpha)],
          ).createShader(Rect.fromCircle(center: c, radius: outer)),
      );
      canvas.drawCircle(
        c,
        hole,
        Paint()..color = (dark ? const Color(0xFFBFD3FF) : const Color(0xFFE4EEFF)).withValues(alpha: alpha),
      );
      canvas.drawCircle(
        c,
        hole * 0.58,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF6FA8FF).withValues(alpha: alpha),
              const Color(0xFF4A63E8).withValues(alpha: alpha),
            ],
          ).createShader(Rect.fromCircle(center: c, radius: hole)),
      );
    }

    // soft gear behind, main gear, small gear
    gear(const Offset(38, 52), 34, 28, 9, const [Color(0xFFB5CCF7), Color(0xFF8FB0F0)], 12,
        dark ? 0.32 : 0.55);
    gear(const Offset(86, 52), 42, 35, 10, const [Color(0xFF7FB2FF), Color(0xFF4A63E8)], 17, 1);
    gear(const Offset(124, 84), 18, 14, 8, const [Color(0xFF8F9CFF), Color(0xFF6A5BE8)], 6.5, 1);
  }

  @override
  bool shouldRepaint(_GearsPainter old) => old.dark != dark;
}

// ── rows ────────────────────────────────────────────────────────────────────

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
    this.height = 64,
  });

  final double height;

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// Shown between the text and the chevron (the notifications switch).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowCard(
      radius: 18,
      height: height,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Icon(icon, color: p.accent, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Hm.ar(17, weight: FontWeight.w700, color: p.text, height: 1.3)),
                Text(subtitle, style: Hm.ar(12.5, color: p.textSecondary, height: 1.4)),
              ],
            ),
          ),
          if (trailing != null) ...[trailing!, const SizedBox(width: 14)],
          // chevron_right flips in RTL → points left, like the design
          Icon(Icons.chevron_right_rounded, color: p.icon, size: 28),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 60,
        height: 34,
        padding: const EdgeInsets.all(3),
        // physical alignment: the knob is on the right when the switch is on
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17),
          color: value ? const Color(0xFF2F7BFF) : p.radioIdle.withValues(alpha: 0.5),
        ),
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 4)],
          ),
        ),
      ),
    );
  }
}

// ── المظهر ──────────────────────────────────────────────────────────────────

class _AppearanceCard extends StatelessWidget {
  const _AppearanceCard();

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return FlowCard(
      radius: 18,
      padding: const EdgeInsets.fromLTRB(10, 10, 16, 10),
      // the chevron sits on the left, above the "داكن" button
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 18,
            child: Icon(Icons.chevron_right_rounded, color: p.icon, size: 28),
          ),
          Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.palette_rounded, color: Color(0xFF3B82F6), size: 30),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'المظهر',
                      style: Hm.ar(17, weight: FontWeight.w700, color: p.text, height: 1.3),
                    ),
                    Text(
                      'اختيار الوضع المفضل',
                      style: Hm.ar(11.5, color: p.textSecondary, height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // first = right: فاتح on the right, داكن on the left
          // indented so the buttons line up with the title, not the icon
          Padding(
            padding: const EdgeInsets.only(right: 44),
            child: Row(
            children: [
              Expanded(
                child: _ThemeOption(
                  icon: Icons.wb_sunny_outlined,
                  label: 'فاتح',
                  selected: !p.isDark,
                  onTap: () => appThemeMode.value = ThemeMode.light,
                ),
              ),
              const SizedBox(width: 22),
              Expanded(
                child: _ThemeOption(
                  icon: Icons.nightlight_outlined,
                  label: 'داكن',
                  selected: p.isDark,
                  onTap: () => appThemeMode.value = ThemeMode.dark,
                ),
              ),
            ],
            ),
          ),
        ],
          ),
        ],
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 38,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: selected
              ? (p.isDark ? const Color(0xFF0F2547) : const Color(0xFFEAF3FF))
              : (p.isDark ? const Color(0xFF111B2E) : const Color(0xFFF0F5FC)),
          border: Border.all(
            color: selected ? p.accent : Colors.transparent,
            width: 1.8,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? p.accent : p.textSecondary, size: 22),
            const SizedBox(width: 8),
            Text(
              label,
              style: Hm.ar(
                15,
                weight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? p.text : p.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── الدعم والمساعدة ─────────────────────────────────────────────────────────

class _SupportCard extends StatelessWidget {
  const _SupportCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: p.isDark ? const Color(0xFF12284A) : const Color(0xFFDCEAFB),
          border: Border.all(
            color: p.isDark ? const Color(0xFF2F5C9E) : const Color(0xFFC4DCF7),
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.headset_mic_outlined, color: p.accent, size: 38),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'الدعم والمساعدة',
                    style: Hm.ar(16.5, weight: FontWeight.w700, color: p.text, height: 1.3),
                  ),
                  Text(
                    'تواصل معنا في حال وجود أي استفسار',
                    style: Hm.ar(12.5, color: p.textSecondary, height: 1.4),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: p.accent, size: 28),
          ],
        ),
      ),
    );
  }
}
