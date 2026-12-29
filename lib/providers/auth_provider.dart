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
  String? _rememberedEmail;
  String? _rememberedPhone;
  bool _hasPreviouslyUsedApp = false;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isPlanExpired = false;
  bool _isPaymentPending = false;
  bool _isBiometricAvailable = false;
  bool _biometricEnabled = true;

  UserModel? get currentUser => _currentUser;
  UserModel? get expiredOrPendingUser => _expiredOrPendingUser;
  String? get currentUserLogo => _currentUserLogo;
  String? get rememberedEmail => _rememberedEmail;
  String? get rememberedPhone => _rememberedPhone;
  bool get hasPreviouslyUsedApp => _hasPreviouslyUsedApp;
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

  Future<bool> isEmailAlreadyRegistered(String email) {
    return _api.isEmailAlreadyRegistered(email);
  }

  Future<String?> resolveRazorpayKeyId() {
    return _api.resolveRazorpayKeyId();
  }

  Future<Map<String, dynamic>?> createRazorpayOrder({
    required String email,
    required String purpose,
  }) {
    return _api.createRazorpayOrder(email: email, purpose: purpose);
  }

  Future<bool> verifyRazorpayPayment({
    required String orderId,
    required String paymentId,
    required String signature,
    required String email,
  }) {
    return _api.verifyRazorpayPayment(
      orderId: orderId,
      paymentId: paymentId,
      signature: signature,
      email: email,
    );
  }

  Future<bool> registerAndPay({
    required String name,
    required String email,
    required String phone,
    required String password,
    String? businessName,
    int planMonths = 1,
    double amount = UserModel.monthlyPlanPrice,
    required String upiApp,
    required String utrNumber,
    required String senderInfo,
    bool enableBiometrics = true,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _isPlanExpired = false;
    _isPaymentPending = false;
    notifyListeners();

    final res = await _api.registerWithPayment(
      name: name,
      email: email,
      phone: phone,
      password: password,
      businessName: businessName,
      planMonths: planMonths,
      amount: amount,
      upiApp: upiApp,
      utrNumber: utrNumber,
      senderInfo: senderInfo,
    );

    _isLoading = false;
    if (res.success && res.data != null) {
      _currentUser = res.data!.copyWith(biometricEnabled: enableBiometrics);
      _currentUserLogo = await StorageService.getUserCustomLogo(_currentUser!.id);
      _expiredOrPendingUser = null;
      _isPlanExpired = false;
      _isPaymentPending = false;
      _rememberedEmail = email.trim();
      _hasPreviouslyUsedApp = true;
      _biometricEnabled = enableBiometrics;
      await StorageService.setBiometricEnabled(enableBiometrics);
      await StorageService.saveUser(_currentUser!);
      await StorageService.setRememberEmail(email.trim());
      notifyListeners();
      return true;
    } else {
      _errorMessage = res.message;
      notifyListeners();
      return false;
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> sendMobileOtp(String phone) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final res = await _api.sendMobileOtp(phone);
    _isLoading = false;
    if (!res.success) {
      _errorMessage = res.message;
    }
    notifyListeners();
    return res;
  }

  /// Verifies 6-digit OTP for both first-time 3-Day Free Trial registration
  /// and existing mobile number login. Returns:
  /// - `'NEW_TRIAL_USER'` or `'EXISTING_USER'` on success
  /// - `'PLAN_EXPIRED'` if trial/subscription ended
  /// - `null` on failure
  Future<String?> verifyMobileOtpAndEnter({
    required String phone,
    required String otp,
    String? otpToken,
    int? expiresAt,
    String? expectedLocalOtp,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _isPlanExpired = false;
    _isPaymentPending = false;
    notifyListeners();

    final res = await _api.verifyMobileOtp(
      phone: phone,
      otp: otp,
      otpToken: otpToken,
      expiresAt: expiresAt,
      expectedLocalOtp: expectedLocalOtp,
    );
    _isLoading = false;

    final cleanPhone = UserModel.normalizePhone(phone);
    if (res.success && res.data != null) {
      _currentUser = res.data;
      _currentUserLogo = await StorageService.getUserCustomLogo(_currentUser!.id);
      _expiredOrPendingUser = null;
      _isPlanExpired = false;
      _isPaymentPending = false;
      _rememberedPhone = cleanPhone;
      if (_currentUser!.hasValidEmail) {
        _rememberedEmail = _currentUser!.email;
        await StorageService.setRememberEmail(_currentUser!.email);
      }
      _hasPreviouslyUsedApp = true;
      await StorageService.setRememberPhone(cleanPhone);
      await StorageService.saveUser(_currentUser!);
      notifyListeners();
      return res.errorCode ?? 'EXISTING_USER';
    } else {
      _errorMessage = res.message;
      _expiredOrPendingUser = res.data;
      _isPlanExpired = res.errorCode == 'PLAN_EXPIRED';
      _isPaymentPending = res.errorCode == 'PAYMENT_PENDING';
      if (cleanPhone.length == 10 && (_isPlanExpired || _isPaymentPending)) {
        _rememberedPhone = cleanPhone;
        _hasPreviouslyUsedApp = true;
        await StorageService.setRememberPhone(cleanPhone);
      }
      notifyListeners();
      return _isPlanExpired ? 'PLAN_EXPIRED' : null;
    }
  }

  /// Updates customer basic profile details (Full Name, Email, Business Name)
  /// either inside the app during the 3-day free trial or right before payment.
  Future<bool> updateProfileDetails({
    required String name,
    required String email,
    String? businessName,
  }) async {
    final targetUser = _currentUser ?? _expiredOrPendingUser;
    if (targetUser == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final res = await _api.updateUserProfile(
      currentUser: targetUser,
      name: name,
      email: email,
      businessName: businessName,
    );

    _isLoading = false;
    if (res.success && res.data != null) {
      if (_currentUser != null) {
        _currentUser = res.data;
        await StorageService.saveUser(_currentUser!);
      } else {
        _expiredOrPendingUser = res.data;
      }
      if (res.data!.hasValidEmail) {
        _rememberedEmail = res.data!.email;
        await StorageService.setRememberEmail(res.data!.email);
      }
      notifyListeners();
      return true;
    } else {
      _errorMessage = res.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> upgradePlan({
    required String email,
    required int planMonths,
    required double amount,
    required String upiApp,
    required String utrNumber,
    required String senderInfo,
    String? name,
    String? phone,
    String? businessName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final res = await _api.upgradeSubscription(
      email: email,
      planMonths: planMonths,
      amount: amount,
      upiApp: upiApp,
      utrNumber: utrNumber,
      senderInfo: senderInfo,
      name: name,
      phone: phone,
      businessName: businessName,
      fallbackUser: _currentUser ?? _expiredOrPendingUser,
    );

    _isLoading = false;
    if (res.success && res.data != null) {
      _currentUser = res.data;
      _currentUserLogo = await StorageService.getUserCustomLogo(_currentUser!.id);
      _expiredOrPendingUser = null;
      _isPlanExpired = false;
      _isPaymentPending = false;
      if (_currentUser!.hasValidEmail) {
        _rememberedEmail = _currentUser!.email;
        await StorageService.setRememberEmail(_currentUser!.email);
      }
      if (_currentUser!.hasValidPhone) {
        _rememberedPhone = UserModel.normalizePhone(_currentUser!.phone!);
        await StorageService.setRememberPhone(_rememberedPhone!);
      }
      _hasPreviouslyUsedApp = true;
      await StorageService.saveUser(_currentUser!);
      notifyListeners();
      return true;
    } else {
      _errorMessage = res.message;
      notifyListeners();
      return false;
    }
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
    _rememberedEmail = await StorageService.getRememberEmail();
    _rememberedPhone = await StorageService.getRememberPhone();
    _hasPreviouslyUsedApp =
        (_rememberedPhone != null && _rememberedPhone!.trim().isNotEmpty) ||
            (_rememberedEmail != null && _rememberedEmail!.trim().isNotEmpty);
    final savedUser = await StorageService.getUser();

    if (savedUser != null) {
      _hasPreviouslyUsedApp = true;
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
        _errorMessage = savedUser.isTrial
            ? 'Your 3-day free trial has ended! Complete your profile & subscribe (₹200/mo) to continue.'
            : 'Your monthly subscription plan has ended! Renew to continue.';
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
        phone: savedUser.phone,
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
      _rememberedEmail = email.trim();
      _hasPreviouslyUsedApp = true;
      await StorageService.saveUser(_currentUser!);
      await StorageService.setRememberEmail(email.trim());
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

      final rememberPhone = await StorageService.getRememberPhone();
      final rememberEmail = email ?? await StorageService.getRememberEmail() ?? '';
      final hasPhone = rememberPhone != null && rememberPhone.trim().isNotEmpty;
      final hasEmail = rememberEmail.trim().isNotEmpty;
      if (!hasPhone && !hasEmail) {
        _isLoading = false;
        _errorMessage = 'Please log in once with your mobile number or email to use Biometric Unlock.';
        notifyListeners();
        return false;
      }

      final savedUser = await StorageService.getUser();
      final bioToken = savedUser?.biometricToken ?? '';
      final res = await _api.biometricLogin(
        rememberEmail,
        bioToken,
        phone: rememberPhone,
      );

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
