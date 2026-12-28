import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Bottom-bar navigation shared by every tab screen:
/// 0 الرئيسية · 1 التنزيلات · 2 التحويل · 3 استوديو AI · 4 مكتبتي
abstract final class TabNavigator {
  static void go(BuildContext context, int index, {required int current}) {
    if (index == current) return;

    final location = switch (index) {
      0 => '/home',
      1 => '/downloads',
      2 => '/convert',
      3 => '/studio',
      4 => '/library',
      _ => '/home',
    };
    context.go(location);
  }
}
