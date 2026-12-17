import 'dart:async';
import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:flutter/foundation.dart';
import '../repositories/order_repository.dart';

class OrderProvider extends ChangeNotifier {
  final OrderRepository _repo;

  List<OrderModel> _orders = [];
  bool _isLoading = false;
  String? _boundUserId;
  StreamSubscription<List<OrderModel>>? _sub;

  OrderProvider(this._repo);

  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;

  void bindUser(String? userId) {
    if (_boundUserId == userId) return;
    _boundUserId = userId;
    _sub?.cancel();

    if (userId == null) {
      _orders = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();
    _sub = _repo.watchUserOrders(userId).listen(
      (list) {
        _orders = list;
        _isLoading = false;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<OrderModel> placeOrder({
    required OrderModel order,
    required PaymentModel payment,
  }) {
    return _repo.placeOrder(order: order, payment: payment);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
