import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class StorageService {
  static const String _keyUser = 'saved_user_profile';
  static const String _keyBiometricEnabled = 'biometric_enabled';
  static const String _keyRememberEmail = 'remember_email';
  static const String _keyRememberPhone = 'remember_phone';
  static const String _keyRegisteredAccounts = 'local_registered_accounts_v1';
  static const String _keyLanguage = 'preferred_language';
  static const String _keyVoiceLanguage = 'preferred_voice_language';

  static Future<void> saveUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUser, jsonEncode(user.toJson()));
  }

  static Future<UserModel?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_keyUser);
    if (data != null && data.isNotEmpty) {
      try {
        return UserModel.fromJson(jsonDecode(data));
      } catch (_) {}
    }
    return null;
  }

  static Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUser);
  }

  static Future<void> setBiometricEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyBiometricEnabled, enabled);
  }

  static Future<bool> isBiometricEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyBiometricEnabled) ?? false;
  }

  static Future<void> setRememberEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyRememberEmail, email);
  }

  static Future<String?> getRememberEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyRememberEmail);
  }

  static Future<void> setRememberPhone(String phone) async {
    final clean = UserModel.normalizePhone(phone);
    if (clean.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyRememberPhone, clean);
  }

  static Future<String?> getRememberPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyRememberPhone);
  }

  static Future<void> saveLocalAccount(Map<String, dynamic> account) async {
    final email = (account['email'] ?? '').toString().trim().toLowerCase();
    final phone = UserModel.normalizePhone((account['phone'] ?? '').toString());
    if (email.isEmpty && phone.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyRegisteredAccounts);
    Map<String, dynamic> all = {};
    if (raw != null && raw.isNotEmpty) {
      try {
        all = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      } catch (_) {}
    }
    if (phone.length == 10) {
      all['phone:$phone'] = account;
    }
    if (email.isNotEmpty && !email.endsWith('@mobile.thanvibiz.local')) {
      all[email] = account;
    }
    await prefs.setString(_keyRegisteredAccounts, jsonEncode(all));
  }

  static Future<Map<String, dynamic>?> getLocalAccountByPhone(String phone) async {
    final clean = UserModel.normalizePhone(phone);
    if (clean.length != 10) return null;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyRegisteredAccounts);
    if (raw != null && raw.isNotEmpty) {
      try {
        final all = jsonDecode(raw) as Map;
        final item = all['phone:$clean'];
        if (item is Map) {
          return Map<String, dynamic>.from(item);
        }
        // Scan values for matching phone if previously stored under email key
        for (final val in all.values) {
          if (val is Map) {
            final vPhone = UserModel.normalizePhone((val['phone'] ?? '').toString());
            if (vPhone == clean) {
              return Map<String, dynamic>.from(val);
            }
          }
        }
      } catch (_) {}
    }
    return null;
  }

  static Future<Map<String, dynamic>?> getLocalAccount(String email) async {
    final key = email.trim().toLowerCase();
    if (key.isEmpty) return null;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyRegisteredAccounts);
    if (raw != null && raw.isNotEmpty) {
      try {
        final all = jsonDecode(raw) as Map;
        final item = all[key];
        if (item is Map) {
          return Map<String, dynamic>.from(item);
        }
      } catch (_) {}
    }
    return null;
  }

  static Future<void> setLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, lang);
    await prefs.setString(_keyVoiceLanguage, lang);
  }

  static Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLanguage) ?? prefs.getString(_keyVoiceLanguage) ?? 'en';
  }

  static Future<void> setUserCustomLogo(int userId, String logoData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_custom_logo_v2_$userId', logoData);
  }

  static Future<String?> getUserCustomLogo(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    final val = prefs.getString('user_custom_logo_v2_$userId');
    return (val != null && val.trim().isNotEmpty) ? val.trim() : null;
  }

  static Future<void> clearUserCustomLogo(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_custom_logo_v2_$userId');
  }
}
