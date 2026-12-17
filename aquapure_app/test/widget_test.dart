import 'package:aquapure_app/providers/cart_provider.dart';
import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('CartProvider calculates retail and dealer prices accurately', () {
    SharedPreferences.setMockInitialValues({});
    final cart = CartProvider();
    final now = DateTime.now();

    final product = ProductModel(
      id: 'prod_1',
      name: 'AquaPure RO+UV Pro',
      sku: 'AQP-RO-01',
      categoryId: 'cat_ro',
      categoryName: 'RO Purifiers',
      description: 'Test purifier',
      price: 15000,
      dealerPrice: 12000,
      mrp: 18000,
      stock: 10,
      createdAt: now,
      updatedAt: now,
    );

    cart.addItem(product, useDealerPrice: false, quantity: 1);
    expect(cart.itemCount, 1);
    expect(cart.subtotal, 15000);
    expect(cart.deliveryFee, 0); // Free over 2000

    cart.clearCart();
    cart.addItem(product, useDealerPrice: true, quantity: 3);
    expect(cart.itemCount, 3);
    expect(cart.subtotal, 36000);
  });

  test('Validators validate email, phone, and GSTIN', () {
    expect(Validators.email('user@aquapure.in'), isNull);
    expect(Validators.email('invalid'), isNotNull);
    expect(Validators.phone('9876543210'), isNull);
    expect(Validators.gstNumber('29ABCDE1234F1Z5'), isNull);
    expect(Validators.gstNumber('GST12345'), isNull);
    expect(Validators.gstNumber(''), isNotNull);
  });
}
