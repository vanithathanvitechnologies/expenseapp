import 'package:shared_preferences/shared_preferences.dart';

class ApiConfig {
  static const String _defaultBaseUrl = 'https://ttbilling.in/expenseapp/backend_api';
  static String baseUrl = _defaultBaseUrl;
  static bool enableFallbackMockIfServerOffline = false; // Directly use live MySQL backend!

  static const String _keyBaseUrl = 'custom_base_url';
  static const String _keyUseMock = 'use_mock_fallback';

  static Future<void> loadConfig() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      baseUrl = prefs.getString(_keyBaseUrl) ?? _defaultBaseUrl;
      enableFallbackMockIfServerOffline = prefs.getBool(_keyUseMock) ?? false;
      if (baseUrl.endsWith('/')) {
        baseUrl = baseUrl.substring(0, baseUrl.length - 1);
      }
    } catch (_) {
      baseUrl = _defaultBaseUrl;
    }
  }

  static Future<void> setBaseUrl(String newUrl) async {
    baseUrl = newUrl.trim();
    if (baseUrl.endsWith('/')) {
      baseUrl = baseUrl.substring(0, baseUrl.length - 1);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBaseUrl, baseUrl);
  }

  static Future<void> setMockFallback(bool enable) async {
    enableFallbackMockIfServerOffline = enable;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyUseMock, enable);
  }
}
