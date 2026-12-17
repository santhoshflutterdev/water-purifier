import 'package:aquapure_shared/aquapure_shared.dart';
import '../services/firestore_service.dart';

class ProductRepository {
  final FirestoreService _firestore;

  ProductRepository(this._firestore);

  Stream<List<ProductModel>> watchProducts() {
    return _firestore
        .collection(FirestoreCollections.products)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => ProductModel.fromMap(d.data(), id: d.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Stream<List<CategoryModel>> watchCategories() {
    return _firestore
        .collection(FirestoreCollections.categories)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => CategoryModel.fromMap(d.data(), id: d.id))
          .toList();
      list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      return list;
    });
  }

  Stream<ProductModel?> watchProductById(String productId) {
    return _firestore
        .doc(FirestoreCollections.products, productId)
        .snapshots()
        .map((snap) {
      if (!snap.exists || snap.data() == null) return null;
      return ProductModel.fromMap(snap.data()!, id: snap.id);
    });
  }
}
