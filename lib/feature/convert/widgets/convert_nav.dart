import 'package:flutter/material.dart';

import '../../shell/app_bottom_nav.dart';
import '../../shell/tab_navigator.dart';
import '../convert_flow.dart';

/// Bottom navigation of every converter screen ("التحويل" is the active tab).
class ConvertNav extends StatelessWidget {
  const ConvertNav({super.key});

  @override
  Widget build(BuildContext context) {
    // Tapping "التحويل" while inside the converter goes back to its first screen;
    // every other tab uses the shared navigation.
    return AppBottomNav(
      currentIndex: 2,
      onTap: (i) {
        if (i == 2) {
          ConvertFlow.backToHome(context);
        } else {
          TabNavigator.go(context, i, current: 2);
        }
      },
    );
  }
}
