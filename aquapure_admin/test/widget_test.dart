import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('OrderStatus and ServiceStatus labels map cleanly', () {
    expect(OrderStatus.label(OrderStatus.placed), 'Placed');
    expect(OrderStatus.label(OrderStatus.outForDelivery), 'Out for Delivery');
    expect(ServiceStatus.label(ServiceStatus.inProgress), 'In Progress');
  });

  test('ProductModel computes stock and discount correctly', () {
    final now = DateTime.now();
    final product = ProductModel(
      id: 'p1',
      name: 'AquaPure Alkaline RO',
      sku: 'AQP-ALK-1',
      categoryId: 'alkaline',
      categoryName: 'Alkaline Purifiers',
      description: 'Test',
      price: 16000,
      dealerPrice: 13000,
      mrp: 20000,
      stock: 5,
      lowStockThreshold: 10,
      createdAt: now,
      updatedAt: now,
    );
    expect(product.isInStock, true);
    expect(product.isLowStock, true);
    expect(product.discountPercent, 20.0);
  });
}
