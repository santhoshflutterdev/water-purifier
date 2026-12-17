import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/utils/formatters.dart';
import '../../providers/service_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_badge.dart';

class MyServicesScreen extends StatelessWidget {
  const MyServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final serviceProvider = context.watch<ServiceProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Service & AMC')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/book-service'),
        icon: const Icon(Icons.add),
        label: const Text('Book Service'),
      ),
      body: serviceProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : serviceProvider.requests.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.build_circle_outlined,
                  title: 'No service requests',
                  subtitle:
                      'Book installation, filter replacement, AMC, or water TDS testing.',
                  action: FilledButton(
                    onPressed: () => context.push('/book-service'),
                    child: const Text('Book Technician'),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: serviceProvider.requests.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final req = serviceProvider.requests[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  req.ticketNumber,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800),
                                ),
                                StatusBadge(
                                  label: ServiceStatus.label(req.status),
                                  color:
                                      Formatters.serviceStatusColor(req.status),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${req.serviceType} • ${req.productName}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Scheduled: ${Formatters.date(req.preferredDate)} (${req.preferredSlot})',
                            ),
                            if (req.assignedTechnician != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Technician: ${req.assignedTechnician} (${req.technicianPhone ?? ''})',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
