import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';

class OrderRepository {
  final FirestoreService _firestore;

  OrderRepository(this._firestore);

  Stream<List<OrderModel>> watchUserOrders(String userId) {
    return _firestore
        .collection(FirestoreCollections.orders)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => OrderModel.fromMap(d.data(), id: d.id))
            .toList());
  }

  Stream<OrderModel?> watchOrderById(String orderId) {
    return _firestore
        .doc(FirestoreCollections.orders, orderId)
        .snapshots()
        .map((snap) {
      if (!snap.exists || snap.data() == null) return null;
      return OrderModel.fromMap(snap.data()!, id: snap.id);
    });
  }

  Future<OrderModel> placeOrder({
    required OrderModel order,
    required PaymentModel payment,
  }) async {
    final db = _firestore.db;
    final orderRef = db.collection(FirestoreCollections.orders).doc(order.id);
    final paymentRef =
        db.collection(FirestoreCollections.payments).doc(payment.id);
    final notifRef = db.collection(FirestoreCollections.notifications).doc();

    await db.runTransaction((transaction) async {
      // 1. Validate & decrement stock for every item atomically
      final productRefs = <DocumentReference<Map<String, dynamic>>>[];
      final productSnaps = <DocumentSnapshot<Map<String, dynamic>>>[];

      for (final item in order.items) {
        final ref =
            db.collection(FirestoreCollections.products).doc(item.productId);
        productRefs.add(ref);
        productSnaps.add(await transaction.get(ref));
      }

      for (int i = 0; i < order.items.length; i++) {
        final item = order.items[i];
        final snap = productSnaps[i];
        if (!snap.exists || snap.data() == null) {
          throw Exception('Product ${item.productName} is no longer available.');
        }
        final currentStock = (snap.data()!['stock'] as num?)?.toInt() ?? 0;
        if (currentStock < item.quantity) {
          throw Exception(
            'Insufficient stock for ${item.productName} ($currentStock left).',
          );
        }
        transaction.update(productRefs[i], {
          'stock': currentStock - item.quantity,
          'updatedAt': DateTime.now().toIso8601String(),
        });
      }

      // 2. Save order & payment with matching Order ID
      transaction.set(orderRef, order.toMap());
      transaction.set(paymentRef, payment.toMap());

      // 3. Create customer confirmation notification
      final notif = AppNotificationModel(
        id: notifRef.id,
        userId: order.userId,
        title: 'Order ${order.orderNumber} Placed!',
        body:
            'Your order of ${order.totalItems} item(s) has been received and is being processed.',
        type: 'order',
        referenceId: order.id,
        isRead: false,
        targetRole: order.userRole,
        createdAt: DateTime.now(),
      );
      transaction.set(notifRef, notif.toMap());
    });

    return order;
  }
}
