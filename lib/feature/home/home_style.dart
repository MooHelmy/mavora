import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colors + text styles for the home screen (dark design).
abstract final class Hm {
  static const surface = Color(0xFF0D1830);
  static const surfaceBorder = Color(0xFF1B2C4D);
  static const blue = Color(0xFF2E9BFF);
  static const sky = Color(0xFF4DB8FF);
  static const muted = Color(0xFF98A4BE);
  static const dim = Color(0xFF7D89A6);
  static const gold = Color(0xFFF5C542);
  static const navy = Color(0xFF06122B);
  static const success = Color(0xFF26C28A);
  static const purple = Color(0xFF7C5CFF);

  static TextStyle ar(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = Colors.white,
    double? height,
  }) =>
      GoogleFonts.ibmPlexSansArabic(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
      );

  static TextStyle latin(
    double size, {
    FontWeight weight = FontWeight.w700,
    Color color = Colors.white,
    double? height,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
      );
}
