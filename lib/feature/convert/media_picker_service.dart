import 'convert_models.dart';

/// Thrown by a picker when the app has no access to the device files.
class MediaPermissionDenied implements Exception {
  const MediaPermissionDenied();
}

/// Lets the user choose a file to convert. Replace [FakeMediaPickerService]
/// with a real implementation, for example with the `file_picker` package:
///
/// ```dart
/// final result = await FilePicker.platform.pickFiles(
///   type: kind == PickKind.video ? FileType.video
///       : kind == PickKind.audio ? FileType.audio : FileType.media,
/// );
/// final file = result?.files.single;
/// if (file == null) return null;                       // user cancelled
/// return PickedMedia(
///   name: file.name,
///   sizeMb: file.size / (1024 * 1024),
///   isVideo: kind != PickKind.audio,
///   path: file.path,
/// );
/// ```
/// …and throw [MediaPermissionDenied] when the storage permission is refused.
abstract class MediaPickerService {
  const MediaPickerService();

  /// Returns null when the user cancels.
  Future<PickedMedia?> pick(PickKind kind);

  /// "فتح إعدادات النظام" (e.g. `openAppSettings()` from `permission_handler`).
  Future<void> openSystemSettings();
}

/// Demo picker: returns a sample file after a short delay.
class FakeMediaPickerService extends MediaPickerService {
  const FakeMediaPickerService({this.denyPermission = false});

  /// Set to `true` to preview the "تم رفض إذن الوصول" card.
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
