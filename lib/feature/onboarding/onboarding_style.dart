import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colors + text styles for the onboarding design (dark and light themes).
///
/// Every `build` that reads the theme dependent values starts with
/// `Ob.sync(context)` (it also makes the widget rebuild when the theme changes).
abstract final class Ob {
  static bool _dark = true;

  static bool get dark => _dark;

  static void sync(BuildContext context) {
    _dark = Theme.of(context).brightness == Brightness.dark;
  }

  // ── theme dependent ─────────────────────────────────────────────────────
  static Color get bg => _dark ? const Color(0xFF0A1322) : const Color(0xFFF4F8FE);
  static Color get bgTop => _dark ? const Color(0xFF0B1424) : const Color(0xFFFAFCFF);

  /// soft shapes in the background
  static Color get circle => _dark ? const Color(0xFF101C31) : const Color(0xFFE0EDFB);
  static Color get dotIdle => _dark ? const Color(0xFF26324B) : const Color(0xFFC9D6EA);
  static Color get body => _dark ? const Color(0xFFA9B4C8) : const Color(0xFF55657F);
  static Color get skipText => _dark ? const Color(0xFFA5B0C4) : const Color(0xFF5E6D8C);
  static Color get ink => _dark ? Colors.white : const Color(0xFF0B1A33);

  // ── same in both themes ─────────────────────────────────────────────────
  static const sky = Color(0xFF4DB8FF); // buttons / active dot / arrows
  static const skyDeep = Color(0xFF2B7BFF);
  static const navy = Color(0xFF0B1A33); // text on the sky button
  static const purple = Color(0xFF8B7CF6);

  static TextStyle title(double size) => GoogleFonts.ibmPlexSansArabic(
        fontSize: size,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: ink,
      );

  static TextStyle bodyText(double size) => GoogleFonts.ibmPlexSansArabic(
        fontSize: size,
        height: 1.7,
        color: body,
      );

  static TextStyle button(double size) => GoogleFonts.ibmPlexSansArabic(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: navy,
      );

  static TextStyle skip(double size) => GoogleFonts.ibmPlexSansArabic(
        fontSize: size,
        fontWeight: FontWeight.w500,
        color: skipText,
      );

  /// Latin text used inside the illustrations (AI, EN, MP4, MP3...).
  /// The illustrations have their own dark cards, so the default is white.
  static TextStyle latin(
    double size, {
    FontWeight weight = FontWeight.w700,
    Color color = Colors.white,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: 1.1,
      );
}
