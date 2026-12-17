import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/formatters.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/empty_state.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: provider.notifications.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.notifications_none_rounded,
              title: 'No notifications yet',
              subtitle:
                  'Order status updates, dealer approvals, and service alerts appear here in real time.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: provider.notifications.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = provider.notifications[index];
                return Card(
                  color: item.isRead
                      ? null
                      : Theme.of(context)
                          .colorScheme
                          .primaryContainer
                          .withValues(alpha: 0.35),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Icon(
                        item.type == 'order'
                            ? Icons.local_shipping_outlined
                            : item.type == 'service'
                                ? Icons.build_outlined
                                : Icons.notifications_active_outlined,
                      ),
                    ),
                    title: Text(
                      item.title,
                      style: TextStyle(
                        fontWeight:
                            item.isRead ? FontWeight.w600 : FontWeight.w800,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(item.body),
                        const SizedBox(height: 4),
                        Text(
                          Formatters.dateTime(item.createdAt),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    onTap: () {
                      if (!item.isRead) {
                        provider.markAsRead(item.id);
                      }
                    },
                  ),
                );
              },
            ),
    );
  }
}
