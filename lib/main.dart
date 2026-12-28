import 'package:flutter/material.dart';

import 'core/app_colors.dart';
import 'core/app_prefs.dart';
import 'core/app_router.dart';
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
      builder: (context, mode, _) => MaterialApp.router(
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
        routerConfig: appRouter,
      ),
    );
  }
}
