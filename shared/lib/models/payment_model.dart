import '../constants/app_constants.dart';
import 'date_parser.dart';

class PaymentModel {
  final String id;
  final String orderId;
  final String orderNumber;
  final String userId;
  final String userName;
  final double amount;
  final String currency;
  final String method;
  final String? razorpayOrderId;
  final String? razorpayPaymentId;
  final bool signatureVerified;
  final String status;
  final DateTime createdAt;

  const PaymentModel({
    required this.id,
    required this.orderId,
    required this.orderNumber,
    required this.userId,
    required this.userName,
    required this.amount,
    this.currency = 'INR',
    this.method = 'Razorpay',
    this.razorpayOrderId,
    this.razorpayPaymentId,
    this.signatureVerified = false,
    this.status = PaymentStatus.pending,
    required this.createdAt,
  });

  factory PaymentModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return PaymentModel(
      id: id ?? (map['id'] ?? '').toString(),
      orderId: (map['orderId'] ?? '').toString(),
      orderNumber: (map['orderNumber'] ?? '').toString(),
      userId: (map['userId'] ?? '').toString(),
      userName: (map['userName'] ?? '').toString(),
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      currency: (map['currency'] ?? 'INR').toString(),
      method: (map['method'] ?? 'Razorpay').toString(),
      razorpayOrderId: map['razorpayOrderId']?.toString(),
      razorpayPaymentId: map['razorpayPaymentId']?.toString(),
      signatureVerified: map['signatureVerified'] == true,
      status: (map['status'] ?? PaymentStatus.pending).toString(),
      createdAt: parseDateTime(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'orderId': orderId,
        'orderNumber': orderNumber,
        'userId': userId,
        'userName': userName,
        'amount': amount,
        'currency': currency,
        'method': method,
        'razorpayOrderId': razorpayOrderId,
        'razorpayPaymentId': razorpayPaymentId,
        'signatureVerified': signatureVerified,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
      };
}

