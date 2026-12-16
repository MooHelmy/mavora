import 'package:flutter/material.dart';

import '../convert/convert_flow.dart';
import '../downloads/downloads_screen.dart';
import '../library/library_screen.dart';
import '../studio/studio_flow.dart';

/// Bottom-bar navigation shared by every tab screen:
/// 0 الرئيسية · 1 التنزيلات · 2 التحويل · 3 استوديو AI · 4 مكتبتي
abstract final class TabNavigator {
  static void go(BuildContext context, int index, {required int current}) {
    if (index == current) return;

    final navigator = Navigator.of(context);
    navigator.popUntil((route) => route.isFirst);

    switch (index) {
      case 0:
        break;
      case 1:
        navigator.push(MaterialPageRoute<void>(builder: (_) => const DownloadsScreen()));
      case 2:
        navigator.push(ConvertFlow.homeRoute());
      case 3:
        navigator.push(StudioFlow.homeRoute());
      case 4:
        navigator.push(MaterialPageRoute<void>(builder: (_) => const LibraryScreen()));
    }
  }
}
