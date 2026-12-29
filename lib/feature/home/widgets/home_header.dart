import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/app_assets.dart';
import '../../../core/app_theme.dart';
import '../../download_flow/flow_palette.dart';
import '../../notifications/notifications_screen.dart';
import '../home_style.dart';

/// Top row: profile (left), Mavora logo (center), settings (right).
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, this.onProfile, this.onSettings});

  final VoidCallback? onProfile;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return SizedBox(
      height: 68,
      child: Stack(
        children: [
          const Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.only(top: 22),
              child: _MavoraLockup(),
            ),
          ),
          Positioned(
            left: 3,
            top: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onProfile,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  ValueListenableBuilder<String?>(
                    valueListenable: appAvatarPath,
                    builder: (context, path, _) {
                      final hasFile = path != null && File(path).existsSync();
                      return _RoundIcon(
                        size: 38,
                        child: hasFile
                            ? ClipOval(
                                child: Image.file(
                                  File(path),
                                  width: 36,
                                  height: 36,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.person_rounded,
                                    color: Hm.blue,
                                    size: 24,
                                  ),
                                ),
                              )
                            : const Icon(Icons.person_rounded, color: Hm.blue, size: 24),
                      );
                    },
                  ),
                  // online dot
                  Positioned(
                    right: -1,
                    bottom: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2ED47A),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: p.isDark ? const Color(0xFF0A1630) : Colors.white,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 3,
            top: 1,
            child: Row(
              children: [
                // notifications (blue dot only when something is unread)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => NotificationsScreen.open(context),
                  child: ListenableBuilder(
                    listenable: notificationsStore,
                    builder: (context, _) => Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const _RoundIcon(
                          size: 37,
                          child: Icon(Icons.notifications_none_rounded, color: Hm.blue, size: 23),
                        ),
                        if (notificationsStore.unread > 0)
                          Positioned(
                            top: 1,
                            right: 1,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2F8BFF),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: p.isDark ? const Color(0xFF0A1630) : Colors.white,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onSettings,
                  child: const _RoundIcon(
                    size: 37,
                    child: Icon(Icons.settings_rounded, color: Hm.blue, size: 22),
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

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.size, required this.child});

  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = FlowPalette.of(context).isDark;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF14295A), Color(0xFF0B1836)]
              : const [Colors.white, Color(0xFFF1F6FE)],
        ),
        border: Border.all(
          color: dark ? const Color(0xFF28478A) : const Color(0xFFD3E2F7),
          width: 1.3,
        ),
        boxShadow: dark
            ? null
            : const [BoxShadow(color: Color(0x1A2F6BD0), blurRadius: 10, offset: Offset(0, 3))],
      ),
      child: child,
    );
  }
}

/// Horizontal logo: the symbol (cropped from the logo file) + "Mavora" text.
///
/// The logo file contains the symbol on top and the name below it, so only
/// the top part is shown ([_symbolHeightFactor]); tweak it if your file differs.
class _MavoraLockup extends StatelessWidget {
  const _MavoraLockup();

  static const _imageHeight = 64.0;
  static const _symbolHeightFactor = 0.67;

  @override
  Widget build(BuildContext context) {
    final dark = FlowPalette.of(context).isDark;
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
              dark ? AppAssets.logoDark : AppAssets.logoLight,
              height: _imageHeight,
              cacheHeight: (_imageHeight * dpr).round(),
              filterQuality: FilterQuality.high,
              semanticLabel: 'Mavora',
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          'Mavora',
          style: GoogleFonts.outfit(
            fontSize: 31,
            fontWeight: FontWeight.w700,
            color: dark ? Colors.white : const Color(0xFF14285C),
            height: 1.1,
          ),
        ),
      ],
    );
  }
}
