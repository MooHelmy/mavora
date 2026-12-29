import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:permission_handler/permission_handler.dart';

import 'convert_models.dart';

/// Thrown by a picker when the app has no access to the device files.
class MediaPermissionDenied implements Exception {
  const MediaPermissionDenied();
}

/// Lets the user choose a file to convert or translate.
abstract class MediaPickerService {
  const MediaPickerService();

  /// Returns null when the user cancels.
  Future<PickedMedia?> pick(PickKind kind);

  /// Opens system settings if storage permission was denied.
  Future<void> openSystemSettings();
}

/// Production file picker backed by `file_picker`.
class RealMediaPickerService extends MediaPickerService {
  const RealMediaPickerService();

  static const _videoExts = {'mp4', 'mov', 'mkv', 'webm', 'avi', 'm4v'};
  static const _audioExts = {'mp3', 'wav', 'm4a', 'aac', 'flac', 'ogg', 'opus'};

  @override
  Future<PickedMedia?> pick(PickKind kind) async {
    try {
      final FileType type;
      List<String>? allowed;
      switch (kind) {
        case PickKind.video:
          type = FileType.video;
        case PickKind.audio:
          type = FileType.audio;
        case PickKind.any:
          type = FileType.custom;
          allowed = [..._videoExts, ..._audioExts];
      }

      final f = await FilePicker.pickFile(
        type: type,
        allowedExtensions: allowed,
      );
      if (f == null) return null;
      final ext = (f.extension ?? f.name.split('.').last).toLowerCase();
      final isVideo = kind == PickKind.video
          ? true
          : kind == PickKind.audio
              ? false
              : _videoExts.contains(ext);

      var bytes = await f.length() ?? 0;
      if (bytes <= 0 && f.path != null) {
        final file = File(f.path!);
        if (file.existsSync()) {
          bytes = file.lengthSync();
        }
      }

      return PickedMedia(
        name: f.name,
        sizeMb: (bytes / (1024 * 1024)).clamp(0.1, 10000.0),
        isVideo: isVideo,
        path: f.path,
      );
    } on PlatformException catch (e) {
      final code = e.code.toLowerCase();
      if (code.contains('permission') || code.contains('denied')) {
        throw const MediaPermissionDenied();
      }
      rethrow;
    }
  }

  @override
  Future<void> openSystemSettings() async {
    try {
      await openAppSettings();
    } catch (_) {}
  }
}

/// Demo picker kept for widget tests or previews.
class FakeMediaPickerService extends MediaPickerService {
  const FakeMediaPickerService({this.denyPermission = false});

  final bool denyPermission;

  @override
  Future<PickedMedia?> pick(PickKind kind) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (denyPermission) throw const MediaPermissionDenied();

    if (kind == PickKind.audio) {
      return const PickedMedia(name: 'audio_sample.mp3', sizeMb: 5.2, isVideo: false);
    }
    return const PickedMedia(name: 'video_sample.mp4', sizeMb: 24.8, isVideo: true);
  }

  @override
  Future<void> openSystemSettings() async {}
}
