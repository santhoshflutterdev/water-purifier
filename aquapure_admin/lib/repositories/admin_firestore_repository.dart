import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminFirestoreRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<ProductModel>> watchProducts() {
    return _db
        .collection(FirestoreCollections.products)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => ProductModel.fromMap(d.data(), id: d.id))
          .toList();
      list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return list;
    });
  }

  Stream<List<CategoryModel>> watchCategories() {
    return _db
        .collection(FirestoreCollections.categories)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => CategoryModel.fromMap(d.data(), id: d.id))
          .toList();
      list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      return list;
    });
  }

  Stream<List<OrderModel>> watchOrders() {
    return _db
        .collection(FirestoreCollections.orders)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => OrderModel.fromMap(d.data(), id: d.id))
            .toList());
  }

  Stream<List<UserModel>> watchUsers() {
    return _db
        .collection(FirestoreCollections.users)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => UserModel.fromMap(d.data(), id: d.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Stream<List<ServiceRequestModel>> watchServiceRequests() {
    return _db
        .collection(FirestoreCollections.serviceRequests)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => ServiceRequestModel.fromMap(d.data(), id: d.id))
            .toList());
  }

  Stream<List<PaymentModel>> watchPayments() {
    return _db
        .collection(FirestoreCollections.payments)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => PaymentModel.fromMap(d.data(), id: d.id))
            .toList());
  }

  Stream<List<AppNotificationModel>> watchNotifications() {
    return _db
        .collection(FirestoreCollections.notifications)
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => AppNotificationModel.fromMap(d.data(), id: d.id))
            .toList());
  }

  Future<void> saveProduct(ProductModel product) async {
    final docRef = product.id.isEmpty
        ? _db.collection(FirestoreCollections.products).doc()
        : _db.collection(FirestoreCollections.products).doc(product.id);
    final data = ProductModel(
      id: docRef.id,
      name: product.name,
      sku: product.sku,
      categoryId: product.categoryId,
      categoryName: product.categoryName,
      brand: product.brand,
      description: product.description,
      price: product.price,
      dealerPrice: product.dealerPrice,
      mrp: product.mrp,
      stock: product.stock,
      lowStockThreshold: product.lowStockThreshold,
      imageUrls: product.imageUrls,
      specifications: product.specifications,
      rating: product.rating,
      reviewCount: product.reviewCount,
      isFeatured: product.isFeatured,
      isActive: product.isActive,
      createdAt: product.createdAt,
      updatedAt: DateTime.now(),
    );
    await docRef.set(data.toMap());
  }

  Future<void> deleteProduct(String id) {
    return _db.collection(FirestoreCollections.products).doc(id).delete();
  }

  Future<void> updateStock(String productId, int newStock) {
    return _db.collection(FirestoreCollections.products).doc(productId).update({
      'stock': newStock,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> saveCategory(CategoryModel category) async {
    final docRef = category.id.isEmpty
        ? _db.collection(FirestoreCollections.categories).doc()
        : _db.collection(FirestoreCollections.categories).doc(category.id);
    final data = CategoryModel(
      id: docRef.id,
      name: category.name,
      description: category.description,
      iconName: category.iconName,
      imageUrl: category.imageUrl,
      sortOrder: category.sortOrder,
      isActive: category.isActive,
      productCount: category.productCount,
      createdAt: category.createdAt,
    );
    await docRef.set(data.toMap());
  }

  Future<void> deleteCategory(String id) {
    return _db.collection(FirestoreCollections.categories).doc(id).delete();
  }

  Future<void> updateOrderStatus({
    required OrderModel order,
    required String newStatus,
    String note = '',
  }) async {
    final now = DateTime.now();
    final updatedHistory = [
      ...order.statusHistory,
      OrderStatusEntry(
        status: newStatus,
        note: note.isEmpty ? 'Updated by Admin' : note,
        timestamp: now,
      ),
    ];

    final batch = _db.batch();
    batch.update(_db.collection(FirestoreCollections.orders).doc(order.id), {
      'status': newStatus,
      'statusHistory': updatedHistory.map((e) => e.toMap()).toList(),
      'updatedAt': now.toIso8601String(),
    });

    final notifRef = _db.collection(FirestoreCollections.notifications).doc();
    batch.set(
      notifRef,
      AppNotificationModel(
        id: notifRef.id,
        userId: order.userId,
        title: 'Order ${order.orderNumber} ${OrderStatus.label(newStatus)}',
        body:
            'Your order status has been updated to ${OrderStatus.label(newStatus)}.',
        type: 'order',
        referenceId: order.id,
        isRead: false,
        targetRole: order.userRole,
        createdAt: now,
      ).toMap(),
    );

    await batch.commit();
  }

  Future<void> updateDealerApproval({
    required UserModel dealer,
    required String status,
  }) async {
    final now = DateTime.now();
    final batch = _db.batch();
    batch.update(_db.collection(FirestoreCollections.users).doc(dealer.id), {
      'approvalStatus': status,
      'updatedAt': now.toIso8601String(),
    });

    final notifRef = _db.collection(FirestoreCollections.notifications).doc();
    batch.set(
      notifRef,
      AppNotificationModel(
        id: notifRef.id,
        userId: dealer.id,
        title: status == DealerApprovalStatus.approved
            ? 'Dealer Account Approved!'
            : 'Dealer Application Update',
        body: status == DealerApprovalStatus.approved
            ? 'Welcome ${dealer.businessName ?? dealer.name}! Wholesale pricing is now unlocked.'
            : 'Your dealer application status is now: $status.',
        type: 'dealer',
        referenceId: dealer.id,
        isRead: false,
        targetRole: UserRoles.dealer,
        createdAt: now,
      ).toMap(),
    );

    await batch.commit();
  }

  Future<void> toggleUserActive(String userId, bool isActive) {
    return _db.collection(FirestoreCollections.users).doc(userId).update({
      'isActive': isActive,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> updateServiceRequest({
    required ServiceRequestModel request,
    required String newStatus,
    String? technicianName,
    String? technicianPhone,
  }) async {
    final now = DateTime.now();
    final batch = _db.batch();
    batch.update(
      _db.collection(FirestoreCollections.serviceRequests).doc(request.id),
      {
        'status': newStatus,
        if (technicianName != null) 'assignedTechnician': technicianName,
        if (technicianPhone != null) 'technicianPhone': technicianPhone,
        'updatedAt': now.toIso8601String(),
      },
    );

    final notifRef = _db.collection(FirestoreCollections.notifications).doc();
    batch.set(
      notifRef,
      AppNotificationModel(
        id: notifRef.id,
        userId: request.userId,
        title:
            'Service ${request.ticketNumber}: ${ServiceStatus.label(newStatus)}',
        body: technicianName != null && technicianName.isNotEmpty
            ? 'Technician $technicianName assigned. Status: ${ServiceStatus.label(newStatus)}.'
            : 'Your service ticket status is now ${ServiceStatus.label(newStatus)}.',
        type: 'service',
        referenceId: request.id,
        isRead: false,
        targetRole: UserRoles.customer,
        createdAt: now,
      ).toMap(),
    );

    await batch.commit();
  }

  Future<void> sendNotification({
    required String userId,
    required String title,
    required String body,
    String targetRole = 'all',
  }) async {
    final docRef = _db.collection(FirestoreCollections.notifications).doc();
    await docRef.set(
      AppNotificationModel(
        id: docRef.id,
        userId: userId,
        title: title,
        body: body,
        type: 'admin_broadcast',
        isRead: false,
        targetRole: targetRole,
        createdAt: DateTime.now(),
      ).toMap(),
    );
  }
}
