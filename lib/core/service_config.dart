import 'package:flutter/foundation.dart';

import 'app_prefs.dart';

/// Persisted configuration for optional external AI & media extraction backends
/// plus download behavior preferences.
class ServiceConfig extends ChangeNotifier {
  static const _kAiApiKey = 'cfg_ai_api_key';
  static const _kAiBaseUrl = 'cfg_ai_base_url';
  static const _kMediaBackendUrl = 'cfg_media_backend_url';
  static const _kWifiOnly = 'cfg_wifi_only';
  static const _kDefaultQuality = 'cfg_default_quality';

  static const defaultAiBaseUrl = 'https://api.openai.com/v1';

  String _aiApiKey = '';
  String _aiBaseUrl = defaultAiBaseUrl;
  String _mediaBackendUrl = '';
  bool _wifiOnly = false;
  String _defaultQuality = '1080p';

  String get aiApiKey => _aiApiKey;
  String get aiBaseUrl => _aiBaseUrl;
  String get mediaBackendUrl => _mediaBackendUrl;
  bool get wifiOnly => _wifiOnly;
  String get defaultQuality => _defaultQuality;

  bool get hasAiKey => _aiApiKey.trim().isNotEmpty;
  bool get hasMediaBackend => _mediaBackendUrl.trim().isNotEmpty;

  void load() {
    _aiApiKey = AppPrefs.getString(_kAiApiKey) ?? '';
    final base = AppPrefs.getString(_kAiBaseUrl)?.trim();
    _aiBaseUrl = (base == null || base.isEmpty) ? defaultAiBaseUrl : base;
    _mediaBackendUrl = AppPrefs.getString(_kMediaBackendUrl) ?? '';
    _wifiOnly = AppPrefs.getBool(_kWifiOnly, false);
    _defaultQuality = AppPrefs.getString(_kDefaultQuality) ?? '1080p';
    notifyListeners();
  }

  void updateAi({required String apiKey, required String baseUrl}) {
    _aiApiKey = apiKey.trim();
    _aiBaseUrl = baseUrl.trim().isEmpty ? defaultAiBaseUrl : baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    AppPrefs.setString(_kAiApiKey, _aiApiKey);
    AppPrefs.setString(_kAiBaseUrl, _aiBaseUrl);
    notifyListeners();
  }

  void updateMediaBackend(String url) {
    _mediaBackendUrl = url.trim().replaceAll(RegExp(r'/+$'), '');
    AppPrefs.setString(_kMediaBackendUrl, _mediaBackendUrl);
    notifyListeners();
  }

  void setWifiOnly(bool value) {
    _wifiOnly = value;
    AppPrefs.setBool(_kWifiOnly, value);
    notifyListeners();
  }

  void setDefaultQuality(String quality) {
    _defaultQuality = quality;
    AppPrefs.setString(_kDefaultQuality, quality);
    notifyListeners();
  }
}

final serviceConfig = ServiceConfig();
