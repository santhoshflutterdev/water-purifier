import 'dart:convert';
import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_strings.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItemModel> _items = [];

  List<CartItemModel> get items => List.unmodifiable(_items);
  int get itemCount => _items.fold(0, (sum, i) => sum + i.quantity);
  bool get isEmpty => _items.isEmpty;

  double get subtotal => _items.fold(0.0, (sum, i) => sum + i.lineTotal);
  double get tax => subtotal * AppConstants.gstRate;
  double get deliveryFee =>
      subtotal == 0 || subtotal >= AppConstants.freeShippingThreshold
          ? 0.0
          : AppConstants.standardShippingFee;
  double get totalAmount => subtotal + tax + deliveryFee;

  Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppStrings.cartStorageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _items
        ..clear()
        ..addAll(
          decoded
              .whereType<Map<String, dynamic>>()
              .map(CartItemModel.fromMap),
        );
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppStrings.cartStorageKey,
      jsonEncode(_items.map((i) => i.toMap()).toList()),
    );
  }

  void addItem(
    ProductModel product, {
    bool useDealerPrice = false,
    int quantity = 1,
  }) {
    final unitPrice = useDealerPrice ? product.dealerPrice : product.price;
    final index = _items.indexWhere((i) => i.productId == product.id);
    if (index >= 0) {
      final existing = _items[index];
      _items[index] = existing.copyWith(
        quantity: existing.quantity + quantity,
        unitPrice: unitPrice,
      );
    } else {
      _items.add(
        CartItemModel(
          productId: product.id,
          productName: product.name,
          imageUrl:
              product.imageUrls.isNotEmpty ? product.imageUrls.first : '',
          unitPrice: unitPrice,
          quantity: quantity,
          isDealerPrice: useDealerPrice,
        ),
      );
    }
    notifyListeners();
    _persist();
  }

  void updateQuantity(String productId, int quantity) {
    final index = _items.indexWhere((i) => i.productId == productId);
    if (index < 0) return;
    if (quantity <= 0) {
      _items.removeAt(index);
    } else {
      _items[index] = _items[index].copyWith(quantity: quantity);
    }
    notifyListeners();
    _persist();
  }

  void removeItem(String productId) {
    _items.removeWhere((i) => i.productId == productId);
    notifyListeners();
    _persist();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
    _persist();
  }
}
