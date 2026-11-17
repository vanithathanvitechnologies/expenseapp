import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/biometric_service.dart';
import '../services/storage_service.dart';
import '../api/api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _api = ApiService();
  final BiometricService _biometricService = BiometricService();

  UserModel? _currentUser;
  UserModel? _expiredOrPendingUser;
  String? _currentUserLogo;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isPlanExpired = false;
  bool _isPaymentPending = false;
  bool _isBiometricAvailable = false;
  bool _biometricEnabled = true;

  UserModel? get currentUser => _currentUser;
  UserModel? get expiredOrPendingUser => _expiredOrPendingUser;
  String? get currentUserLogo => _currentUserLogo;
  bool get hasCustomLogo => _currentUserLogo != null && _currentUserLogo!.isNotEmpty;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isPlanExpired => _isPlanExpired;
  bool get isPaymentPending => _isPaymentPending;
  bool get isBiometricAvailable => _isBiometricAvailable;
  bool get biometricEnabled => _biometricEnabled;

  AuthProvider() {
    _initAuth();
  }

  Future<void> setCustomLogo(String logoData) async {
    final uid = _currentUser?.id ?? 1;
    _currentUserLogo = logoData.trim();
    await StorageService.setUserCustomLogo(uid, _currentUserLogo!);
    notifyListeners();
  }

  Future<void> resetCustomLogo() async {
    final uid = _currentUser?.id ?? 1;
    _currentUserLogo = null;
    await StorageService.clearUserCustomLogo(uid);
    notifyListeners();
  }

  void clearPlanExpiredAlert() {
    _isPlanExpired = false;
    _isPaymentPending = false;
    notifyListeners();
  }

  Future<Map<String, String>> getThanvibizUpiConfig() {
    return _api.getThanvibizUpiConfig();
  }

  Future<bool> submitUpiPayment({
    required String email,
    required int planMonths,
    required double amount,
    required String upiApp,
    required String utrNumber,
    required String senderInfo,
  }) async {
    _isLoading = true;
    notifyListeners();

    final res = await _api.submitUpiRenewalPayment(
      email: email,
      planMonths: planMonths,
      amount: amount,
      upiApp: upiApp,
      utrNumber: utrNumber,
      senderInfo: senderInfo,
    );

    _isLoading = false;
    if (res.success) {
      _expiredOrPendingUser = res.data;
      _isPaymentPending = true;
      _isPlanExpired = false;
      _errorMessage = res.message;
      notifyListeners();
      return true;
    } else {
      _errorMessage = res.message;
      notifyListeners();
      return false;
    }
  }

  Future<void> _initAuth() async {
    _isBiometricAvailable = await _biometricService.isDeviceSupported();
    _biometricEnabled = await StorageService.isBiometricEnabled();
    final savedUser = await StorageService.getUser();

    if (savedUser != null) {
      if (savedUser.isPaymentPending) {
        _currentUser = null;
        _expiredOrPendingUser = savedUser;
        _isPaymentPending = true;
        _isPlanExpired = false;
        _errorMessage = 'Your UPI payment is awaiting Admin confirmation.';
        await StorageService.clearUser();
        notifyListeners();
        return;
      }
      if (savedUser.isSubscriptionExpired) {
        _currentUser = null;
        _expiredOrPendingUser = savedUser;
        _isPlanExpired = true;
        _isPaymentPending = false;
        _errorMessage = 'Your ₹100/month subscription plan has completed! Pay via Thanvibiz UPI to renew.';
        await StorageService.clearUser();
        notifyListeners();
        return;
      }

      _currentUser = savedUser;
      _currentUserLogo = await StorageService.getUserCustomLogo(savedUser.id);
      notifyListeners();

      // Verify live subscription status with backend
      final checkRes = await _api.checkSubscriptionStatus(
        userId: savedUser.id,
        email: savedUser.email,
      );
      if (!checkRes.success &&
          (checkRes.errorCode == 'PLAN_EXPIRED' || checkRes.errorCode == 'PAYMENT_PENDING')) {
        _currentUser = null;
        _expiredOrPendingUser = checkRes.data ?? savedUser;
        _isPaymentPending = checkRes.errorCode == 'PAYMENT_PENDING';
        _isPlanExpired = checkRes.errorCode == 'PLAN_EXPIRED';
        _errorMessage = checkRes.message;
        await StorageService.clearUser();
        notifyListeners();
      } else if (checkRes.success && checkRes.data != null) {
        _currentUser = checkRes.data;
        await StorageService.saveUser(_currentUser!);
        notifyListeners();
      }
    } else {
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    _isPlanExpired = false;
    _isPaymentPending = false;
    notifyListeners();

    final res = await _api.login(email, password);
    _isLoading = false;

    if (res.success && res.data != null) {
      _currentUser = res.data;
      _currentUserLogo = await StorageService.getUserCustomLogo(_currentUser!.id);
      _expiredOrPendingUser = null;
      _isPlanExpired = false;
      _isPaymentPending = false;
      await StorageService.saveUser(_currentUser!);
      await StorageService.setRememberEmail(email);
      notifyListeners();
      return true;
    } else {
      _errorMessage = res.message;
      _expiredOrPendingUser = res.data;
      _isPlanExpired = res.errorCode == 'PLAN_EXPIRED';
      _isPaymentPending = res.errorCode == 'PAYMENT_PENDING';
      notifyListeners();
      return false;
    }
  }

  Future<bool> authenticateWithBiometrics({String? email}) async {
    _isLoading = true;
    _errorMessage = null;
    _isPlanExpired = false;
    _isPaymentPending = false;
    notifyListeners();

    try {
      final authenticated = await _biometricService.authenticate(
        reason: 'Scan your Fingerprint or Face to unlock Expense Tracker',
      );

      if (!authenticated) {
        _isLoading = false;
        _errorMessage = 'Biometric verification cancelled or failed';
        notifyListeners();
        return false;
      }

      final rememberEmail = email ?? await StorageService.getRememberEmail() ?? 'demo@expense.com';
      final res = await _api.biometricLogin(rememberEmail, 'biometric_token_user_1');

      _isLoading = false;
      if (res.success && res.data != null) {
        _currentUser = res.data;
        _currentUserLogo = await StorageService.getUserCustomLogo(_currentUser!.id);
        _expiredOrPendingUser = null;
        _isPlanExpired = false;
        _isPaymentPending = false;
        await StorageService.saveUser(_currentUser!);
        notifyListeners();
        return true;
      } else {
        _errorMessage = res.message;
        _expiredOrPendingUser = res.data;
        _isPlanExpired = res.errorCode == 'PLAN_EXPIRED';
        _isPaymentPending = res.errorCode == 'PAYMENT_PENDING';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Biometric error: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> toggleBiometric(bool enable) async {
    _biometricEnabled = enable;
    await StorageService.setBiometricEnabled(enable);
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(biometricEnabled: enable);
      await StorageService.saveUser(_currentUser!);
    }
    notifyListeners();
  }

  Future<void> logout() async {
    _currentUser = null;
    await StorageService.clearUser();
    notifyListeners();
  }
}
