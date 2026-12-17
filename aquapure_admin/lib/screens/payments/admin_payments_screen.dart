import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/admin_formatters.dart';
import '../../providers/admin_data_provider.dart';

class AdminPaymentsScreen extends StatelessWidget {
  const AdminPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AdminDataProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Card(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Payment ID')),
              DataColumn(label: Text('Order #')),
              DataColumn(label: Text('Customer')),
              DataColumn(label: Text('Amount')),
              DataColumn(label: Text('Method')),
              DataColumn(label: Text('Razorpay Payment ID')),
              DataColumn(label: Text('Verified')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Date')),
            ],
            rows: data.payments.map((p) {
              return DataRow(cells: [
                DataCell(Text(p.id)),
                DataCell(Text(p.orderNumber,
                    style: const TextStyle(fontWeight: FontWeight.w700))),
                DataCell(Text(p.userName)),
                DataCell(Text(AdminFormatters.currency(p.amount))),
                DataCell(Text(p.method)),
                DataCell(Text(p.razorpayPaymentId ?? '-')),
                DataCell(Icon(
                  p.signatureVerified
                      ? Icons.verified
                      : Icons.pending_outlined,
                  color: p.signatureVerified ? Colors.green : Colors.orange,
                )),
                DataCell(Text(p.status.toUpperCase())),
                DataCell(Text(AdminFormatters.dateTime(p.createdAt))),
              ]);
            }).toList(),
          ),
        ),
      ),
    );
  }
}
