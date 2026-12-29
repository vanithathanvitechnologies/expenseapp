import 'package:shared_preferences/shared_preferences.dart';

class ApiConfig {
  static const String _defaultBaseUrl = 'https://thanvibiz.app/expense/backend_api';
  static String baseUrl = _defaultBaseUrl;

  static const String _keyBaseUrl = 'custom_base_url';

  static Future<void> loadConfig() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_keyBaseUrl)?.trim();
      if (saved == null ||
          saved.isEmpty ||
          saved.contains('ttbilling.in/expenseapp/backend_api')) {
        baseUrl = _defaultBaseUrl;
        if (saved != null && saved.contains('ttbilling.in/expenseapp/backend_api')) {
          await prefs.setString(_keyBaseUrl, _defaultBaseUrl);
        }
      } else {
        baseUrl = saved;
      }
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
}
