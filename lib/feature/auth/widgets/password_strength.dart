import 'package:flutter/material.dart';

import '../../../core/auth_style.dart';

/// 0 = empty, 1 = weak, 2 = medium, 3 = good, 4 = strong
int passwordStrength(String p) {
  if (p.isEmpty) return 0;
  var score = 0;
  if (p.length >= 8) score++;
  if (RegExp(r'[A-Z]').hasMatch(p)) score++;
  if (RegExp(r'\d').hasMatch(p)) score++;
  if (RegExp(r'[^A-Za-z0-9]').hasMatch(p)) score++;
  return score < 1 ? 1 : score;
}

/// Four segments with labels. As in the design (RTL): the right-most segment
/// is "قوية" and the left-most is "ضعيفة". Only the current level is lit.
class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({super.key, required this.level});

  final int level;

  static const _levels = <(int, String, Color)>[
    (4, 'قوية', Au.strong),
    (3, 'جيدة', Au.good),
    (2, 'متوسطة', Au.medium),
    (1, 'ضعيفة', Au.weak),
  ];

  @override
  Widget build(BuildContext context) {
    Au.sync(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _levels.length; i++) ...[
          if (i > 0) const SizedBox(width: 11),
          Expanded(
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  height: 4,
                  decoration: BoxDecoration(
                    color: level == _levels[i].$1 ? _levels[i].$3 : Au.idleBar,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _levels[i].$2,
                  style: level == _levels[i].$1
                      ? Au.mutedText(
                          13.5,
                          weight: FontWeight.w500,
                        ).copyWith(color: _levels[i].$3)
                      : Au.mutedText(13.5, weight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
