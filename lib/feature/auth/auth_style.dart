import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colors + text styles for the auth screens (login / sign-up / forgot
/// password). They follow the app theme (light / dark).
///
/// Every `build` that reads these values starts with `Au.sync(context)`: it
/// reads the current brightness (and makes the widget rebuild when the theme
/// changes), so the getters below return the right palette.
abstract final class Au {
  static bool _dark = true;

  static bool get dark => _dark;

  static void sync(BuildContext context) {
    _dark = Theme.of(context).brightness == Brightness.dark;
  }

  // ── theme dependent ─────────────────────────────────────────────────────
  static Color get bg => _dark ? const Color(0xFF050E20) : const Color(0xFFF4F8FE);
  static Color get field => _dark ? const Color(0xFF0E182B) : Colors.white;
  static Color get fieldBorder =>
      _dark ? const Color(0xFF1F2D47) : const Color(0xFFD3DFF0);
  static Color get hint => _dark ? const Color(0xFF7683A0) : const Color(0xFF8A97B2);
  static Color get muted => _dark ? const Color(0xFF8C98B3) : const Color(0xFF5E6D8C);
  static Color get idleBar => _dark ? const Color(0xFF2B3548) : const Color(0xFFD6E0F0);
  static Color get link => _dark ? const Color(0xFF28A8F8) : const Color(0xFF1B7FE0);

  /// Main text / icon color (white on dark, navy on light).
  static Color get ink => _dark ? Colors.white : const Color(0xFF06122B);

  // ── same in both themes ─────────────────────────────────────────────────
  static const navy = Color(0xFF06122B); // text on the blue button
  static const error = Color(0xFFFF6B75);

  // password strength colors (strong = the blue from the design)
  static const strong = Color(0xFF2AA9FF);
  static const good = Color(0xFF38D39F);
  static const medium = Color(0xFFFFB547);
  static const weak = Color(0xFFFF6B75);

  static TextStyle title() => GoogleFonts.ibmPlexSansArabic(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: ink,
      );

  static TextStyle subtitle(double size) => GoogleFonts.ibmPlexSansArabic(
        fontSize: size,
        height: 1.3,
        color: muted,
      );

  static TextStyle label() => GoogleFonts.ibmPlexSansArabic(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: ink,
      );

  static TextStyle input() => GoogleFonts.ibmPlexSansArabic(fontSize: 17, color: ink);

  static TextStyle inputHint() => GoogleFonts.ibmPlexSansArabic(fontSize: 17, color: hint);

  static TextStyle inputLatin() => GoogleFonts.inter(fontSize: 17, color: ink);

  static TextStyle inputHintLatin() => GoogleFonts.inter(fontSize: 17, color: hint);

  static TextStyle button() => GoogleFonts.ibmPlexSansArabic(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: navy,
      );

  static TextStyle linkText(double size, {FontWeight weight = FontWeight.w600}) =>
      GoogleFonts.ibmPlexSansArabic(
        fontSize: size,
        fontWeight: weight,
        color: link,
      );

  static TextStyle mutedText(double size, {FontWeight weight = FontWeight.w400}) =>
      GoogleFonts.ibmPlexSansArabic(
        fontSize: size,
        fontWeight: weight,
        color: muted,
      );

  static TextStyle errorText() =>
      GoogleFonts.ibmPlexSansArabic(fontSize: 12.5, color: error, height: 1.2);
}
