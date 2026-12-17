import 'dart:async';
import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:flutter/foundation.dart';
import '../repositories/admin_firestore_repository.dart';

class AdminDataProvider extends ChangeNotifier {
  final AdminFirestoreRepository _repo;

  List<ProductModel> products = [];
  List<CategoryModel> categories = [];
  List<OrderModel> orders = [];
  List<UserModel> users = [];
  List<ServiceRequestModel> serviceRequests = [];
  List<PaymentModel> payments = [];
  List<AppNotificationModel> notifications = [];

  bool isLoading = true;
  final List<StreamSubscription> _subs = [];

  AdminDataProvider(this._repo);

  void startListening() {
    if (_subs.isNotEmpty) return;
    isLoading = true;
    notifyListeners();

    _subs.add(_repo.watchProducts().listen((v) {
      products = v;
      isLoading = false;
      notifyListeners();
    }));
    _subs.add(_repo.watchCategories().listen((v) {
      categories = v;
      notifyListeners();
    }));
    _subs.add(_repo.watchOrders().listen((v) {
      orders = v;
      notifyListeners();
    }));
    _subs.add(_repo.watchUsers().listen((v) {
      users = v;
      notifyListeners();
    }));
    _subs.add(_repo.watchServiceRequests().listen((v) {
      serviceRequests = v;
      notifyListeners();
    }));
    _subs.add(_repo.watchPayments().listen((v) {
      payments = v;
      notifyListeners();
    }));
    _subs.add(_repo.watchNotifications().listen((v) {
      notifications = v;
      notifyListeners();
    }));
  }

  void stopListening() {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
  }

  List<UserModel> get customers =>
      users.where((u) => u.role == UserRoles.customer).toList();
  List<UserModel> get dealers =>
      users.where((u) => u.role == UserRoles.dealer).toList();
  List<UserModel> get pendingDealers => dealers
      .where((d) => d.approvalStatus == DealerApprovalStatus.pending)
      .toList();
  List<ProductModel> get lowStockProducts =>
      products.where((p) => p.stock <= p.lowStockThreshold).toList();
  double get totalRevenue => orders
      .where((o) => o.status != OrderStatus.cancelled)
      .fold(0.0, (sum, o) => sum + o.totalAmount);

  AdminFirestoreRepository get repo => _repo;

  @override
  void dispose() {
    stopListening();
    super.dispose();
  }
}
