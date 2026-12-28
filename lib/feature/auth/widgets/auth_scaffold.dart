import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_assets.dart';
import '../../../core/auth_style.dart';
import 'auth_background.dart';

/// Shared frame of the login / sign-up screens: themed background with waves,
/// RTL direction, the logo, and a scrollable column (keyboard friendly).
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.logoTop,
    required this.logoWidthFactor,
    required this.children,
  });

  /// Distance from the top of the screen to the logo, in dp (from the design).
  final double logoTop;

  /// Logo width as a fraction of the screen width.
  final double logoWidthFactor;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    Au.sync(context);
    final media = MediaQuery.of(context);
    final logoWidth = media.size.width * logoWidthFactor;
    final top = logoTop < media.padding.top + 24
        ? media.padding.top + 24
        : logoTop;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Au.dark ? Brightness.light : Brightness.dark,
          statusBarBrightness: Au.dark ? Brightness.dark : Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: Au.bg,
          body: Stack(
            fit: StackFit.expand,
            children: [
              const AuthBackground(),
              SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(
                  22,
                  top,
                  22,
                  media.padding.bottom + 28,
                ),
                child: Column(
                  children: [
                    Image.asset(
                      Au.dark ? AppAssets.logoDark : AppAssets.logoLight,
                      width: logoWidth,
                      cacheWidth: (logoWidth * media.devicePixelRatio).round(),
                      filterQuality: FilterQuality.high,
                      semanticLabel: 'Mavora',
                    ),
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
