import 'package:aquapure_shared/aquapure_shared.dart';
import '../services/firestore_service.dart';

class ServiceRequestRepository {
  final FirestoreService _firestore;

  ServiceRequestRepository(this._firestore);

  Stream<List<ServiceRequestModel>> watchUserServices(String userId) {
    return _firestore
        .collection(FirestoreCollections.serviceRequests)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => ServiceRequestModel.fromMap(d.data(), id: d.id))
            .toList());
  }

  Future<void> createServiceRequest(ServiceRequestModel request) async {
    final batch = _firestore.db.batch();
    final reqRef = _firestore.doc(
      FirestoreCollections.serviceRequests,
      request.id,
    );
    batch.set(reqRef, request.toMap());

    final notifRef =
        _firestore.collection(FirestoreCollections.notifications).doc();
    final notif = AppNotificationModel(
      id: notifRef.id,
      userId: request.userId,
      title: 'Service Ticket ${request.ticketNumber} Created',
      body:
          'Your ${request.serviceType} request is scheduled for ${request.preferredSlot}.',
      type: 'service',
      referenceId: request.id,
      isRead: false,
      targetRole: UserRoles.customer,
      createdAt: DateTime.now(),
    );
    batch.set(notifRef, notif.toMap());

    await batch.commit();
  }
}
