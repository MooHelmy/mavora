import 'package:flutter/material.dart';

/// Colors for the download-flow screens. They exist in a light and a dark
/// version (both are in the design) and follow the app theme.
class FlowPalette {
  const FlowPalette._({
    required this.isDark,
    required this.bgTop,
    required this.bgBottom,
    required this.card,
    required this.cardBorder,
    required this.selectedFill,
    required this.selectedBorder,
    required this.text,
    required this.textSecondary,
    required this.accent,
    required this.circleFill,
    required this.circleBorder,
    required this.icon,
    required this.infoFill,
    required this.infoBorder,
    required this.radioIdle,
    required this.divider,
    required this.waveBack,
    required this.waveFront,
    required this.softFill,
    required this.shadow,
  });

  static FlowPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;

  final bool isDark;
  final Color bgTop;
  final Color bgBottom;
  final Color card;
  final Color cardBorder;
  final Color selectedFill;
  final Color selectedBorder;
  final Color text;
  final Color textSecondary;
  final Color accent;
  final Color circleFill;
  final Color circleBorder;
  final Color icon;
  final Color infoFill;
  final Color infoBorder;
  final Color radioIdle;
  final Color divider;
  final Color waveBack;
  final Color waveFront;
  final Color softFill;
  final Color shadow;

  static const dark = FlowPalette._(
    isDark: true,
    bgTop: Color(0xFF081120),
    bgBottom: Color(0xFF0A1530),
    card: Color(0xFF141E31),
    cardBorder: Color(0xFF26344E),
    selectedFill: Color(0xFF15304F),
    selectedBorder: Color(0xFF55C2FF),
    text: Colors.white,
    textSecondary: Color(0xFFB4BED2),
    accent: Color(0xFF2FA0FF),
    circleFill: Color(0xFF111D35),
    circleBorder: Color(0xFF2A3C5C),
    icon: Colors.white,
    infoFill: Color(0xFF111B2F),
    infoBorder: Color(0xFF2A3A57),
    radioIdle: Color(0xFF8C98B3),
    divider: Color(0xFF1D2A42),
    waveBack: Color(0xFF0E2A5C),
    waveFront: Color(0xFF123A7A),
    softFill: Color(0xFF141E31),
    shadow: Color(0x00000000),
  );

  static const light = FlowPalette._(
    isDark: false,
    bgTop: Color(0xFFF7FAFF),
    bgBottom: Color(0xFFEEF5FF),
    card: Colors.white,
    cardBorder: Color(0xFFE0E8F5),
    selectedFill: Color(0xFFD8EBFF),
    selectedBorder: Color(0xFF63B6FF),
    text: Color(0xFF0E1D45),
    textSecondary: Color(0xFF3E4E6D),
    accent: Color(0xFF1E88FF),
    circleFill: Colors.white,
    circleBorder: Color(0xFFD9E3F3),
    icon: Color(0xFF1A2B57),
    infoFill: Color(0xFFE8F2FF),
    infoBorder: Color(0xFFD3E4FA),
    radioIdle: Color(0xFFA9B4CC),
    divider: Color(0xFFDCE6F5),
    waveBack: Color(0xFFDCEBFB),
    waveFront: Color(0xFFC7DFFA),
    softFill: Color(0xFFE2EFFF),
    shadow: Color(0x14102A5C),
  );
}
