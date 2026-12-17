import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/utils/formatters.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/product_card.dart';

class DealerDashboardScreen extends StatelessWidget {
  const DealerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final products = context.watch<ProductProvider>();
    final orders = context.watch<OrderProvider>();
    final cart = context.watch<CartProvider>();
    final unread = context.watch<NotificationProvider>().unreadCount;
    final theme = Theme.of(context);

    final status = user?.approvalStatus ?? DealerApprovalStatus.pending;
    final isApproved = status == DealerApprovalStatus.approved;
    final isRejected = status == DealerApprovalStatus.rejected;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user?.businessName ?? 'Dealer Portal'),
            Text(
              'GST: ${user?.gstNumber ?? '-'}',
              style: theme.textTheme.labelSmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => context.push('/notifications'),
            icon: Badge(
              isLabelVisible: unread > 0,
              label: Text('$unread'),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
          IconButton(
            onPressed: () => context.push('/cart'),
            icon: Badge(
              isLabelVisible: cart.itemCount > 0,
              label: Text('${cart.itemCount}'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
          IconButton(
            onPressed: () => context.push('/profile'),
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: isApproved
                ? Colors.green.withValues(alpha: 0.12)
                : isRejected
                    ? Colors.red.withValues(alpha: 0.12)
                    : Colors.amber.withValues(alpha: 0.14),
            child: ListTile(
              leading: Icon(
                isApproved
                    ? Icons.verified_rounded
                    : isRejected
                        ? Icons.cancel_outlined
                        : Icons.hourglass_top_rounded,
                color: isApproved
                    ? Colors.green
                    : isRejected
                        ? Colors.red
                        : Colors.orange,
              ),
              title: Text(
                isApproved
                    ? 'Authorized Dealer Account Approved'
                    : isRejected
                        ? 'Dealer Application Rejected'
                        : 'Dealer Approval Pending',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                isApproved
                    ? 'Wholesale dealer pricing is unlocked across all products.'
                    : isRejected
                        ? 'Please contact AquaPure admin for re-verification.'
                        : 'Admin is reviewing your GSTIN. Wholesale pricing unlocks automatically in real time once approved.',
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'My Bulk Orders',
                  value: '${orders.orders.length}',
                  icon: Icons.inventory_2_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  title: 'Total Spend',
                  value: Formatters.currency(
                    orders.orders.fold(0.0, (s, o) => s + o.totalAmount),
                  ),
                  icon: Icons.currency_rupee,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isApproved ? 'Wholesale Catalog' : 'Product Catalog Preview',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextButton(
                onPressed: () => context.push('/orders'),
                child: const Text('Order History'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.68,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: products.allProducts.length,
            itemBuilder: (context, index) {
              final p = products.allProducts[index];
              return ProductCard(
                product: p,
                showDealerPrice: isApproved,
                onTap: () => context.push('/product/${p.id}'),
                onAddToCart: isApproved
                    ? () {
                        cart.addItem(
                          p,
                          useDealerPrice: true,
                          quantity: AppConstants.dealerMinBulkQty,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Added ${AppConstants.dealerMinBulkQty}x ${p.name} (Wholesale)',
                            ),
                          ),
                        );
                      }
                    : null,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
