import 'dart:async';
import 'dart:io' show Platform;
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'razorpay_service.dart';

class RazorpayPlatformCheckout {
  Razorpay? _razorpay;
  Completer<RazorpayPaymentResult>? _completer;
  String? _activeOrderId;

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
    if (!Platform.isAndroid && !Platform.isIOS) {
      return Future.value(
        const RazorpayPaymentResult(
          success: false,
          errorMessage: 'Razorpay native checkout is supported on Android, iOS, and Web.',
        ),
      );
    }

    _razorpay?.clear();
    _razorpay = Razorpay();
    _activeOrderId = orderId;
    final completer = Completer<RazorpayPaymentResult>();
    _completer = completer;

    _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleSuccess);
    _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, _handleError);
    _razorpay!.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);

    final options = <String, dynamic>{
      'key': keyId,
      'amount': amountPaise,
      'currency': 'INR',
      'name': merchantName,
      'description': description,
      'timeout': 300,
      if (orderId != null && orderId.isNotEmpty) 'order_id': orderId,
      'prefill': {
        'name': customerName,
        'contact': customerPhone,
        'email': customerEmail,
      },
      'theme': {
        'color': '#6C5CE7',
      },
    };

    try {
      _razorpay!.open(options);
    } catch (e) {
      _completeOnce(
        RazorpayPaymentResult(
          success: false,
          errorMessage: 'Failed to launch Razorpay Checkout: $e',
        ),
      );
    }

    return completer.future;
  }

  void _handleSuccess(PaymentSuccessResponse response) {
    _completeOnce(
      RazorpayPaymentResult(
        success: response.paymentId != null && response.paymentId!.isNotEmpty,
        paymentId: response.paymentId,
        orderId: response.orderId ?? _activeOrderId,
        signature: response.signature,
      ),
    );
  }

  void _handleError(PaymentFailureResponse response) {
    final cancelled = response.code == Razorpay.PAYMENT_CANCELLED;
    _completeOnce(
      RazorpayPaymentResult(
        success: false,
        cancelled: cancelled,
        errorMessage: cancelled
            ? 'Payment cancelled by user'
            : (response.message?.isNotEmpty == true
                ? response.message
                : 'Payment failed (code ${response.code})'),
      ),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    // External wallet opens inside Razorpay SDK flow; wait for success/error callback
  }

  void _completeOnce(RazorpayPaymentResult result) {
    if (_completer != null && !_completer!.isCompleted) {
      _completer!.complete(result);
    }
  }

  void dispose() {
    _razorpay?.clear();
    _razorpay = null;
  }
}
