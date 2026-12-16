import 'package:flutter/material.dart';

import 'studio_file_screen.dart';
import 'studio_home_screen.dart';
import 'studio_language_screens.dart';
import 'studio_models.dart';
import 'studio_processing_screen.dart';
import 'studio_store.dart';
import 'subtitle_editor_screen.dart';
import 'subtitle_export_screen.dart';

/// All navigation of the AI subtitle studio:
///
/// StudioHome → File → SourceLanguage → TargetLanguage → Processing
///   → Editor ("حفظ التغييرات") → Export ("تصدير") → StudioHome
abstract final class StudioFlow {
  static const homeRouteName = 'studio-home';

  static Route<void> homeRoute() => MaterialPageRoute<void>(
        settings: const RouteSettings(name: homeRouteName),
        builder: (_) => const StudioHomeScreen(),
      );

  /// Opens the studio (Home card, bottom-nav "استوديو AI").
  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(homeRoute());

  static void toFilePicker(BuildContext context) => _push(context, const StudioFileScreen());

  static void toSourceLanguage(BuildContext context, StudioDraft draft) =>
      _push(context, StudioSourceLanguageScreen(draft: draft));

  static void toTargetLanguage(BuildContext context, StudioDraft draft) =>
      _push(context, StudioTargetLanguageScreen(draft: draft));

  /// "متابعة" on the last step: start the job and show its progress.
  static void startProcessing(BuildContext context, StudioDraft draft) {
    studioStore.startJob(draft);
    _push(context, const StudioProcessingScreen());
  }

  /// Processing finished → replace the progress screen with the editor.
  static void toEditorReplacing(BuildContext context, StudioProject project) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => SubtitleEditorScreen(project: project)),
    );
  }

  /// A recent project tapped on the studio home.
  static void openProject(BuildContext context, StudioProject project) =>
      _push(context, SubtitleEditorScreen(project: project));

  static void toExport(BuildContext context, StudioProject project) =>
      _push(context, SubtitleExportScreen(project: project));

  static void backToHome(BuildContext context) {
    Navigator.of(context).popUntil(
      (route) => route.settings.name == homeRouteName || route.isFirst,
    );
  }

  static void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}
