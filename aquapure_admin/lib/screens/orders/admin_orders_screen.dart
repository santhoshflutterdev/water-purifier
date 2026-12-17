import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/admin_formatters.dart';
import '../../providers/admin_data_provider.dart';
import '../../widgets/dialogs/confirm_dialog.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  String _search = '';
  String _statusFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AdminDataProvider>();
    final filtered = data.orders.where((o) {
      final q = _search.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          o.id.toLowerCase().contains(q) ||
          o.orderNumber.toLowerCase().contains(q) ||
          o.userName.toLowerCase().contains(q);
      final matchesStatus =
          _statusFilter == 'all' || o.status == _statusFilter;
      return matchesSearch && matchesStatus;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search by Order ID, Order #, or Customer...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),
              const SizedBox(width: 16),
              DropdownButton<String>(
                value: _statusFilter,
                items: [
                  const DropdownMenuItem(
                      value: 'all', child: Text('All Statuses')),
                  ...OrderStatus.all.map(
                    (s) => DropdownMenuItem(
                      value: s,
                      child: Text(OrderStatus.label(s)),
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _statusFilter = v!),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Firestore Order ID')),
                  DataColumn(label: Text('Order #')),
                  DataColumn(label: Text('Customer')),
                  DataColumn(label: Text('Role')),
                  DataColumn(label: Text('Items')),
                  DataColumn(label: Text('Total')),
                  DataColumn(label: Text('Status (Real-time)')),
                  DataColumn(label: Text('Created')),
                ],
                rows: filtered.map((order) {
                  return DataRow(cells: [
                    DataCell(SelectableText(order.id)),
                    DataCell(Text(order.orderNumber,
                        style: const TextStyle(fontWeight: FontWeight.w700))),
                    DataCell(Text('${order.userName}\n${order.userPhone}')),
                    DataCell(Text(order.userRole.toUpperCase())),
                    DataCell(Text('${order.totalItems}')),
                    DataCell(Text(AdminFormatters.currency(order.totalAmount))),
                    DataCell(
                      DropdownButton<String>(
                        value: order.status,
                        underline: const SizedBox.shrink(),
                        items: OrderStatus.all
                            .map((s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(
                                    OrderStatus.label(s),
                                    style: TextStyle(
                                      color: AdminFormatters.orderColor(s),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ))
                            .toList(),
                        onChanged: (newStatus) async {
                          if (newStatus == null || newStatus == order.status) {
                            return;
                          }
                          final ok = await showConfirmDialog(
                            context,
                            title: 'Update Order Status',
                            message:
                                'Change ${order.orderNumber} to "${OrderStatus.label(newStatus)}" and notify ${order.userName}?',
                          );
                          if (ok) {
                            await data.repo.updateOrderStatus(
                              order: order,
                              newStatus: newStatus,
                            );
                          }
                        },
                      ),
                    ),
                    DataCell(Text(AdminFormatters.dateTime(order.createdAt))),
                  ]);
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
