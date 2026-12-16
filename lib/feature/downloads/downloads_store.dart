import 'dart:async';

import 'package:flutter/foundation.dart';

import '../download_flow/media_models.dart';
import '../home/recent_activity.dart';
import 'download_item.dart';

/// In-memory downloads manager with a *simulated* progress ticker, so the
/// Downloads screens are alive without a backend.
///
/// To make it real: keep the public API (add / pause / resume / cancel /
/// retry / delete) and replace [_tick] with your actual downloader updates
/// (set `item.progress`, `item.status`, then call `notifyListeners()`).
class DownloadsStore extends ChangeNotifier {
  DownloadsStore() {
    final now = DateTime.now();
    // The three items from the Downloads design.
    _items.addAll([
      DownloadItem(
        id: 'seed-1',
        title: 'رحلة إلى الطبيعة',
        kind: MediaKind.video,
        qualityLabel: '1080p',
        sizeMb: 24.5,
        createdAt: now.subtract(const Duration(minutes: 3)),
        progress: 0.65,
        status: DownloadStatus.downloading,
        isDemo: true,
      ),
      DownloadItem(
        id: 'seed-2',
        title: 'الموسيقى الهادئة',
        kind: MediaKind.audio,
        qualityLabel: '720p',
        sizeMb: 3.8,
        createdAt: now.subtract(const Duration(minutes: 2)),
        status: DownloadStatus.queued,
        isDemo: true,
      ),
      DownloadItem(
        id: 'seed-3',
        title: 'مناظر طبيعية خلابة',
        kind: MediaKind.video,
        qualityLabel: '1080p',
        sizeMb: 31.2,
        createdAt: now.subtract(const Duration(minutes: 1)),
        progress: 0.97,
        status: DownloadStatus.downloading,
        thumb: ThumbStyle.lake,
        isDemo: true,
      ),
    ]);
    _ensureTicker();
  }

  static const _maxParallel = 2;

  final List<DownloadItem> _items = [];
  Timer? _ticker;
  int _counter = 0;

  List<DownloadItem> get items => List.unmodifiable(_items);

  DownloadItem? byId(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// Home "النشاط الأخير": downloads started from the flow (newest first),
  /// then the demo history from the design.
  List<RecentActivity> get recent {
    final fresh = _items.where((e) => !e.isDemo).map(_toRecent);
    return [...fresh, ...demoRecentActivity].take(5).toList();
  }

  // ── actions ──────────────────────────────────────────────────────────────

  void add(DownloadRequest request) {
    _items.insert(
      0,
      DownloadItem(
        id: 'dl-${_counter++}',
        title: request.info.title,
        kind: request.kind,
        qualityLabel: request.quality.label,
        sizeMb: request.quality.sizeMb,
        createdAt: DateTime.now(),
        thumbnailUrl: request.info.thumbnailUrl,
      ),
    );
    _promoteQueued();
    _ensureTicker();
    notifyListeners();
  }

  void pause(String id) {
    final item = byId(id);
    if (item == null || item.status != DownloadStatus.downloading) return;
    item.status = DownloadStatus.paused;
    _promoteQueued();
    notifyListeners();
  }

  /// Start now / resume (also used by the ▶ button of a waiting item).
  void resume(String id) {
    final item = byId(id);
    if (item == null) return;
    if (item.status == DownloadStatus.paused || item.status == DownloadStatus.queued) {
      item.status = DownloadStatus.downloading;
      _ensureTicker();
      notifyListeners();
    }
  }

  void retry(String id) {
    final item = byId(id);
    if (item == null || item.status != DownloadStatus.failed) return;
    item
      ..progress = 0
      ..status = DownloadStatus.queued;
    _promoteQueued();
    _ensureTicker();
    notifyListeners();
  }

  /// Removes the item (cancel for running ones, delete for finished ones).
  /// Returns where it was, so the UI can offer "undo" with [restore].
  (DownloadItem, int)? remove(String id) {
    final index = _items.indexWhere((e) => e.id == id);
    if (index < 0) return null;
    final item = _items.removeAt(index);
    _promoteQueued();
    notifyListeners();
    return (item, index);
  }

  /// Deletes finished downloads: all of them, or only audio (`true`) /
  /// only video (`false`).
  void removeCompleted({bool? audio}) {
    _items.removeWhere(
      (e) => e.status == DownloadStatus.completed && (audio == null || e.isAudio == audio),
    );
    notifyListeners();
  }

  void restore(DownloadItem item, int index) {
    _items.insert(index.clamp(0, _items.length), item);
    _ensureTicker();
    notifyListeners();
  }

  // ── simulation ───────────────────────────────────────────────────────────

  void _ensureTicker() {
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    for (final item in _items) {
      if (item.status != DownloadStatus.downloading) continue;
      item.progress += item.isAudio ? 0.03 : 0.012;
      if (item.progress >= 1) {
        item
          ..progress = 1
          ..status = DownloadStatus.completed
          ..completedAt = DateTime.now();
      }
    }
    _promoteQueued();

    final busy = _items.any(
      (e) => e.status == DownloadStatus.downloading || e.status == DownloadStatus.queued,
    );
    if (!busy) {
      _ticker?.cancel();
      _ticker = null;
    }
    notifyListeners();
  }

  void _promoteQueued() {
    var running = _items.where((e) => e.status == DownloadStatus.downloading).length;
    final queued = _items.where((e) => e.status == DownloadStatus.queued).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    for (final item in queued) {
      if (running >= _maxParallel) break;
      item.status = DownloadStatus.downloading;
      running++;
    }
  }

  RecentActivity _toRecent(DownloadItem e) => RecentActivity(
        title: e.fileName,
        subtitle: switch (e.status) {
          DownloadStatus.completed => 'تم التحميل بنجاح',
          DownloadStatus.failed => 'فشل التحميل',
          DownloadStatus.downloading => 'جاري التنزيل',
          _ => 'تمت الإضافة إلى التنزيلات',
        },
        timeAgo: timeAgoAr(e.createdAt),
        kind: e.isAudio ? ActivityKind.downloadedAudio : ActivityKind.downloadedVideo,
        downloadId: e.id,
      );
}

final downloadsStore = DownloadsStore();
