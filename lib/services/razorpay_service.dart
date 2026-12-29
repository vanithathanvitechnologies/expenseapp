import 'razorpay_service_mobile.dart'
    if (dart.library.js_interop) 'razorpay_service_web.dart';

class RazorpayPaymentResult {
  final bool success;
  final bool cancelled;
  final String? paymentId;
  final String? orderId;
  final String? signature;
  final String? errorMessage;

  const RazorpayPaymentResult({
    required this.success,
    this.cancelled = false,
    this.paymentId,
    this.orderId,
    this.signature,
    this.errorMessage,
  });
}

class RazorpayCheckoutService {
  final RazorpayPlatformCheckout _platform = RazorpayPlatformCheckout();

  Future<RazorpayPaymentResult> openCheckout({
    required String keyId,
    required int amountPaise,
    required String merchantName,
    required String description,
    required String customerName,
    required String customerEmail,
    required String customerPhone,
    String? orderId,
  }) {
    return _platform.openCheckout(
      keyId: keyId,
      amountPaise: amountPaise,
      merchantName: merchantName,
      description: description,
      customerName: customerName,
      customerEmail: customerEmail,
      customerPhone: customerPhone,
      orderId: orderId,
    );
  }

  void dispose() {
    _platform.dispose();
  }
}
