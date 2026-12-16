import 'package:flutter/material.dart';

/// Colors sampled from the "Mavora Light and Dark Splash Screens" design.
abstract final class AppColors {
  // ── Light ──────────────────────────────────────────────
  static const lightBg = Color(0xFFF4F8FE);
  static const lightBlobTop = Color(0xFFE0EDFB); // top-left circle
  static const lightBlobBack = Color(0xFFE3EEFC); // bottom-right wave (back)
  static const lightBlobFront = Color(0xFFD5E6FA); // bottom-right wave (front)

  // ── Dark ───────────────────────────────────────────────
  static const darkBg = Color(0xFF101A2C);
  static const darkBlobTop = Color(0xFF16243B);
  static const darkBlobBack = Color(0xFF172640);
  static const darkBlobFront = Color(0xFF1A2A46);

  // ── Spinner ────────────────────────────────────────────
  static const spinner = Color(0xFF3FA9F5);
}
