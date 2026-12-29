import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mavora/core/account_store.dart';
import 'package:mavora/core/app_prefs.dart';
import 'package:mavora/feature/auth/app_lock_screen.dart';
import 'package:mavora/feature/auth/forgot_password_screen.dart';
import 'package:mavora/feature/auth/login_screen.dart';
import 'package:mavora/feature/auth/signup_screen.dart';
import 'package:mavora/feature/convert/convert_flow.dart';
import 'package:mavora/feature/convert/convert_home_screen.dart';
import 'package:mavora/feature/download_flow/download_flow.dart';
import 'package:mavora/feature/download_flow/settings_screen.dart';
import 'package:mavora/feature/downloads/downloads_screen.dart';
import 'package:mavora/feature/home/activity_actions.dart';
import 'package:mavora/feature/home/home_screen.dart';
import 'package:mavora/feature/library/library_screen.dart';
import 'package:mavora/feature/onboarding/onboarding_screen.dart';
import 'package:mavora/feature/profile/plans_screen.dart';
import 'package:mavora/feature/profile/profile_screen.dart';
import 'package:mavora/feature/splash/splash_screen.dart';
import 'package:mavora/feature/studio/studio_flow.dart';
import 'package:mavora/feature/studio/studio_home_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      pageBuilder: (context, state) => _fadePage(state, const _SplashPage()),
    ),
    GoRoute(
      path: '/onboarding',
      pageBuilder: (context, state) =>
          _fadePage(state, const _OnboardingPage()),
    ),
    GoRoute(
      path: '/login',
      pageBuilder: (context, state) => _fadePage(state, const _LoginPage()),
    ),
    GoRoute(
      path: '/signup',
      pageBuilder: (context, state) => _fadePage(state, const _SignUpPage()),
    ),
    GoRoute(
      path: '/forgot-password',
      pageBuilder: (context, state) =>
          _fadePage(state, const _ForgotPasswordPage()),
    ),
    GoRoute(
      path: '/lock',
      pageBuilder: (context, state) => _fadePage(state, const _LockPage()),
    ),
    GoRoute(path: '/home', builder: (context, state) => const _HomePage()),
    GoRoute(
      path: '/profile',
      builder: (context, state) => ProfileScreen(
        onLogout: () {
          accountStore.logout();
          context.go('/login');
        },
      ),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/downloads',
      builder: (context, state) => const DownloadsScreen(),
    ),
    GoRoute(path: '/plans', builder: (context, state) => const PlansScreen()),
    GoRoute(
      path: '/convert',
      builder: (context, state) => const ConvertHomeScreen(),
    ),
    GoRoute(
      path: '/studio',
      builder: (context, state) => const StudioHomeScreen(),
    ),
    GoRoute(
      path: '/library',
      builder: (context, state) => const LibraryScreen(),
    ),
  ],
  errorBuilder: (context, state) =>
      const Scaffold(body: Center(child: Text('الصفحة غير موجودة'))),
);

CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
    );

class _SplashPage extends StatelessWidget {
  const _SplashPage();

  @override
  Widget build(BuildContext context) => SplashScreen(
    onFinished: () {
      if (accountStore.isLoggedIn) {
        context.go(accountStore.isUnlocked ? '/home' : '/lock');
      } else if (AppPrefs.onboardingSeen) {
        context.go('/login');
      } else {
        context.go('/onboarding');
      }
    },
  );
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage();

  @override
  Widget build(BuildContext context) => OnboardingScreen(
    onFinished: () {
      AppPrefs.onboardingSeen = true;
      context.go('/login');
    },
  );
}

class _LoginPage extends StatelessWidget {
  const _LoginPage();

  @override
  Widget build(BuildContext context) => LoginScreen(
    onLoggedIn: () => context.go('/home'),
    onSignUp: () => context.go('/signup'),
    onForgotPassword: () => context.go('/forgot-password'),
  );
}

class _ForgotPasswordPage extends StatelessWidget {
  const _ForgotPasswordPage();

  @override
  Widget build(BuildContext context) =>
      ForgotPasswordScreen(onBack: () => context.go('/login'));
}

class _SignUpPage extends StatelessWidget {
  const _SignUpPage();

  @override
  Widget build(BuildContext context) => SignUpScreen(
    onSignedUp: () => context.go('/home'),
    onLogin: () => context.go('/login'),
  );
}

class _LockPage extends StatelessWidget {
  const _LockPage();

  @override
  Widget build(BuildContext context) => AppLockScreen(
    onUnlocked: () => context.go('/home'),
    onSwitchAccount: () => context.go('/login'),
  );
}

class _HomePage extends StatelessWidget {
  const _HomePage();

  @override
  Widget build(BuildContext context) => HomeScreen(
    onProfile: () => context.push('/profile'),
    onAnalyze: (url) => DownloadFlow.open(
      context,
      mode: FlowMode.quick,
      url: url,
      autoAnalyze: true,
    ),
    onSettings: () => context.push('/settings'),
    onDownload: () => DownloadFlow.open(context, mode: FlowMode.guided),
    onConvert: () => ConvertFlow.open(context),
    onSubtitles: () => StudioFlow.open(context),
    onViewAll: () => context.push('/downloads'),
    onActivityTap: (activity) => openActivity(context, activity),
    onActivityMenu: (activity) => showActivityMenu(context, activity),
    onUpgrade: () => context.push('/plans'),
  );
}
