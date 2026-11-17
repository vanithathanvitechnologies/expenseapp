class UserModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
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
    this.biometricToken,
    this.biometricEnabled = false,
    this.currencySymbol = '₹',
    this.planName = 'Monthly Plan (₹100/mo)',
    this.planAmount = 100.0,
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

  static int resolveUserId(String email, [int? rawId]) {
    final norm = email.trim().toLowerCase();
    if (norm.isEmpty || norm == 'demo@expense.com') return 1;
    int hash = 0;
    for (int i = 0; i < norm.length; i++) {
      hash = ((hash * 31) + norm.codeUnitAt(i)) & 0x3FFFFFFF;
    }
    return (hash % 900000) + 1000;
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final activeRaw = json['is_active'];
    final isActive = activeRaw == null
        ? true
        : (activeRaw == 1 || activeRaw == true || activeRaw == '1');
    final emailStr = (json['email'] ?? '').toString();
    final rawId = int.tryParse(json['id']?.toString() ?? '');

    return UserModel(
      id: resolveUserId(emailStr, rawId),
      name: json['name'] ?? 'User',
      email: emailStr,
      phone: json['phone'],
      biometricToken: json['biometric_token'],
      biometricEnabled: json['biometric_enabled'] == 1 ||
          json['biometric_enabled'] == true ||
          json['biometric_enabled'] == '1',
      currencySymbol: json['currency_symbol'] ?? '₹',
      planName: json['plan_name'] ?? 'Monthly Plan (₹100/mo)',
      planAmount: double.tryParse((json['plan_amount'] ?? '100').toString()) ?? 100.0,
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
