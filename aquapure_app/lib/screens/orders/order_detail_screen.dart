import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/utils/formatters.dart';
import '../../repositories/order_repository.dart';
import '../../widgets/status_badge.dart';

class OrderDetailScreen extends StatelessWidget {
  final String orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<OrderRepository>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Tracking'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
      ),
      body: StreamBuilder<OrderModel?>(
        stream: repo.watchOrderById(orderId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final order = snapshot.data;
          if (order == null) {
            return const Center(child: Text('Order not found'));
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            order.orderNumber,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          StatusBadge(
                            label: OrderStatus.label(order.status),
                            color: Formatters.orderStatusColor(order.status),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('Firestore Order ID: ${order.id}'),
                      Text('Placed: ${Formatters.dateTime(order.createdAt)}'),
                      Text(
                        'Payment: ${order.paymentMethod} (${order.paymentStatus.toUpperCase()})',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Real-Time Status Timeline',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: order.statusHistory.map((entry) {
                    return ListTile(
                      leading: Icon(
                        Icons.check_circle,
                        color: Formatters.orderStatusColor(entry.status),
                      ),
                      title: Text(
                        OrderStatus.label(entry.status),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(entry.note),
                      trailing: Text(
                        Formatters.dateTime(entry.timestamp),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Items (${order.totalItems})',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ...order.items.map(
                      (item) => ListTile(
                        title: Text(item.productName),
                        subtitle: Text(
                            '${item.quantity} x ${Formatters.currency(item.unitPrice)}'),
                        trailing: Text(
                          Formatters.currency(item.lineTotal),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      title: const Text(
                        'Total Paid',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      trailing: Text(
                        Formatters.currency(order.totalAmount),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: const Text('Shipping Address'),
                  subtitle: Text(
                    '${order.shippingAddress.fullName} (${order.shippingAddress.phone})\n${order.shippingAddress.formatted}',
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
