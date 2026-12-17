import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../screens/authentication/login_screen.dart';
import '../../screens/authentication/register_screen.dart';
import '../../screens/cart/cart_screen.dart';
import '../../screens/checkout/checkout_screen.dart';
import '../../screens/customer/customer_shell_screen.dart';
import '../../screens/dealer/dealer_dashboard_screen.dart';
import '../../screens/onboarding/onboarding_screen.dart';
import '../../screens/orders/order_detail_screen.dart';
import '../../screens/orders/orders_screen.dart';
import '../../screens/products/product_detail_screen.dart';
import '../../screens/products/product_list_screen.dart';
import '../../screens/profile/notifications_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/services/my_services_screen.dart';
import '../../screens/services/service_booking_screen.dart';
import '../../screens/splash/splash_screen.dart';

class AppRouter {
  static GoRouter createRouter(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: '/',
      refreshListenable: authProvider,
      routes: [
        GoRoute(path: '/', builder: (_, _) => const SplashScreen()),
        GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
        GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
        GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
        GoRoute(path: '/home', builder: (_, _) => const CustomerShellScreen()),
        GoRoute(
            path: '/dealer', builder: (_, _) => const DealerDashboardScreen()),
        GoRoute(
            path: '/products', builder: (_, _) => const ProductListScreen()),
        GoRoute(
          path: '/product/:id',
          builder: (_, state) =>
              ProductDetailScreen(productId: state.pathParameters['id'] ?? ''),
        ),
        GoRoute(path: '/cart', builder: (_, _) => const CartScreen()),
        GoRoute(path: '/checkout', builder: (_, _) => const CheckoutScreen()),
        GoRoute(path: '/orders', builder: (_, _) => const OrdersScreen()),
        GoRoute(
          path: '/order/:id',
          builder: (_, state) =>
              OrderDetailScreen(orderId: state.pathParameters['id'] ?? ''),
        ),
        GoRoute(path: '/services', builder: (_, _) => const MyServicesScreen()),
        GoRoute(
            path: '/book-service',
            builder: (_, _) => const ServiceBookingScreen()),
        GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
        GoRoute(
            path: '/notifications',
            builder: (_, _) => const NotificationsScreen()),
      ],
    );
  }
}
