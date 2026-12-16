import 'package:flutter/material.dart';
import 'package:mavora/feature//auth/forgot_password_screen.dart';
import 'package:mavora/feature//auth/login_screen.dart';
import 'package:mavora/feature//auth/signup_screen.dart';
import 'package:mavora/feature//convert/convert_flow.dart';
import 'package:mavora/feature//download_flow/download_flow.dart';
import 'package:mavora/feature//download_flow/settings_screen.dart';
import 'package:mavora/feature//downloads/downloads_screen.dart';
import 'package:mavora/feature//home/activity_actions.dart';
import 'package:mavora/feature//home/home_screen.dart';
import 'package:mavora/feature//onboarding/onboarding_screen.dart';
import 'package:mavora/feature//profile/plans_screen.dart';
import 'package:mavora/feature//profile/profile_screen.dart';
import 'package:mavora/feature//studio/studio_flow.dart';
import 'package:mavora/feature/splash/splash_screen.dart';

import 'core/app_colors.dart';
import 'core/app_prefs.dart';
import 'core/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // restore the saved theme / notifications / profile photo before the first frame
  await AppPrefs.init();
  runApp(const MavoraApp());
}

class MavoraApp extends StatelessWidget {
  const MavoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeMode,
      builder: (context, mode, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Mavora',
        // Light / dark / system: changed from الإعدادات → المظهر and saved by AppPrefs.
        // Every screen (splash, onboarding, auth, home, flows) follows it.
        themeMode: mode,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          scaffoldBackgroundColor: AppColors.lightBg,
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: AppColors.darkBg,
        ),
        home: const _SplashPage(),
      ),
    );
  }
}

// ── Flow: Splash → Onboarding → Login ⇄ Sign-up → Home ─────────────────────

class _SplashPage extends StatelessWidget {
  const _SplashPage();

  @override
  Widget build(BuildContext context) =>
      SplashScreen(onFinished: () => _goTo(context, const _OnboardingPage()));
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage();

  @override
  Widget build(BuildContext context) =>
      OnboardingScreen(onFinished: () => _goTo(context, const _LoginPage()));
}

class _LoginPage extends StatelessWidget {
  const _LoginPage();

  @override
  Widget build(BuildContext context) => LoginScreen(
    onLoggedIn: () => _goTo(context, const _HomePage()),
    onSignUp: () => _goTo(context, const _SignUpPage()),
    onForgotPassword: () => _goTo(context, const _ForgotPasswordPage()),
  );
}

class _ForgotPasswordPage extends StatelessWidget {
  const _ForgotPasswordPage();

  @override
  Widget build(BuildContext context) =>
      ForgotPasswordScreen(onBack: () => _goTo(context, const _LoginPage()));
}

class _SignUpPage extends StatelessWidget {
  const _SignUpPage();

  @override
  Widget build(BuildContext context) => SignUpScreen(
    onSignedUp: () => _goTo(context, const _HomePage()),
    onLogin: () => _goTo(context, const _LoginPage()),
  );
}

/// Home, wired to the download flow:
///  • type a link in the bar + "تحليل"  → تحليل الرابط → تم التحليل بنجاح → تحميل
///  • "تحميل الوسائط" card              → تحليل الرابط → اختيار الوسائط → الجودة
/// Finishing either path pops back to this page (it is the first route) and
/// the new download appears in "النشاط الأخير".
class _HomePage extends StatelessWidget {
  const _HomePage();

  @override
  Widget build(BuildContext context) => HomeScreen(
    // profile icon in the header → الملف الشخصي; log out → login (clears the stack)
    onProfile: () => ProfileScreen.open(
      context,
      onLogout: () => Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const _LoginPage()),
        (_) => false,
      ),
    ),
    onAnalyze: (url) => DownloadFlow.open(
      context,
      mode: FlowMode.quick,
      url: url,
      autoAnalyze: true,
    ),
    onSettings: () => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
    onDownload: () => DownloadFlow.open(context, mode: FlowMode.guided),
    // "تحويل الفيديو والصوت" card → the converter
    onConvert: () => ConvertFlow.open(context),
    // "إنشاء الترجمة بالذكاء الاصطناعي" card → the AI subtitle studio
    onSubtitles: () => StudioFlow.open(context),
    // "عرض الكل" in the recent-activity header
    onViewAll: () => DownloadsScreen.open(context),
    // a row of "النشاط الأخير" and its ⋮ menu
    onActivityTap: (a) => openActivity(context, a),
    onActivityMenu: (a) => showActivityMenu(context, a),
    // "ترقية إلى Premium" in the credits banner
    onUpgrade: () => PlansScreen.open(context),
  );
}

void _goTo(BuildContext context, Widget page) {
  Navigator.of(context).pushReplacement(
    PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}
