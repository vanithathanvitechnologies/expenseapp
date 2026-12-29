import '../api/payment_config.dart';

class UserModel {
  static const double monthlyPlanPrice = PaymentConfig.monthlyPlanPrice;
  static const int freeTrialDays = 3;

  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? businessName;
  final String? biometricToken;
  final bool biometricEnabled;
  final String currencySymbol;
  final String planName;
  final double planAmount;
  final int planMonths;
  final String? subscriptionStart;
  final String? subscriptionEnd;
  final bool isActive;
  final String paymentStatus; // 'NONE', 'PENDING_VERIFICATION', 'VERIFIED', 'REJECTED'
  final String? paymentDate;
  final double? paymentAmount;
  final int? paymentMonths;
  final String? paymentUtr;
  final String? paymentApp;
  final String? paymentSender;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.businessName,
    this.biometricToken,
    this.biometricEnabled = false,
    this.currencySymbol = '₹',
    this.planName = '1 Month Plan (₹200/mo)',
    this.planAmount = monthlyPlanPrice,
    this.planMonths = 1,
    this.subscriptionStart,
    this.subscriptionEnd,
    this.isActive = true,
    this.paymentStatus = 'NONE',
    this.paymentDate,
    this.paymentAmount,
    this.paymentMonths,
    this.paymentUtr,
    this.paymentApp,
    this.paymentSender,
  });

  bool get isPaymentPending => paymentStatus == 'PENDING_VERIFICATION';
  bool get isTrial =>
      paymentStatus == 'TRIAL' || planName.toLowerCase().contains('trial');

  bool get isSubscriptionExpired {
    if (isPaymentPending) return true;
    if (!isActive) return true;
    if (subscriptionEnd == null || subscriptionEnd!.trim().isEmpty) return false;
    final end = DateTime.tryParse(subscriptionEnd!.trim());
    if (end == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final endDay = DateTime(end.year, end.month, end.day);
    return today.isAfter(endDay);
  }

  int get daysRemaining {
    if (subscriptionEnd == null || subscriptionEnd!.trim().isEmpty) return 30;
    final end = DateTime.tryParse(subscriptionEnd!.trim());
    if (end == null) return 30;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final endDay = DateTime(end.year, end.month, end.day);
    return endDay.difference(today).inDays;
  }

  bool get isExpiringSoon =>
      !isSubscriptionExpired && (isTrial || daysRemaining <= 5);

  /// Normalizes any Indian mobile input (with +91, 0, spaces, dashes) to 10 digits.
  static String normalizePhone(String raw) {
    var digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 12 && digits.startsWith('91')) {
      digits = digits.substring(2);
    } else if (digits.length == 11 && digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    return digits;
  }

  /// Strict validation for real 10-digit Indian mobile numbers.
  static String? validateIndianMobile(String? raw, {bool isTa = false}) {
    final digits = normalizePhone(raw ?? '');
    if (digits.isEmpty) {
      return isTa
          ? 'உங்கள் மொபைல் எண்ணை உள்ளிடவும்'
          : 'Please enter your mobile number';
    }
    if (digits.length != 10) {
      return isTa
          ? 'சரியான 10 இலக்க மொபைல் எண்ணை உள்ளிடவும்'
          : 'Mobile number must be exactly 10 digits';
    }
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(digits)) {
      return isTa
          ? 'இந்திய மொபைல் எண் 6, 7, 8 அல்லது 9-ல் தொடங்க வேண்டும்'
          : 'Enter a valid Indian mobile number starting with 6, 7, 8, or 9';
    }
    // Reject obvious fake/dummy repeated digit patterns (e.g. 9999999999, 6666666666)
    if (RegExp(r'^(\d)\1{9}$').hasMatch(digits) ||
        digits == '6789012345' ||
        digits == '9876543219') {
      return isTa
          ? 'தயவுசெய்து உண்மையான மொபைல் எண்ணை உள்ளிடவும்'
          : 'Please enter a valid, real mobile number';
    }
    return null;
  }

  bool get hasValidName {
    final n = name.trim();
    if (n.length < 2) return false;
    final lower = n.toLowerCase();
    if (lower == 'user' || lower == 'customer' || lower.startsWith('user ')) {
      return false;
    }
    if (RegExp(r'^\d+$').hasMatch(n)) return false;
    return true;
  }

  bool get hasValidEmail {
    final e = email.trim();
    if (e.isEmpty) return false;
    if (e.toLowerCase().endsWith('@mobile.thanvibiz.local')) return false;
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e);
  }

  bool get hasValidPhone =>
      phone != null && validateIndianMobile(phone) == null;

  bool get isProfileComplete => hasValidName && hasValidEmail && hasValidPhone;

  List<String> missingProfileFields(bool isTa) {
    final missing = <String>[];
    if (!hasValidName) missing.add(isTa ? 'முழு பெயர்' : 'Full Name');
    if (!hasValidEmail) missing.add(isTa ? 'மின்னஞ்சல் முகவரி' : 'Email Address');
    if (!hasValidPhone) missing.add(isTa ? 'மொபைல் எண்' : 'Mobile Number');
    return missing;
  }

  static int resolveUserId(String email, [int? rawId]) {
    final norm = email.trim().toLowerCase();
    if (norm.isEmpty) return rawId ?? 1;
    int hash = 0;
    for (int i = 0; i < norm.length; i++) {
      hash = ((hash * 31) + norm.codeUnitAt(i)) & 0x3FFFFFFF;
    }
    return (hash % 900000) + 1000;
  }

  static int resolveUserIdForAccount({
    String? phone,
    String? email,
    int? rawId,
  }) {
    final normEmail = (email ?? '').trim().toLowerCase();
    final cleanPhone = normalizePhone(phone ?? '');
    if (cleanPhone.length == 10 && RegExp(r'^[6-9]\d{9}$').hasMatch(cleanPhone)) {
      return resolveUserId('phone:$cleanPhone', rawId);
    }
    return resolveUserId(normEmail, rawId);
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final activeRaw = json['is_active'];
    final isActive = activeRaw == null
        ? true
        : (activeRaw == 1 || activeRaw == true || activeRaw == '1');
    final emailStr = (json['email'] ?? '').toString();
    final phoneStr = json['phone']?.toString();
    final rawId = int.tryParse(json['id']?.toString() ?? '');

    return UserModel(
      id: resolveUserIdForAccount(
        phone: phoneStr,
        email: emailStr,
        rawId: rawId,
      ),
      name: json['name'] ?? 'User',
      email: emailStr,
      phone: phoneStr,
      businessName: json['business_name']?.toString(),
      biometricToken: json['biometric_token']?.toString(),
      biometricEnabled: json['biometric_enabled'] == 1 ||
          json['biometric_enabled'] == true ||
          json['biometric_enabled'] == '1',
      currencySymbol: json['currency_symbol'] ?? '₹',
      planName: json['plan_name'] ?? '1 Month Plan (₹200/mo)',
      planAmount: double.tryParse((json['plan_amount'] ?? '200').toString()) ?? monthlyPlanPrice,
      planMonths: int.tryParse((json['plan_months'] ?? '1').toString()) ?? 1,
      subscriptionStart: json['subscription_start']?.toString(),
      subscriptionEnd: json['subscription_end']?.toString(),
      isActive: isActive,
      paymentStatus: (json['payment_status'] ?? 'NONE').toString(),
      paymentDate: json['payment_date']?.toString(),
      paymentAmount: json['payment_amount'] != null
          ? double.tryParse(json['payment_amount'].toString())
          : null,
      paymentMonths: json['payment_months'] != null
          ? int.tryParse(json['payment_months'].toString())
          : null,
      paymentUtr: json['payment_utr']?.toString(),
      paymentApp: json['payment_app']?.toString(),
      paymentSender: json['payment_sender']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'business_name': businessName,
      'biometric_token': biometricToken,
      'biometric_enabled': biometricEnabled ? 1 : 0,
      'currency_symbol': currencySymbol,
      'plan_name': planName,
      'plan_amount': planAmount,
      'plan_months': planMonths,
      'subscription_start': subscriptionStart,
      'subscription_end': subscriptionEnd,
      'is_active': isActive ? 1 : 0,
      'payment_status': paymentStatus,
      'payment_date': paymentDate,
      'payment_amount': paymentAmount,
      'payment_months': paymentMonths,
      'payment_utr': paymentUtr,
      'payment_app': paymentApp,
      'payment_sender': paymentSender,
    };
  }

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? phone,
    String? businessName,
    String? biometricToken,
    bool? biometricEnabled,
    String? currencySymbol,
    String? planName,
    double? planAmount,
    int? planMonths,
    String? subscriptionStart,
    String? subscriptionEnd,
    bool? isActive,
    String? paymentStatus,
    String? paymentDate,
    double? paymentAmount,
    int? paymentMonths,
    String? paymentUtr,
    String? paymentApp,
    String? paymentSender,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      businessName: businessName ?? this.businessName,
      biometricToken: biometricToken ?? this.biometricToken,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      planName: planName ?? this.planName,
      planAmount: planAmount ?? this.planAmount,
      planMonths: planMonths ?? this.planMonths,
      subscriptionStart: subscriptionStart ?? this.subscriptionStart,
      subscriptionEnd: subscriptionEnd ?? this.subscriptionEnd,
      isActive: isActive ?? this.isActive,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentDate: paymentDate ?? this.paymentDate,
      paymentAmount: paymentAmount ?? this.paymentAmount,
      paymentMonths: paymentMonths ?? this.paymentMonths,
      paymentUtr: paymentUtr ?? this.paymentUtr,
      paymentApp: paymentApp ?? this.paymentApp,
      paymentSender: paymentSender ?? this.paymentSender,
    );
  }
}
