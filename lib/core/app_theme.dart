import 'package:flutter/material.dart';

/// The app-wide theme mode. Changed from الإعدادات → المظهر; `MavoraApp`
/// listens to it. Saved by [AppPrefs] (see app_prefs.dart).
final ValueNotifier<ThemeMode> appThemeMode = ValueNotifier<ThemeMode>(ThemeMode.dark);

/// الإعدادات → الإشعارات. Saved by [AppPrefs].
final ValueNotifier<bool> appNotifications = ValueNotifier<bool>(true);

/// Path of the user's profile photo (null = the drawn avatar). Set from
/// الملف الشخصي → الكاميرا; saved by [AppPrefs].
final ValueNotifier<String?> appAvatarPath = ValueNotifier<String?>(null);
