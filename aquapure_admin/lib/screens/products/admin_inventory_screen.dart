import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_data_provider.dart';

class AdminInventoryScreen extends StatelessWidget {
  const AdminInventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AdminDataProvider>();
    final sorted = [...data.products]
      ..sort((a, b) => a.stock.compareTo(b.stock));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (data.lowStockProducts.isNotEmpty)
            Card(
              color: Colors.red.withValues(alpha: 0.1),
              child: ListTile(
                leading: const Icon(Icons.warning_amber_rounded,
                    color: Colors.red),
                title: Text(
                  '${data.lowStockProducts.length} product(s) are low on stock or out of stock!',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Card(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('SKU')),
                  DataColumn(label: Text('Product Name')),
                  DataColumn(label: Text('Category')),
                  DataColumn(label: Text('Current Stock')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Quick Adjust')),
                ],
                rows: sorted.map((p) {
                  final statusText = p.stock == 0
                      ? 'Out of Stock'
                      : p.isLowStock
                          ? 'Low Stock'
                          : 'In Stock';
                  final color = p.stock == 0
                      ? Colors.red
                      : p.isLowStock
                          ? Colors.orange
                          : Colors.green;
                  return DataRow(cells: [
                    DataCell(Text(p.sku)),
                    DataCell(Text(p.name)),
                    DataCell(Text(p.categoryName)),
                    DataCell(Text('${p.stock}',
                        style: const TextStyle(fontWeight: FontWeight.w700))),
                    DataCell(Chip(
                      label: Text(statusText),
                      backgroundColor: color.withValues(alpha: 0.12),
                      labelStyle:
                          TextStyle(color: color, fontWeight: FontWeight.w700),
                    )),
                    DataCell(Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: p.stock > 0
                              ? () => data.repo.updateStock(p.id, p.stock - 1)
                              : null,
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () =>
                              data.repo.updateStock(p.id, p.stock + 5),
                        ),
                      ],
                    )),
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
