import 'package:flutter/material.dart';

import '../downloads/downloads_screen.dart';
import '../downloads/downloads_store.dart';
import 'analysis_success_screen.dart';
import 'link_analysis_screen.dart';
import 'media_models.dart';
import 'media_selection_screen.dart';
import 'quality_selection_screen.dart';

/// How the user entered the flow.
///
///  • [quick]  — Home "تحليل" button:  link → تم تحليل الرابط بنجاح → تحميل الفيديو
///  • [guided] — Home "تحميل الوسائط" card:  link → اختيار الوسائط → جودة الفيديو → متابعة
enum FlowMode { quick, guided }

/// All navigation of the download flow lives here, so you can re-wire it in
/// one place.
abstract final class DownloadFlow {
  /// Opens the link screen. With [autoAnalyze] the analysis starts at once
  /// (used when the link was typed in the Home bar).
  static Future<void> open(
    BuildContext context, {
    FlowMode mode = FlowMode.quick,
    String? url,
    bool autoAnalyze = false,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LinkAnalysisScreen(
          mode: mode,
          initialUrl: url,
          autoAnalyze: autoAnalyze,
        ),
      ),
    );
  }

  /// Link analysed → next screen depends on how the flow was started.
  static void onAnalyzed(BuildContext context, MediaInfo info, FlowMode mode) {
    _push(
      context,
      mode == FlowMode.quick
          ? AnalysisSuccessScreen(info: info)
          : MediaSelectionScreen(info: info),
    );
  }

  /// "اختيار الوسائط" → "متابعة"
  static void toQualitySelection(BuildContext context, MediaInfo info, MediaKind kind) =>
      _push(context, QualitySelectionScreen(info: info, kind: kind));

  /// Last step of both flows: queue the download and go back Home.
  static void startDownload(BuildContext context, DownloadRequest request) {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    downloadsStore.add(request);

    navigator.popUntil((route) => route.isFirst);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF16304F),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              'تمت إضافة التحميل (${request.quality.label}) إلى التنزيلات',
              style: const TextStyle(color: Colors.white),
            ),
          ),
          action: SnackBarAction(
            label: 'عرض',
            textColor: const Color(0xFF4DB8FF),
            onPressed: () => navigator.push(
              MaterialPageRoute<void>(builder: (_) => const DownloadsScreen()),
            ),
          ),
        ),
      );
  }

  /// Returns a clean https URL, or null when [raw] is not a usable link.
  static String? normalizeUrl(String raw) {
    var text = raw.trim();
    if (text.isEmpty) return null;
    if (!text.contains('://')) text = 'https://$text';

    final uri = Uri.tryParse(text);
    if (uri == null) return null;
    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
    if (!uri.host.contains('.')) return null;
    return uri.toString();
  }

  static void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}
