import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_assets.dart';
import '../../core/app_colors.dart';
import 'widgets/splash_background.dart';
import 'widgets/splash_spinner.dart';

/// Splash screen — light & dark (follows the system theme), matching the
/// "Mavora Light and Dark Splash Screens" design.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onFinished,
    this.duration = const Duration(milliseconds: 2500),
  });

  /// Called once the splash is done (navigate to the next screen here).
  final VoidCallback onFinished;
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // Measured on the design frame (470 x 946):
  //  logo group width  = 63% of screen width
  //  logo group center = 46.5% of screen height   -> Alignment y = -0.07
  //  spinner diameter  = 11.7% of width, center at 83.3% of height -> y = 0.666
  static const _logoWidthFactor = 0.63;
  static const _logoAlignment = Alignment(0, -0.07);
  static const _spinnerWidthFactor = 0.117;
  static const _spinnerAlignment = Alignment(0, 0.666);

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  )..forward();
  late final Animation<double> _fade =
      CurvedAnimation(parent: _intro, curve: Curves.easeOutCubic);

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.duration, widget.onFinished);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.sizeOf(context).width;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final logoWidth = width * _logoWidthFactor;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
        body: Stack(
          fit: StackFit.expand,
          children: [
            SplashBackground(isDark: isDark),

            // Logo (symbol + name come from the exported logo asset)
            Align(
              alignment: _logoAlignment,
              child: FadeTransition(
                opacity: _fade,
                child: Image.asset(
                  isDark ? AppAssets.logoDark : AppAssets.logoLight,
                  width: logoWidth,
                  // The light logo file is large (>1 MB): decode it at the size we need.
                  cacheWidth: (logoWidth * dpr).round(),
                  filterQuality: FilterQuality.high,
                  semanticLabel: 'Mavora',
                ),
              ),
            ),

            // Loader
            Align(
              alignment: _spinnerAlignment,
              child: SplashSpinner(
                size: width * _spinnerWidthFactor,
                isDark: isDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
