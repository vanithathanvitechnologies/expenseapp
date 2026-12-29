/// Central Razorpay & Single Monthly Plan Configuration (No GST required on Razorpay Individual account).
///
/// How to activate live/test Razorpay Checkout:
/// 1. Sign up at https://razorpay.com -> choose "Not Registered / Individual" (PAN + Aadhaar + Bank Account; NO GST required).
/// 2. Dashboard -> Account & Settings -> API Keys -> Generate Key.
/// 3. Paste your Key ID below AND paste both Key ID + Key Secret in `backend_api/razorpay.php`.
class PaymentConfig {
  static const double monthlyPlanPrice = 200.0;
  static const int monthlyPlanPaise = 20000; // ₹200 in paise
  static const int monthlyPlanMonths = 1;
  static String get amountLabel => monthlyPlanPrice.toStringAsFixed(0);
  static String get planName => 'Monthly Plan (₹$amountLabel/mo)';
  static const String merchantName = 'Thanvibiz Expense Tracker';

  /// Razorpay Live Key ID (public key only — Key Secret is kept strictly on backend_api/razorpay.php).
  static const String defaultRazorpayKeyId = 'rzp_live_U7VsRk9E2mMGBh';

  static bool isValidKeyId(String? key) {
    if (key == null) return false;
    final trimmed = key.trim();
    return trimmed.startsWith('rzp_') && !trimmed.contains('REPLACE') && trimmed.length >= 12;
  }
}
