import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/admin_formatters.dart';
import '../../providers/admin_data_provider.dart';

class AdminServicesScreen extends StatelessWidget {
  const AdminServicesScreen({super.key});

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
              DataColumn(label: Text('Ticket #')),
              DataColumn(label: Text('Customer')),
              DataColumn(label: Text('Service Type')),
              DataColumn(label: Text('Model')),
              DataColumn(label: Text('Preferred Slot')),
              DataColumn(label: Text('Technician')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Action')),
            ],
            rows: data.serviceRequests.map((req) {
              return DataRow(cells: [
                DataCell(Text(req.ticketNumber,
                    style: const TextStyle(fontWeight: FontWeight.w700))),
                DataCell(Text('${req.userName}\n${req.userPhone}')),
                DataCell(Text(req.serviceType)),
                DataCell(Text(req.productName)),
                DataCell(Text(
                    '${AdminFormatters.date(req.preferredDate)}\n${req.preferredSlot}')),
                DataCell(Text(req.assignedTechnician ?? 'Unassigned')),
                DataCell(Chip(
                  label: Text(ServiceStatus.label(req.status)),
                  backgroundColor: AdminFormatters.serviceColor(req.status)
                      .withValues(alpha: 0.14),
                  labelStyle: TextStyle(
                    color: AdminFormatters.serviceColor(req.status),
                    fontWeight: FontWeight.w700,
                  ),
                )),
                DataCell(
                  FilledButton.tonal(
                    onPressed: () => _openAssignDialog(context, data, req),
                    child: const Text('Update / Assign'),
                  ),
                ),
              ]);
            }).toList(),
          ),
        ),
      ),
    );
  }

  Future<void> _openAssignDialog(
    BuildContext context,
    AdminDataProvider data,
    ServiceRequestModel req,
  ) async {
    final techCtrl = TextEditingController(text: req.assignedTechnician ?? '');
    final phoneCtrl = TextEditingController(text: req.technicianPhone ?? '');
    String status = req.status;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Update ${req.ticketNumber}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: ServiceStatus.all
                  .map((s) => DropdownMenuItem(
                        value: s,
                        child: Text(ServiceStatus.label(s)),
                      ))
                  .toList(),
              onChanged: (v) => status = v!,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: techCtrl,
              decoration: const InputDecoration(labelText: 'Technician Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneCtrl,
              decoration: const InputDecoration(labelText: 'Technician Phone'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              await data.repo.updateServiceRequest(
                request: req,
                newStatus: status,
                technicianName: techCtrl.text.trim(),
                technicianPhone: phoneCtrl.text.trim(),
              );
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Save & Notify'),
          ),
        ],
      ),
    );
  }
}
