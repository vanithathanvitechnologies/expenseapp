import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class StorageService {
  static const String _keyUser = 'saved_user_profile';
  static const String _keyBiometricEnabled = 'biometric_enabled';
  static const String _keyRememberEmail = 'remember_email';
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
