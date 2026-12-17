import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_data_provider.dart';
import '../../widgets/dialogs/confirm_dialog.dart';

class AdminDealersScreen extends StatelessWidget {
  const AdminDealersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AdminDataProvider>();
    final dealers = data.dealers;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Dealers (${dealers.length}) • ${data.pendingDealers.length} Pending Approval',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          Card(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Business Name')),
                  DataColumn(label: Text('Contact')),
                  DataColumn(label: Text('GSTIN')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Actions')),
                ],
                rows: dealers.map((d) {
                  final status =
                      d.approvalStatus ?? DealerApprovalStatus.pending;
                  final color = status == DealerApprovalStatus.approved
                      ? Colors.green
                      : status == DealerApprovalStatus.rejected
                          ? Colors.red
                          : Colors.orange;
                  return DataRow(cells: [
                    DataCell(Text(d.businessName ?? d.name,
                        style: const TextStyle(fontWeight: FontWeight.w700))),
                    DataCell(Text('${d.name}\n${d.email}\n${d.phone}')),
                    DataCell(Text(d.gstNumber ?? '-')),
                    DataCell(Chip(
                      label: Text(status.toUpperCase()),
                      backgroundColor: color.withValues(alpha: 0.14),
                      labelStyle:
                          TextStyle(color: color, fontWeight: FontWeight.w700),
                    )),
                    DataCell(Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (status != DealerApprovalStatus.approved)
                          FilledButton(
                            onPressed: () async {
                              final ok = await showConfirmDialog(
                                context,
                                title: 'Approve Dealer',
                                message:
                                    'Approve ${d.businessName ?? d.name} for wholesale dealer pricing?',
                              );
                              if (ok) {
                                await data.repo.updateDealerApproval(
                                  dealer: d,
                                  status: DealerApprovalStatus.approved,
                                );
                              }
                            },
                            child: const Text('Approve'),
                          ),
                        const SizedBox(width: 8),
                        if (status != DealerApprovalStatus.rejected)
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red),
                            onPressed: () async {
                              final ok = await showConfirmDialog(
                                context,
                                title: 'Reject Dealer',
                                message:
                                    'Reject dealer application for ${d.businessName ?? d.name}?',
                                destructive: true,
                              );
                              if (ok) {
                                await data.repo.updateDealerApproval(
                                  dealer: d,
                                  status: DealerApprovalStatus.rejected,
                                );
                              }
                            },
                            child: const Text('Reject'),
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
