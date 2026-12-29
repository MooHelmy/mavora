import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'core/account_store.dart';
import 'core/app_colors.dart';
import 'core/app_prefs.dart';
import 'core/app_router.dart';
import 'core/app_theme.dart';
import 'core/service_config.dart';
import 'feature/convert/conversions_store.dart';
import 'feature/downloads/downloads_store.dart';
import 'feature/notifications/notifications_screen.dart';
import 'feature/studio/studio_store.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppPrefs.init();
  serviceConfig.load();

  var firebaseReady = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseReady = true;
  } catch (e) {
    debugPrint('Firebase skipped on this platform: $e');
  }

  await accountStore.load(enableFirebase: firebaseReady);
  await Future.wait([
    downloadsStore.load(),
    conversionsStore.load(),
    studioStore.load(),
    notificationsStore.load(),
  ]);
  runApp(const MavoraApp());
}

class MavoraApp extends StatefulWidget {
  const MavoraApp({super.key});

  @override
  State<MavoraApp> createState() => _MavoraAppState();
}

class _MavoraAppState extends State<MavoraApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && accountStore.isLoggedIn) {
      accountStore.lockApp();
    } else if (state == AppLifecycleState.resumed &&
        accountStore.isLoggedIn &&
        !accountStore.isUnlocked) {
      appRouter.go('/lock');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeMode,
      builder: (context, mode, _) => MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Mavora',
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
        routerConfig: appRouter,
      ),
    );
  }
}
