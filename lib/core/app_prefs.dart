import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_theme.dart';

/// Saves the user's settings on the device and restores them at launch.
///
/// Call [init] once before `runApp`. After that every change of
/// [appThemeMode], [appNotifications] and [appAvatarPath] is written to disk
/// automatically.
abstract final class AppPrefs {
  static const _kTheme = 'theme_mode';
  static const _kNotifications = 'notifications_enabled';
  static const _kAvatar = 'avatar_path';

  static SharedPreferences? _prefs;

  /// A saved on/off preference (or [fallback] when nothing was saved yet).
  static bool getBool(String key, bool fallback) => _prefs?.getBool(key) ?? fallback;

  static void setBool(String key, bool value) => _prefs?.setBool(key, value);

  static Future<void> init() async {
    try {
      final prefs = _prefs = await SharedPreferences.getInstance();

      appThemeMode.value = switch (prefs.getString(_kTheme)) {
        'light' => ThemeMode.light,
        'system' => ThemeMode.system,
        _ => ThemeMode.dark, // the default of the app
      };
      appNotifications.value = prefs.getBool(_kNotifications) ?? true;

      // the photo may have been deleted by the system / the user
      final avatar = prefs.getString(_kAvatar);
      appAvatarPath.value = (avatar != null && File(avatar).existsSync()) ? avatar : null;

      appThemeMode.addListener(
        () => prefs.setString(_kTheme, switch (appThemeMode.value) {
          ThemeMode.light => 'light',
          ThemeMode.system => 'system',
          ThemeMode.dark => 'dark',
        }),
      );
      appNotifications.addListener(
        () => prefs.setBool(_kNotifications, appNotifications.value),
      );
      appAvatarPath.addListener(() {
        final path = appAvatarPath.value;
        if (path == null) {
          prefs.remove(_kAvatar);
        } else {
          prefs.setString(_kAvatar, path);
        }
      });
    } catch (_) {
      // Storage is unavailable: the app still works, settings just won't persist.
    }
  }
}
