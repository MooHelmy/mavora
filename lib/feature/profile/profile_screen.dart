import 'package:flutter/material.dart';

import '../../core/account_store.dart';
import '../download_flow/flow_palette.dart';
import '../download_flow/settings_screen.dart';
import '../download_flow/widgets/flow_controls.dart';
import '../download_flow/widgets/flow_scaffold.dart';
import '../home/home_style.dart';
import '../settings/support_screen.dart';
import 'avatar_picker.dart';
import 'credits_screen.dart';
import 'plans_screen.dart';
import 'storage_screen.dart';
import 'subscription_screen.dart';
import 'user_profile.dart';
import 'widgets/profile_art.dart';
import 'widgets/profile_avatar.dart';

/// "الملف الشخصي" — account card, shortcuts (subscription, AI balance,
/// settings, help) and log out.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    this.profile,
    this.avatar,
    this.onLogout,
  });

  final UserProfile? profile;

  /// The user's photo (e.g. `NetworkImage(url)`); a drawn avatar is used when null.
  final ImageProvider? avatar;

  /// Called after the user confirms "تسجيل الخروج". Defaults to going back to
  /// the first screen.
  final VoidCallback? onLogout;

  static Future<void> open(BuildContext context, {VoidCallback? onLogout}) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => ProfileScreen(onLogout: onLogout)),
      );

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final p = FlowPalette.of(ctx);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: p.card,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('تسجيل الخروج؟', style: Hm.ar(18, weight: FontWeight.w700, color: p.text)),
            content: Text(
              'هل تريد تسجيل الخروج من حسابك؟',
              style: Hm.ar(15, color: p.textSecondary),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text('إلغاء', style: Hm.ar(15, color: p.textSecondary)),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(
                  'خروج',
                  style: Hm.ar(15, weight: FontWeight.w700, color: const Color(0xFFE5303F)),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (ok != true || !context.mounted) return;
    accountStore.logout();
    if (onLogout != null) {
      onLogout!();
    } else {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return ListenableBuilder(
      listenable: accountStore,
      builder: (context, _) {
        final activeProfile = profile ?? accountStore.profile;

        return FlowScaffold(
          trailing: FlowTrailing.bell,
          plainHeader: true,
          headerGap: 22,
          horizontalPadding: 14,
          background: const ProfileBackground(),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                'الملف الشخصي',
                style: Hm.ar(26, weight: FontWeight.w700, color: p.text, height: 1.3),
              ),
            ),
            const SizedBox(height: 18),
            _ProfileCard(
              profile: activeProfile,
              avatar: avatar,
              onCamera: () => changeAvatar(context),
            ),
            const SizedBox(height: 24),

            _MenuRow(
              icon: const CrownIcon(size: 32),
              title: 'الاشتراك',
              onTap: () => activeProfile.isPremium
                  ? SubscriptionScreen.open(context)
                  : PlansScreen.open(context),
            ),
            const SizedBox(height: 6),
            _MenuRow(
              icon: const ProfileAiIcon(size: 36),
              title: 'رصيد الذكاء الاصطناعي',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const CreditsScreen()),
              ),
            ),
            const SizedBox(height: 6),
            _MenuRow(
              icon: const Icon(Icons.storage_rounded, color: Color(0xFF3B8DF8), size: 34),
              title: 'إدارة التخزين',
              onTap: () => StorageScreen.open(context),
            ),
            const SizedBox(height: 6),
            _MenuRow(
              icon: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(Icons.settings_rounded, color: Color(0xFF3B8DF8), size: 36),
                  if (!p.isDark) const CircleAvatar(radius: 5, backgroundColor: Color(0xFFA8CFFF)),
                ],
              ),
              title: 'الإعدادات',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              ),
            ),
            const SizedBox(height: 6),
            _MenuRow(
              icon: Icon(
                p.isDark ? Icons.help_outline_rounded : Icons.help_rounded,
                color: p.isDark ? const Color(0xFF3FA0FF) : const Color(0xFF2F8BFF),
                size: 34,
              ),
              title: 'المساعدة',
              onTap: () => SupportScreen.open(context),
            ),
            const SizedBox(height: 25),

            _LogoutButton(onTap: () => _logout(context)),
          ],
        );
      },
    );
  }
}

// ── account card ────────────────────────────────────────────────────────────

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.profile, required this.avatar, required this.onCamera});

  final UserProfile profile;
  final ImageProvider? avatar;
  final VoidCallback onCamera;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    final radius = BorderRadius.circular(24);

    return SizedBox(
      height: 158,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: p.isDark
                    ? const [Color(0xFF29405E), Color(0xFF1A2B42)]
                    : const [Color(0xFFE5EFFE), Color(0xFFE5EFFE)],
              ),
            ),
          ),
          ClipRRect(
            borderRadius: radius,
            child: CustomPaint(painter: _CardWavePainter(p.isDark)),
          ),
          // soft circle behind the avatar, peeking above the card
          Positioned(
            right: -18,
            top: -6,
            width: 160,
            height: 160,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.isDark ? const Color(0x8C1E3B5E) : const Color(0x80DCEBFE),
              ),
            ),
          ),
          Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
              child: Row(
                children: [
                  // avatar + camera badge (right side)
                  Transform.translate(
                    offset: const Offset(0, -8),
                    child: SizedBox(
                    width: 112,
                    height: 112,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        ProfileAvatar(size: 112, image: avatar),
                        Positioned(
                          right: 0,
                          bottom: -12,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: onCamera,
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF3482F5),
                              ),
                              child: const Icon(Icons.photo_camera_rounded, color: Colors.white, size: 19),
                            ),
                          ),
                        ),
                      ],
                    ),
                    ),
                  ),
                  const SizedBox(width: 20),

                  // name · email · plan
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Hm.ar(24, weight: FontWeight.w700, color: p.text, height: 1.3),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.mail_outline_rounded, color: p.icon, size: 20),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                profile.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Hm.latin(14.5, weight: FontWeight.w500, color: p.text, height: 1.2),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: p.isDark ? const Color(0xFF2F61A9) : const Color(0xFFBDDAFD),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.person_rounded,
                                size: 18,
                                color: p.isDark ? const Color(0xFFBFDDFF) : const Color(0xFF14285C),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                profile.planLabel,
                                style: Hm.ar(
                                  14,
                                  weight: FontWeight.w600,
                                  color: p.isDark ? Colors.white : const Color(0xFF14285C),
                                  height: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _CardWavePainter extends CustomPainter {
  const _CardWavePainter(this.dark);

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // soft wave in the bottom-left corner
    final wave = Path()
      ..moveTo(0, h * 0.72)
      ..cubicTo(w * 0.10, h * 0.70, w * 0.20, h * 0.85, w * 0.28, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      wave,
      Paint()..color = dark ? const Color(0xFF1E375D) : const Color(0xFFCBE1FE),
    );
  }

  @override
  bool shouldRepaint(_CardWavePainter old) => old.dark != dark;
}

// ── menu ────────────────────────────────────────────────────────────────────

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.title, required this.onTap});

  final Widget icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: FlowCard(
      radius: 18,
      height: 60,
      fill: p.isDark ? const Color(0xFF18293E) : const Color(0xFFFBFCFE),
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          SizedBox(width: 38, height: 38, child: Center(child: icon)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: Hm.ar(17.5, weight: FontWeight.w700, color: p.text, height: 1.25),
            ),
          ),
          // chevron_right flips in RTL → points left, like the design
          Icon(Icons.chevron_right_rounded, color: p.icon, size: 30),
        ],
      ),
      ),
    );
  }
}

class CrownIcon extends StatelessWidget {
  const CrownIcon({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(size, size * 0.85), painter: const _CrownPainter());
}

class _CrownPainter extends CustomPainter {
  const _CrownPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    final body = Path()
      ..moveTo(w * 0.08, h * 0.88)
      ..lineTo(w * 0.02, h * 0.28)
      ..lineTo(w * 0.28, h * 0.56)
      ..lineTo(w * 0.50, h * 0.10)
      ..lineTo(w * 0.72, h * 0.56)
      ..lineTo(w * 0.98, h * 0.28)
      ..lineTo(w * 0.92, h * 0.88)
      ..close();

    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF6FC1FF), Color(0xFF2F7BEA)],
        ).createShader(rect),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.06, h * 0.78, w * 0.88, h * 0.20),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF2468D8),
    );
    final jewel = Paint()..color = const Color(0xFFBFE2FF);
    canvas.drawCircle(Offset(w * 0.03, h * 0.24), w * 0.065, jewel);
    canvas.drawCircle(Offset(w * 0.50, h * 0.07), w * 0.065, jewel);
    canvas.drawCircle(Offset(w * 0.97, h * 0.24), w * 0.065, jewel);
  }

  @override
  bool shouldRepaint(_CrownPainter old) => false;
}

// ── log out ─────────────────────────────────────────────────────────────────

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final color = p.isDark ? const Color(0xFFFF7A84) : const Color(0xFFE5303F);

    return Container(
      height: 52,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: Material(
        color: p.isDark ? const Color(0xFF4B2934) : const Color(0xFFFDE0E1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: p.isDark ? const Color(0xFFB5465A) : const Color(0xFFF28B8B),
            width: 1.4,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.logout_rounded, color: color, size: 26),
                const SizedBox(width: 10),
                Text('تسجيل الخروج', style: Hm.ar(17, weight: FontWeight.w600, color: color)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
