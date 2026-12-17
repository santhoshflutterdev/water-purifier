import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/admin_formatters.dart';
import '../../providers/admin_data_provider.dart';

class AdminCustomersScreen extends StatefulWidget {
  const AdminCustomersScreen({super.key});

  @override
  State<AdminCustomersScreen> createState() => _AdminCustomersScreenState();
}

class _AdminCustomersScreenState extends State<AdminCustomersScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AdminDataProvider>();
    final customers = data.customers.where((c) {
      final q = _search.trim().toLowerCase();
      return q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          c.email.toLowerCase().contains(q) ||
          c.phone.toLowerCase().contains(q);
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search customers by name, email, or phone...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _search = v),
          ),
          const SizedBox(height: 16),
          Card(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Name')),
                  DataColumn(label: Text('Email')),
                  DataColumn(label: Text('Phone')),
                  DataColumn(label: Text('Joined')),
                  DataColumn(label: Text('Active')),
                ],
                rows: customers.map((c) {
                  return DataRow(cells: [
                    DataCell(Text(c.name,
                        style: const TextStyle(fontWeight: FontWeight.w700))),
                    DataCell(Text(c.email)),
                    DataCell(Text(c.phone)),
                    DataCell(Text(AdminFormatters.date(c.createdAt))),
                    DataCell(Switch(
                      value: c.isActive,
                      onChanged: (val) =>
                          data.repo.toggleUserActive(c.id, val),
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
