import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'razorpay_service.dart';

@JS('Razorpay')
external JSFunction? get _razorpayConstructor;

class RazorpayPlatformCheckout {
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
    final completer = Completer<RazorpayPaymentResult>();
    final ctor = _razorpayConstructor;
    if (ctor == null) {
      return Future.value(
        const RazorpayPaymentResult(
          success: false,
          errorMessage: 'Razorpay Checkout script not loaded. Check internet connection.',
        ),
      );
    }

    void completeOnce(RazorpayPaymentResult result) {
      if (!completer.isCompleted) {
        completer.complete(result);
      }
    }

    final options = <String, dynamic>{
      'key': keyId,
      'amount': amountPaise,
      'currency': 'INR',
      'name': merchantName,
      'description': description,
      if (orderId != null && orderId.isNotEmpty) 'order_id': orderId,
      'prefill': {
        'name': customerName,
        'email': customerEmail,
        'contact': customerPhone,
      },
      'theme': {'color': '#6C5CE7'},
    }.jsify() as JSObject;

    options.setProperty(
      'handler'.toJS,
      ((JSObject response) {
        final paymentId = (response.getProperty('razorpay_payment_id'.toJS) as JSString?)?.toDart;
        final respOrderId = (response.getProperty('razorpay_order_id'.toJS) as JSString?)?.toDart;
        final signature = (response.getProperty('razorpay_signature'.toJS) as JSString?)?.toDart;
        completeOnce(
          RazorpayPaymentResult(
            success: paymentId != null && paymentId.isNotEmpty,
            paymentId: paymentId,
            orderId: respOrderId ?? orderId,
            signature: signature,
          ),
        );
      }).toJS,
    );

    final modal = JSObject();
    modal.setProperty(
      'ondismiss'.toJS,
      (() {
        completeOnce(
          const RazorpayPaymentResult(
            success: false,
            cancelled: true,
            errorMessage: 'Payment cancelled by user',
          ),
        );
      }).toJS,
    );
    options.setProperty('modal'.toJS, modal);

    try {
      final instance = ctor.callAsConstructor<JSObject>(options);
      instance.callMethod(
        'on'.toJS,
        'payment.failed'.toJS,
        ((JSObject failResp) {
          final errObj = failResp.getProperty('error'.toJS) as JSObject?;
          final desc = (errObj?.getProperty('description'.toJS) as JSString?)?.toDart;
          completeOnce(
            RazorpayPaymentResult(
              success: false,
              errorMessage: desc ?? 'Payment failed. Please try again.',
            ),
          );
        }).toJS,
      );
      instance.callMethod('open'.toJS);
    } catch (e) {
      completeOnce(
        RazorpayPaymentResult(
          success: false,
          errorMessage: 'Could not open Razorpay Checkout: $e',
        ),
      );
    }

    return completer.future;
  }

  void dispose() {}
}
