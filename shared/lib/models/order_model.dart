import '../constants/app_constants.dart';
import 'cart_item_model.dart';
import 'date_parser.dart';
import 'user_model.dart';

class OrderStatusEntry {
  final String status;
  final String note;
  final DateTime timestamp;

  const OrderStatusEntry({
    required this.status,
    required this.note,
    required this.timestamp,
  });

  factory OrderStatusEntry.fromMap(Map<String, dynamic> map) {
    return OrderStatusEntry(
      status: (map['status'] ?? OrderStatus.placed).toString(),
      note: (map['note'] ?? '').toString(),
      timestamp: parseDateTime(map['timestamp']),
    );
  }

  Map<String, dynamic> toMap() => {
        'status': status,
        'note': note,
        'timestamp': timestamp.toIso8601String(),
      };
}

class OrderModel {
  final String id;
  final String orderNumber;
  final String userId;
  final String userName;
  final String userPhone;
  final String userRole;
  final List<CartItemModel> items;
  final double subtotal;
  final double discount;
  final double tax;
  final double deliveryFee;
  final double totalAmount;
  final String status;
  final String? paymentId;
  final String paymentMethod;
  final String paymentStatus;
  final AddressModel shippingAddress;
  final String? dealerId;
  final String notes;
  final List<OrderStatusEntry> statusHistory;
  final DateTime createdAt;
  final DateTime updatedAt;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.userId,
    required this.userName,
    required this.userPhone,
    this.userRole = UserRoles.customer,
    required this.items,
    required this.subtotal,
    this.discount = 0.0,
    required this.tax,
    this.deliveryFee = 0.0,
    required this.totalAmount,
    this.status = OrderStatus.placed,
    this.paymentId,
    this.paymentMethod = 'Razorpay',
    this.paymentStatus = PaymentStatus.pending,
    required this.shippingAddress,
    this.dealerId,
    this.notes = '',
    this.statusHistory = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  factory OrderModel.fromMap(Map<String, dynamic> map, {String? id}) {
    final rawItems = map['items'] as List<dynamic>? ?? const [];
    final rawHistory = map['statusHistory'] as List<dynamic>? ?? const [];
    final rawAddr = map['shippingAddress'] as Map<String, dynamic>? ?? const {};
    return OrderModel(
      id: id ?? (map['id'] ?? '').toString(),
      orderNumber: (map['orderNumber'] ?? '').toString(),
      userId: (map['userId'] ?? '').toString(),
      userName: (map['userName'] ?? '').toString(),
      userPhone: (map['userPhone'] ?? '').toString(),
      userRole: (map['userRole'] ?? UserRoles.customer).toString(),
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(CartItemModel.fromMap)
          .toList(),
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0.0,
      discount: (map['discount'] as num?)?.toDouble() ?? 0.0,
      tax: (map['tax'] as num?)?.toDouble() ?? 0.0,
      deliveryFee: (map['deliveryFee'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (map['totalAmount'] as num?)?.toDouble() ?? 0.0,
      status: (map['status'] ?? OrderStatus.placed).toString(),
      paymentId: map['paymentId']?.toString(),
      paymentMethod: (map['paymentMethod'] ?? 'Razorpay').toString(),
      paymentStatus: (map['paymentStatus'] ?? PaymentStatus.pending).toString(),
      shippingAddress: AddressModel.fromMap(rawAddr),
      dealerId: map['dealerId']?.toString(),
      notes: (map['notes'] ?? '').toString(),
      statusHistory: rawHistory
          .whereType<Map<String, dynamic>>()
          .map(OrderStatusEntry.fromMap)
          .toList(),
      createdAt: parseDateTime(map['createdAt']),
      updatedAt: parseDateTime(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'orderNumber': orderNumber,
        'userId': userId,
        'userName': userName,
        'userPhone': userPhone,
        'userRole': userRole,
        'items': items.map((i) => i.toMap()).toList(),
        'subtotal': subtotal,
        'discount': discount,
        'tax': tax,
        'deliveryFee': deliveryFee,
        'totalAmount': totalAmount,
        'status': status,
        'paymentId': paymentId,
        'paymentMethod': paymentMethod,
        'paymentStatus': paymentStatus,
        'shippingAddress': shippingAddress.toMap(),
        'dealerId': dealerId,
        'notes': notes,
        'statusHistory': statusHistory.map((h) => h.toMap()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };
}

