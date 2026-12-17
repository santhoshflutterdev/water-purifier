import 'package:aquapure_shared/aquapure_shared.dart';
import '../services/firestore_service.dart';

class UserRepository {
  final FirestoreService _firestore;

  UserRepository(this._firestore);

  Stream<UserModel?> watchUser(String uid) {
    return _firestore
        .doc(FirestoreCollections.users, uid)
        .snapshots()
        .map((snap) {
      if (!snap.exists || snap.data() == null) return null;
      return UserModel.fromMap(snap.data()!, id: snap.id);
    });
  }

  Future<UserModel?> getUser(String uid) async {
    final snap = await _firestore.doc(FirestoreCollections.users, uid).get();
    if (!snap.exists || snap.data() == null) return null;
    return UserModel.fromMap(snap.data()!, id: snap.id);
  }

  Future<void> createUser(UserModel user) {
    return _firestore
        .doc(FirestoreCollections.users, user.id)
        .set(user.toMap());
  }

  Future<void> updateUserFields(String uid, Map<String, dynamic> fields) {
    return _firestore.doc(FirestoreCollections.users, uid).update({
      ...fields,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> saveAddress(String uid, List<AddressModel> addresses) {
    return updateUserFields(uid, {
      'addresses': addresses.map((a) => a.toMap()).toList(),
    });
  }

  Future<void> updateFcmToken(String uid, String? token) {
    if (token == null || token.isEmpty) return Future.value();
    return updateUserFields(uid, {'fcmToken': token});
  }

  Stream<List<AppNotificationModel>> watchNotifications(String uid) {
    return _firestore
        .collection(FirestoreCollections.notifications)
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => AppNotificationModel.fromMap(d.data(), id: d.id))
            .toList());
  }

  Future<void> markNotificationRead(String notificationId) {
    return _firestore
        .doc(FirestoreCollections.notifications, notificationId)
        .update({'isRead': true});
  }
}
