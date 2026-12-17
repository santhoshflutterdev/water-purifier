import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_auth_provider.dart';
import '../../providers/admin_theme_provider.dart';

class AdminNavbar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showMenuButton;
  final VoidCallback? onMenuTap;

  const AdminNavbar({
    super.key,
    required this.title,
    this.showMenuButton = false,
    this.onMenuTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AdminAuthProvider>();
    final themeProv = context.watch<AdminThemeProvider>();

    return AppBar(
      automaticallyImplyLeading: false,
      leading: showMenuButton
          ? IconButton(icon: const Icon(Icons.menu), onPressed: onMenuTap)
          : null,
      title: Row(
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, size: 8, color: Colors.green),
                SizedBox(width: 6),
                Text(
                  'Live Firestore Sync',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Toggle Dark Mode',
          icon: Icon(
            themeProv.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
          onPressed: themeProv.toggle,
        ),
        const SizedBox(width: 8),
        Chip(
          avatar: const Icon(Icons.admin_panel_settings_outlined, size: 18),
          label: Text(auth.adminUser?.name ?? 'Admin'),
        ),
        const SizedBox(width: 8),
        IconButton(
          tooltip: 'Sign Out',
          icon: const Icon(Icons.logout_rounded),
          onPressed: () async {
            await auth.signOut();
            if (!context.mounted) return;
            context.go('/login');
          },
        ),
        const SizedBox(width: 12),
      ],
    );
  }
}
