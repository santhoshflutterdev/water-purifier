import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdminNavItem {
  final String route;
  final String label;
  final IconData icon;

  const AdminNavItem(this.route, this.label, this.icon);
}

const List<AdminNavItem> adminNavItems = [
  AdminNavItem('/dashboard', 'Dashboard', Icons.dashboard_outlined),
  AdminNavItem('/products', 'Products', Icons.water_drop_outlined),
  AdminNavItem('/categories', 'Categories', Icons.category_outlined),
  AdminNavItem('/inventory', 'Inventory', Icons.inventory_2_outlined),
  AdminNavItem('/orders', 'Orders', Icons.receipt_long_outlined),
  AdminNavItem('/dealers', 'Dealers', Icons.storefront_outlined),
  AdminNavItem('/customers', 'Customers', Icons.people_outline),
  AdminNavItem('/services', 'Service Requests', Icons.build_outlined),
  AdminNavItem('/payments', 'Payments', Icons.payments_outlined),
  AdminNavItem('/notifications', 'Notifications', Icons.notifications_outlined),
  AdminNavItem('/settings', 'Settings', Icons.settings_outlined),
];

class AdminSidebar extends StatelessWidget {
  final String currentRoute;
  final bool extended;
  final VoidCallback onToggle;

  const AdminSidebar({
    super.key,
    required this.currentRoute,
    required this.extended,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final selectedIndex = adminNavItems.indexWhere(
      (item) => currentRoute.startsWith(item.route),
    );

    return NavigationRail(
      extended: extended,
      selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
      onDestinationSelected: (i) => context.go(adminNavItems[i].route),
      leading: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.water_drop_rounded,
              color: Theme.of(context).colorScheme.primary,
              size: 28,
            ),
            if (extended) ...[
              const SizedBox(width: 8),
              Text(
                'AquaPure Admin',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
            IconButton(
              icon: Icon(extended ? Icons.menu_open : Icons.menu),
              onPressed: onToggle,
              tooltip: 'Toggle Sidebar',
            ),
          ],
        ),
      ),
      destinations: adminNavItems
          .map(
            (e) => NavigationRailDestination(
              icon: Icon(e.icon),
              label: Text(e.label),
            ),
          )
          .toList(),
    );
  }
}
