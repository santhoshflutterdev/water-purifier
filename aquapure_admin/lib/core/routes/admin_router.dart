import 'package:go_router/go_router.dart';
import '../../providers/admin_auth_provider.dart';
import '../../screens/authentication/admin_login_screen.dart';
import '../../screens/categories/admin_categories_screen.dart';
import '../../screens/customers/admin_customers_screen.dart';
import '../../screens/dashboard/admin_shell.dart';
import '../../screens/dashboard/dashboard_screen.dart';
import '../../screens/dealers/admin_dealers_screen.dart';
import '../../screens/notifications/admin_notifications_screen.dart';
import '../../screens/orders/admin_orders_screen.dart';
import '../../screens/payments/admin_payments_screen.dart';
import '../../screens/products/admin_inventory_screen.dart';
import '../../screens/products/admin_products_screen.dart';
import '../../screens/service_requests/admin_services_screen.dart';
import '../../screens/settings/admin_settings_screen.dart';

class AdminRouter {
  static GoRouter create(AdminAuthProvider auth) {
    return GoRouter(
      initialLocation: '/dashboard',
      refreshListenable: auth,
      redirect: (context, state) {
        if (!auth.isInitialized) return null;
        final loggedIn = auth.isAuthenticated;
        final isLogin = state.matchedLocation == '/login';
        if (!loggedIn && !isLogin) return '/login';
        if (loggedIn && isLogin) return '/dashboard';
        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (_, _) => const AdminLoginScreen(),
        ),
        ShellRoute(
          builder: (context, state, child) {
            final loc = state.matchedLocation;
            return AdminShell(
              currentRoute: loc,
              title: _titleForRoute(loc),
              child: child,
            );
          },
          routes: [
            GoRoute(
                path: '/dashboard', builder: (_, _) => const DashboardScreen()),
            GoRoute(
                path: '/products',
                builder: (_, _) => const AdminProductsScreen()),
            GoRoute(
                path: '/categories',
                builder: (_, _) => const AdminCategoriesScreen()),
            GoRoute(
                path: '/inventory',
                builder: (_, _) => const AdminInventoryScreen()),
            GoRoute(
                path: '/orders', builder: (_, _) => const AdminOrdersScreen()),
            GoRoute(
                path: '/dealers', builder: (_, _) => const AdminDealersScreen()),
            GoRoute(
                path: '/customers',
                builder: (_, _) => const AdminCustomersScreen()),
            GoRoute(
                path: '/services',
                builder: (_, _) => const AdminServicesScreen()),
            GoRoute(
                path: '/payments',
                builder: (_, _) => const AdminPaymentsScreen()),
            GoRoute(
                path: '/notifications',
                builder: (_, _) => const AdminNotificationsScreen()),
            GoRoute(
                path: '/settings',
                builder: (_, _) => const AdminSettingsScreen()),
          ],
        ),
      ],
    );
  }

  static String _titleForRoute(String route) {
    if (route.startsWith('/products')) return 'Product Management';
    if (route.startsWith('/categories')) return 'Category Management';
    if (route.startsWith('/inventory')) return 'Inventory Management';
    if (route.startsWith('/orders')) return 'Order Management';
    if (route.startsWith('/dealers')) return 'Dealer Approvals';
    if (route.startsWith('/customers')) return 'Customer Management';
    if (route.startsWith('/services')) return 'Service Requests';
    if (route.startsWith('/payments')) return 'Payment History';
    if (route.startsWith('/notifications')) return 'Notification Center';
    if (route.startsWith('/settings')) return 'Settings';
    return 'Dashboard Overview';
  }
}
