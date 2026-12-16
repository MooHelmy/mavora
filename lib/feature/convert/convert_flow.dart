import 'package:flutter/material.dart';

import 'conversion_settings_screen.dart';
import 'conversion_success_screen.dart';
import 'conversions_store.dart';
import 'convert_home_screen.dart';
import 'convert_models.dart';
import 'converting_screen.dart';
import 'format_selection_screen.dart';
import 'media_picker_screen.dart';

/// All navigation of the converter lives here:
///
/// ConvertHome → MediaPicker → FormatSelection → ConversionSettings
///   → Converting → ConversionSuccess  ("تحويل ملف آخر" → ConvertHome)
abstract final class ConvertFlow {
  static const homeRouteName = 'convert-home';

  static Route<void> homeRoute() => MaterialPageRoute<void>(
        settings: const RouteSettings(name: homeRouteName),
        builder: (_) => const ConvertHomeScreen(),
      );

  /// Opens the converter (Home card, bottom-nav "التحويل").
  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(homeRoute());

  static void toPicker(BuildContext context, ConvertPreset preset) =>
      _push(context, MediaPickerScreen(preset: preset));

  static void toFormat(BuildContext context, PickedMedia file, ConvertPreset preset) =>
      _push(context, FormatSelectionScreen(file: file, preset: preset));

  static void toSettings(BuildContext context, PickedMedia file, OutputFormat format) =>
      _push(context, ConversionSettingsScreen(file: file, format: format));

  /// "بدء التحويل": queue the job and show its progress.
  static void startConversion(
    BuildContext context,
    PickedMedia file,
    ConversionSettings settings,
  ) {
    final job = conversionsStore.start(file, settings);
    _push(context, ConvertingScreen(jobId: job.id));
  }

  /// Finished → replace the progress screen with the success screen.
  static void toSuccess(BuildContext context, String jobId) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => ConversionSuccessScreen(jobId: jobId)),
    );
  }

  /// A recent conversion tapped on the converter home.
  static void openResult(BuildContext context, String jobId) =>
      _push(context, ConversionSuccessScreen(jobId: jobId));

  /// "تحويل ملف آخر" → back to the converter home.
  static void backToHome(BuildContext context) {
    Navigator.of(context).popUntil(
      (route) => route.settings.name == homeRouteName || route.isFirst,
    );
  }

  static void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}
