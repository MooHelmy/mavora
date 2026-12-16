import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/app_assets.dart';
import '../flow_palette.dart';
import '../../notifications/notifications_screen.dart';
import '../settings_screen.dart';

enum FlowTrailing { home, settings, bell }

/// Shared frame of the download-flow screens: themed background with waves,
/// header (back · logo · home/settings) and a scrollable RTL column.
class FlowScaffold extends StatelessWidget {
  const FlowScaffold({
    super.key,
    required this.trailing,
    required this.children,
    this.logoLift = 0,
    this.onTrailing,
    this.horizontalPadding = 18,
    this.headerGap = 10,
    this.showBack = true,
    this.leadingSettings = false,
    this.plainHeader = false,
    this.bottomBar,
    this.background,
  });

  final FlowTrailing trailing;
  final List<Widget> children;

  /// Moves the logo up (the success screen has it a bit higher).
  final double logoLift;
  final VoidCallback? onTrailing;
  final double horizontalPadding;
  final double headerGap;

  /// `false` for tab screens (no back button, like the Downloads design).
  final bool showBack;

  /// Shows the settings button on the left instead of back (studio tab roots).
  final bool leadingSettings;

  /// Fixed bar at the bottom (e.g. the navigation bar); content scrolls under it.
  final Widget? bottomBar;

  /// Replaces the default waves background (used by the profile page).
  final Widget? background;

  /// Header buttons without the round background (the settings design).
  final bool plainHeader;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final p = FlowPalette.of(context);
    final top = media.padding.top + 8 > 58 ? media.padding.top + 8 : 58.0;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: p.isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: p.isDark ? Brightness.dark : Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: p.bgTop,
          extendBody: true,
          bottomNavigationBar: bottomBar == null
              ? null
              : Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    0,
                    horizontalPadding,
                    (media.padding.bottom > 12 ? media.padding.bottom : 12) + 8,
                  ),
                  child: bottomBar,
                ),
          body: Stack(
            fit: StackFit.expand,
            children: [
              background ?? const _FlowBackground(),
              SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  top,
                  horizontalPadding,
                  media.padding.bottom + 24 + (bottomBar == null ? 0 : 100),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _FlowHeader(
                      trailing: trailing,
                      logoLift: logoLift,
                      showBack: showBack,
                      leadingSettings: leadingSettings,
                      plain: plainHeader,
                      onTrailing: onTrailing,
                    ),
                    SizedBox(height: headerGap),
                    ...children,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Background ──────────────────────────────────────────────────────────────

class _FlowBackground extends StatelessWidget {
  const _FlowBackground();

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.bgTop, p.bgBottom],
        ),
      ),
      child: SizedBox.expand(child: CustomPaint(painter: _BackgroundPainter(p))),
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  _BackgroundPainter(this.p);

  final FlowPalette p;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (p.isDark) {
      // top-left blue blob
      final blob = Path()
        ..moveTo(0, 0)
        ..lineTo(w * 0.44, 0)
        ..cubicTo(w * 0.40, h * 0.05, w * 0.28, h * 0.10, w * 0.12, h * 0.13)
        ..cubicTo(w * 0.06, h * 0.14, w * 0.02, h * 0.15, 0, h * 0.16)
        ..close();
      canvas.drawPath(
        blob,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF123978), Color(0xFF0A1C40)],
          ).createShader(Rect.fromLTWH(0, 0, w * 0.44, h * 0.16)),
      );
    } else {
      // top-right pale circle
      canvas.drawCircle(
        Offset(w * 1.02, h * 0.02),
        w * 0.42,
        Paint()..color = const Color(0xFFE4EFFC),
      );
    }

    // bottom waves
    final back = Path()
      ..moveTo(0, h * 0.95)
      ..cubicTo(w * 0.25, h * 0.90, w * 0.55, h * 0.99, w, h * 0.92)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(back, Paint()..color = p.waveBack.withValues(alpha: 0.7));

    final front = Path()
      ..moveTo(0, h * 0.975)
      ..cubicTo(w * 0.30, h * 0.94, w * 0.60, h * 1.0, w, h * 0.965)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(front, Paint()..color = p.waveFront.withValues(alpha: 0.8));
  }

  @override
  bool shouldRepaint(_BackgroundPainter old) => old.p != p;
}

// ── Header ──────────────────────────────────────────────────────────────────

class _FlowHeader extends StatelessWidget {
  const _FlowHeader({
    required this.trailing,
    required this.logoLift,
    required this.showBack,
    required this.leadingSettings,
    required this.plain,
    required this.onTrailing,
  });

  final FlowTrailing trailing;
  final double logoLift;
  final bool showBack;
  final bool leadingSettings;
  final bool plain;
  final VoidCallback? onTrailing;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    // The design keeps back on the left and home/settings on the right.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        height: 41,
        child: Row(
          children: [
            if (leadingSettings)
              _CircleButton(
                plain: plain,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
                ),
                child: Icon(Icons.settings_outlined, color: p.icon, size: 22),
              )
            else if (showBack)
              _CircleButton(
                plain: plain,
                onTap: () => Navigator.of(context).maybePop(),
                child: Icon(Icons.chevron_left_rounded, color: p.icon, size: 30),
              )
            else
              const SizedBox(width: 41),
            Expanded(
              child: Center(
                child: Transform.translate(
                  offset: Offset(0, -logoLift),
                  child: const FlowLogo(),
                ),
              ),
            ),
            _CircleButton(
              plain: plain,
              onTap: onTrailing ??
                  switch (trailing) {
                    FlowTrailing.home => () => Navigator.of(context).popUntil((r) => r.isFirst),
                    FlowTrailing.settings => () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
                        ),
                    FlowTrailing.bell => () => NotificationsScreen.open(context),
                  },
              child: switch (trailing) {
                FlowTrailing.home => Icon(Icons.home_outlined, color: p.icon, size: 22),
                FlowTrailing.settings => Icon(Icons.settings_outlined, color: p.icon, size: 22),
                FlowTrailing.bell => ListenableBuilder(
                    listenable: notificationsStore,
                    builder: (context, _) => Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        Icon(Icons.notifications_none_rounded, color: p.icon, size: 28),
                        if (notificationsStore.unread > 0)
                          Positioned(
                            top: 6,
                            right: 7,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF2F8BFF),
                                border: Border.all(color: p.bgTop, width: 1.4),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.child, this.onTap, this.plain = false});

  final Widget child;
  final VoidCallback? onTap;
  final bool plain;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    if (plain) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(width: 41, height: 41, child: Center(child: child)),
      );
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 41,
        height: 41,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: p.circleFill,
          border: Border.all(color: p.circleBorder, width: 1.2),
          boxShadow: p.isDark
              ? null
              : [BoxShadow(color: p.shadow, blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: child,
      ),
    );
  }
}

/// Horizontal logo: symbol (cropped from the logo file) + "Mavora" text.
///
/// The logo files hold the symbol on top and the name under it, so only the
/// top part is shown. If your light logo is laid out differently, tweak the
/// two constants below.
class FlowLogo extends StatelessWidget {
  const FlowLogo({super.key});

  static const _imageHeight = 60.0;
  static const _symbolHeightFactor = 0.67;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.ltr,
      children: [
        ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: _symbolHeightFactor,
            child: Image.asset(
              p.isDark ? AppAssets.logoDark : AppAssets.logoLight,
              height: _imageHeight,
              cacheHeight: (_imageHeight * dpr).round(),
              filterQuality: FilterQuality.high,
              semanticLabel: 'Mavora',
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          'Mavora',
          style: GoogleFonts.outfit(
            fontSize: 25,
            fontWeight: FontWeight.w600,
            color: p.isDark ? Colors.white : const Color(0xFF14285C),
            height: 1.1,
          ),
        ),
      ],
    );
  }
}
