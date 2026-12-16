import 'package:flutter/material.dart';

import '../download_flow/flow_palette.dart';
import '../home/home_style.dart';
import 'tab_navigator.dart';

/// The app-wide bottom navigation (light + dark):
/// الرئيسية · التنزيلات · التحويل · استوديو AI · مكتبتي  (right → left).
///
/// Used by Home, Downloads and every converter screen. By default a tap runs
/// [TabNavigator.go]; pass [onTap] only if a screen needs something special.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    this.onTap,
  });

  /// Height of the bar (without the margin below it).
  static const height = 66.0;

  final int currentIndex;
  final ValueChanged<int>? onTap;

  static const _items = <(IconData, String)>[
    (Icons.home_outlined, 'الرئيسية'),
    (Icons.file_download_outlined, 'التنزيلات'),
    (Icons.swap_horiz_rounded, 'التحويل'),
    (Icons.star_border_rounded, 'استوديو AI'),
    (Icons.folder_open_outlined, 'مكتبتي'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);

    return Container(
      height: height,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: p.isDark ? const Color(0xFF0E1A30) : Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: p.isDark ? const Color(0xFF1D2B47) : const Color(0xFFDDE7F6),
          width: 1.2,
        ),
        boxShadow: [
          if (!p.isDark)
            BoxShadow(color: p.shadow, blurRadius: 18, offset: const Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          for (var i = 0; i < _items.length; i++)
            Expanded(
              child: _NavItem(
                icon: _items[i].$1,
                label: _items[i].$2,
                active: i == currentIndex,
                onTap: () => onTap != null
                    ? onTap!(i)
                    : TabNavigator.go(context, i, current: currentIndex),
              ),
            ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = FlowPalette.of(context);
    final color = active
        ? p.accent
        : (p.isDark ? const Color(0xFFC8D2E8) : const Color(0xFF1B2B57));

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: active
              ? (p.isDark ? const Color(0xFF1A3354) : const Color(0xFFD6E8FB))
              : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 25),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              style: Hm.ar(
                12,
                weight: active ? FontWeight.w600 : FontWeight.w500,
                color: color,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
