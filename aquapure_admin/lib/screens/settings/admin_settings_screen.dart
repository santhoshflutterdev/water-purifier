import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_auth_provider.dart';
import '../../providers/admin_theme_provider.dart';

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AdminAuthProvider>();
    final themeProv = context.watch<AdminThemeProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.admin_panel_settings_outlined),
                title: Text(auth.adminUser?.name ?? 'Administrator'),
                subtitle: Text(auth.adminUser?.email ?? ''),
              ),
              const Divider(height: 1),
              SwitchListTile(
                value: themeProv.isDark,
                onChanged: (_) => themeProv.toggle(),
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('Dark Mode'),
                subtitle: const Text('Switch between light and dark SaaS themes'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text('Sign Out',
                    style: TextStyle(color: Colors.red)),
                onTap: () async {
                  await auth.signOut();
                  if (!context.mounted) return;
                  context.go('/login');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
