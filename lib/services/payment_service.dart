import 'dart:convert';
//import 'package:http/http.dart' as http;
import '../utils/constants.dart';

enum PaymentMethod { creditCard, gcash, maya, cash }

class PaymentResult {
  final bool success;
  final String? transactionId;
  final String? message;
  final String? redirectUrl;

  PaymentResult({
    required this.success,
    this.transactionId,
    this.message,
    this.redirectUrl,
  });
}

class PaymentService {
  static final PaymentService _instance = PaymentService._internal();
  factory PaymentService() => _instance;
  PaymentService._internal();

  final String _baseUrl = AppStrings.baseApiUrl;

  // ─── Initialize Payment ───────────────────────────────────────────────────

  Future<PaymentResult> initializePayment({
    required double amount,
    required PaymentMethod method,
    required String bookingId,
    required String description,
  }) async {
    switch (method) {
      case PaymentMethod.creditCard:
        return _initializeCreditCardPayment(amount, bookingId, description);
      case PaymentMethod.gcash:
        return _initializeGCashPayment(amount, bookingId, description);
      case PaymentMethod.maya:
        return _initializeMayaPayment(amount, bookingId, description);
      case PaymentMethod.cash:
        return PaymentResult(
          success: true,
          transactionId: 'CASH_${DateTime.now().millisecondsSinceEpoch}',
          message: 'Cash payment - pay at the counter',
        );
    }
  }

  Future<PaymentResult> _initializeCreditCardPayment(
    double amount,
    String bookingId,
    String description,
  ) async {
    // TODO: Uncomment API call when PayMongo/Payrex integration is ready
    // try {
    //   final response = await http.post(
    //     Uri.parse('$_baseUrl/payments/card/create-intent'),
    //     headers: {
    //       'Content-Type': 'application/json',
    //       'Accept': 'application/json',
    //     },
    //     body: json.encode({
    //       'amount': (amount * 100).round(),
    //       'currency': 'PHP',
    //       'booking_id': bookingId,
    //       'description': description,
    //       'payment_method_types': ['card'],
    //     }),
    //   );
    //
    //   if (response.statusCode == 200 || response.statusCode == 201) {
    //     final data = json.decode(response.body);
    //     return PaymentResult(
    //       success: true,
    //       transactionId: data['payment_intent_id'],
    //       redirectUrl: data['checkout_url'],
    //       message: 'Payment intent created successfully',
    //     );
    //   }
    // } catch (_) {}
    // Return placeholder data
    return _simulatePaymentSuccess('CC');
  }

  Future<PaymentResult> _initializeGCashPayment(
    double amount,
    String bookingId,
    String description,
  ) async {
    // TODO: Uncomment API call when PayMongo GCash integration is ready
    // try {
    //   final response = await http.post(
    //     Uri.parse('$_baseUrl/payments/gcash/create-source'),
    //     headers: {
    //       'Content-Type': 'application/json',
    //       'Accept': 'application/json',
    //     },
    //     body: json.encode({
    //       'amount': (amount * 100).round(),
    //       'currency': 'PHP',
    //       'booking_id': bookingId,
    //       'description': description,
    //       'type': 'gcash',
    //       'redirect': {
    //         'success': 'pawhub://payment/success',
    //         'failed': 'pawhub://payment/failed',
    //       }
    //     }),
    //   );
    //
    //   if (response.statusCode == 200 || response.statusCode == 201) {
    //     final data = json.decode(response.body);
    //     return PaymentResult(
    //       success: true,
    //       transactionId: data['source_id'],
    //       redirectUrl: data['checkout_url'],
    //       message: 'Redirecting to GCash...',
    //     );
    //   }
    // } catch (_) {}
    // Return placeholder data
    return _simulatePaymentSuccess('GCASH');
  }

  Future<PaymentResult> _initializeMayaPayment(
    double amount,
    String bookingId,
    String description,
  ) async {
    // TODO: Uncomment API call when Maya Payments integration is ready
    // try {
    //   final response = await http.post(
    //     Uri.parse('$_baseUrl/payments/maya/create-payment'),
    //     headers: {
    //       'Content-Type': 'application/json',
    //       'Accept': 'application/json',
    //     },
    //     body: json.encode({
    //       'amount': {'value': amount, 'currency': 'PHP'},
    //       'booking_id': bookingId,
    //       'description': description,
    //     }),
    //   );
    //
    //   if (response.statusCode == 200 || response.statusCode == 201) {
    //     final data = json.decode(response.body);
    //     return PaymentResult(
    //       success: true,
    //       transactionId: data['payment_id'],
    //       redirectUrl: data['redirect_url'],
    //       message: 'Redirecting to Maya...',
    //     );
    //   }
    // } catch (_) {}
    // Return placeholder data
    return _simulatePaymentSuccess('MAYA');
  }

  PaymentResult _simulatePaymentSuccess(String prefix) {
    return PaymentResult(
      success: true,
      transactionId: '${prefix}_${DateTime.now().millisecondsSinceEpoch}',
      message: 'Payment processed successfully (demo mode)',
    );
  }

  // ─── Verify Payment ───────────────────────────────────────────────────────

  Future<bool> verifyPayment(String transactionId) async {
    // TODO: Uncomment API call when payment verification endpoint is ready
    // try {
    //   final response = await http.get(
    //     Uri.parse('$_baseUrl/payments/verify/$transactionId'),
    //     headers: {'Accept': 'application/json'},
    //   );
    //   if (response.statusCode == 200) {
    //     final data = json.decode(response.body);
    //     return data['status'] == 'paid' || data['status'] == 'succeeded';
    //   }
    // } catch (_) {}
    // Return placeholder data - simulate successful payment
    return true;
  }

  // ─── Apply Subscription Discount ─────────────────────────────────────────

  double applySubscriptionDiscount(double price, bool hasSubscription) {
    if (!hasSubscription) return price;
    return price * 0.85; // 15% discount for subscribers
  }

  double calculateTotal({
    required double servicePrice,
    required List<double> addOnPrices,
    required bool hasSubscription,
  }) {
    final subtotal = servicePrice + addOnPrices.fold(0.0, (sum, p) => sum + p);
    return applySubscriptionDiscount(subtotal, hasSubscription);
  }
}
