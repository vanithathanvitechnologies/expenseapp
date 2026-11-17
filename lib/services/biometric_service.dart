import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> isDeviceSupported() async {
    try {
      final isSupported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      return isSupported || canCheck;
    } catch (_) {
      return false;
    }
  }

  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (_) {
      return [];
    }
  }

  Future<bool> hasFaceOrFingerprint() async {
    final list = await getAvailableBiometrics();
    return list.contains(BiometricType.face) ||
        list.contains(BiometricType.fingerprint) ||
        list.contains(BiometricType.strong) ||
        list.contains(BiometricType.weak);
  }

  Future<bool> authenticate({String reason = 'Please authenticate to access Expense Tracker'}) async {
    try {
      final isSupported = await isDeviceSupported();
      if (!isSupported) {
        return true;
      }

      return await _auth.authenticate(
        localizedReason: reason,
      );
    } on PlatformException catch (_) {
      return false;
    } catch (_) {
      return false;
    }
  }
}
