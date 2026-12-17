import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/admin_formatters.dart';
import '../../providers/admin_data_provider.dart';

class AdminNotificationsScreen extends StatefulWidget {
  const AdminNotificationsScreen({super.key});

  @override
  State<AdminNotificationsScreen> createState() =>
      _AdminNotificationsScreenState();
}

class _AdminNotificationsScreenState extends State<AdminNotificationsScreen> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  String _selectedUserId = 'broadcast_all';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AdminDataProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Send Real-Time Notification',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedUserId,
                    decoration: const InputDecoration(labelText: 'Recipient'),
                    items: [
                      const DropdownMenuItem(
                        value: 'broadcast_all',
                        child: Text('All Users (Broadcast)'),
                      ),
                      ...data.users.map((u) => DropdownMenuItem(
                            value: u.id,
                            child: Text('${u.name} (${u.role})'),
                          )),
                    ],
                    onChanged: (v) => setState(() => _selectedUserId = v!),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _titleCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Notification Title'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _bodyCtrl,
                    maxLines: 2,
                    decoration:
                        const InputDecoration(labelText: 'Message Body'),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () async {
                      if (_titleCtrl.text.trim().isEmpty ||
                          _bodyCtrl.text.trim().isEmpty) {
                        return;
                      }
                      await data.repo.sendNotification(
                        userId: _selectedUserId,
                        title: _titleCtrl.text.trim(),
                        body: _bodyCtrl.text.trim(),
                        targetRole:
                            _selectedUserId == 'broadcast_all' ? 'all' : 'user',
                      );
                      _titleCtrl.clear();
                      _bodyCtrl.clear();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Notification sent!')),
                      );
                    },
                    icon: const Icon(Icons.send_rounded),
                    label: const Text('Send Notification'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: data.notifications.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final n = data.notifications[i];
                return ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: Text(n.title,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(n.body),
                  trailing: Text(AdminFormatters.dateTime(n.createdAt)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
