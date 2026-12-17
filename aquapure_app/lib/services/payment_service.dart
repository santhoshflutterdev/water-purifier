import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../core/constants/app_strings.dart';

class PaymentResult {
  final bool success;
  final String? paymentId;
  final String? orderId;
  final String? signature;
  final String? errorMessage;

  const PaymentResult({
    required this.success,
    this.paymentId,
    this.orderId,
    this.signature,
    this.errorMessage,
  });
}

class PaymentService {
  Razorpay? _razorpay;
  void Function(PaymentResult)? _onComplete;

  PaymentService() {
    if (!kIsWeb) {
      _razorpay = Razorpay();
      _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleSuccess);
      _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, _handleError);
      _razorpay!.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    }
  }

  bool get isRazorpayConfigured => AppStrings.razorpayKeyId.isNotEmpty;

  bool get _hasConfiguredBackend =>
      AppStrings.backendBaseUrl.isNotEmpty &&
      !AppStrings.backendBaseUrl.contains('10.0.2.2');

  Future<String?> createServerRazorpayOrder({
    required double amountInRupees,
    required String receiptId,
  }) async {
    if (!isRazorpayConfigured || !_hasConfiguredBackend) {
      return null;
    }
    try {
      final response = await http
          .post(
            Uri.parse('${AppStrings.backendBaseUrl}/api/payments/create-order'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'amountPaise': (amountInRupees * 100).round(),
              'receipt': receiptId,
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data['razorpayOrderId']?.toString();
      }
    } catch (e) {
      debugPrint('Backend create-order fallback: $e');
    }
    return null;
  }

  Future<bool> verifyPaymentSignature({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
    required String firestorePaymentId,
  }) async {
    if (!isRazorpayConfigured || !_hasConfiguredBackend) {
      return false;
    }
    try {
      final response = await http
          .post(
            Uri.parse('${AppStrings.backendBaseUrl}/api/payments/verify'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'razorpayOrderId': razorpayOrderId,
              'razorpayPaymentId': razorpayPaymentId,
              'razorpaySignature': razorpaySignature,
              'firestorePaymentId': firestorePaymentId,
            }),
          )
          .timeout(const Duration(seconds: 8));
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Backend verify fallback: $e');
      return false;
    }
  }

  void openCheckout({
    required double amountInRupees,
    required String orderNumber,
    required String customerName,
    required String customerEmail,
    required String customerPhone,
    String? razorpayOrderId,
    required void Function(PaymentResult) onComplete,
  }) {
    _onComplete = onComplete;

    if (kIsWeb || !isRazorpayConfigured || _razorpay == null) {
      onComplete(
        PaymentResult(
          success: true,
          paymentId: 'pay_demo_${DateTime.now().millisecondsSinceEpoch}',
          orderId: razorpayOrderId ?? 'order_demo_$orderNumber',
          signature: 'demo_mode_unverified',
        ),
      );
      return;
    }

    final options = <String, dynamic>{
      'key': AppStrings.razorpayKeyId,
      'amount': (amountInRupees * 100).round(),
      'name': AppStrings.appName,
      'description': 'Order $orderNumber',
      'order_id': ?razorpayOrderId,
      'prefill': {
        'name': customerName,
        'contact': customerPhone,
        'email': customerEmail,
      },
      'theme': {'color': '#0284C7'},
    };

    try {
      _razorpay!.open(options);
    } catch (e) {
      onComplete(PaymentResult(success: false, errorMessage: e.toString()));
    }
  }

  void _handleSuccess(PaymentSuccessResponse response) {
    _onComplete?.call(
      PaymentResult(
        success: true,
        paymentId: response.paymentId,
        orderId: response.orderId,
        signature: response.signature,
      ),
    );
  }

  void _handleError(PaymentFailureResponse response) {
    _onComplete?.call(
      PaymentResult(
        success: false,
        errorMessage: response.message ?? 'Payment cancelled or failed',
      ),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    debugPrint('External wallet selected: ${response.walletName}');
  }

  void dispose() {
    _razorpay?.clear();
  }
}
