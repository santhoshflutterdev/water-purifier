import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/utils/admin_formatters.dart';
import '../../providers/admin_data_provider.dart';
import '../../widgets/charts/analytics_charts.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AdminDataProvider>();

    if (data.isLoading) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: GridView.count(
            crossAxisCount: 4,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 2.0,
            children: List.generate(
              4,
              (_) => Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _KpiCard(
                title: 'Total Revenue',
                value: AdminFormatters.currency(data.totalRevenue),
                icon: Icons.currency_rupee,
                color: Colors.green,
                onTap: () => context.go('/payments'),
              ),
              _KpiCard(
                title: 'Total Orders',
                value: '${data.orders.length}',
                icon: Icons.receipt_long_outlined,
                color: Colors.blue,
                onTap: () => context.go('/orders'),
              ),
              _KpiCard(
                title: 'Active Products',
                value: '${data.products.length}',
                icon: Icons.water_drop_outlined,
                color: Colors.teal,
                onTap: () => context.go('/products'),
              ),
              _KpiCard(
                title: 'Pending Dealers',
                value: '${data.pendingDealers.length}',
                icon: Icons.storefront_outlined,
                color: Colors.orange,
                onTap: () => context.go('/dealers'),
              ),
              _KpiCard(
                title: 'Low Stock Alerts',
                value: '${data.lowStockProducts.length}',
                icon: Icons.warning_amber_rounded,
                color: Colors.red,
                onTap: () => context.go('/inventory'),
              ),
              _KpiCard(
                title: 'Service Tickets',
                value: '${data.serviceRequests.length}',
                icon: Icons.build_outlined,
                color: Colors.indigo,
                onTap: () => context.go('/services'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 900) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        flex: 3, child: RevenueBarChart(orders: data.orders)),
                    const SizedBox(width: 16),
                    Expanded(
                        flex: 2,
                        child: OrderStatusPieChart(orders: data.orders)),
                  ],
                );
              }
              return Column(
                children: [
                  RevenueBarChart(orders: data.orders),
                  const SizedBox(height: 16),
                  OrderStatusPieChart(orders: data.orders),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Real-Time Orders',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      TextButton(
                        onPressed: () => context.go('/orders'),
                        child: const Text('View All Orders'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Order ID')),
                        DataColumn(label: Text('Order #')),
                        DataColumn(label: Text('Customer')),
                        DataColumn(label: Text('Amount')),
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('Date')),
                      ],
                      rows: data.orders.take(6).map((o) {
                        return DataRow(cells: [
                          DataCell(Text(o.id)),
                          DataCell(Text(o.orderNumber)),
                          DataCell(Text(o.userName)),
                          DataCell(Text(AdminFormatters.currency(o.totalAmount))),
                          DataCell(
                            Chip(
                              label: Text(OrderStatus.label(o.status)),
                              backgroundColor: AdminFormatters.orderColor(o.status)
                                  .withValues(alpha: 0.12),
                              labelStyle: TextStyle(
                                color: AdminFormatters.orderColor(o.status),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          DataCell(Text(AdminFormatters.dateTime(o.createdAt))),
                        ]);
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: color.withValues(alpha: 0.14),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        value,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(title, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
