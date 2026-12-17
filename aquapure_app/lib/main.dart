import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/routes/app_router.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/order_provider.dart';
import 'providers/product_provider.dart';
import 'providers/service_provider.dart';
import 'providers/theme_provider.dart';
import 'repositories/order_repository.dart';
import 'repositories/product_repository.dart';
import 'repositories/service_request_repository.dart';
import 'repositories/user_repository.dart';
import 'services/firebase_auth_service.dart';
import 'services/firestore_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final notificationService = NotificationService();
  await notificationService.initialize();

  final firestoreService = FirestoreService();
  final authService = FirebaseAuthService();

  final userRepo = UserRepository(firestoreService);
  final productRepo = ProductRepository(firestoreService);
  final orderRepo = OrderRepository(firestoreService);
  final serviceRepo = ServiceRequestRepository(firestoreService);

  final themeProvider = ThemeProvider();
  await themeProvider.loadTheme();

  final cartProvider = CartProvider();
  await cartProvider.loadCart();

  runApp(
    MultiProvider(
      providers: [
        Provider<FirestoreService>.value(value: firestoreService),
        Provider<OrderRepository>.value(value: orderRepo),
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ChangeNotifierProvider<CartProvider>.value(value: cartProvider),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(
            authService,
            userRepo,
            notificationService,
          ),
        ),
        ChangeNotifierProvider<ProductProvider>(
          create: (_) => ProductProvider(productRepo),
        ),
        ChangeNotifierProxyProvider<AuthProvider, OrderProvider>(
          create: (_) => OrderProvider(orderRepo),
          update: (_, auth, orderProv) {
            orderProv!.bindUser(auth.currentUser?.id);
            return orderProv;
          },
        ),
        ChangeNotifierProxyProvider<AuthProvider, ServiceProvider>(
          create: (_) => ServiceProvider(serviceRepo),
          update: (_, auth, serviceProv) {
            serviceProv!.bindUser(auth.currentUser?.id);
            return serviceProv;
          },
        ),
        ChangeNotifierProxyProvider<AuthProvider, NotificationProvider>(
          create: (_) => NotificationProvider(userRepo, notificationService),
          update: (_, auth, notifProv) {
            notifProv!.bindUser(auth.currentUser?.id);
            return notifProv;
          },
        ),
      ],
      child: const AquaPureApp(),
    ),
  );
}

class AquaPureApp extends StatelessWidget {
  const AquaPureApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final theme = context.watch<ThemeProvider>();

    return MaterialApp.router(
      title: 'AquaPure',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: theme.themeMode,
      routerConfig: AppRouter.createRouter(auth),
    );
  }
}
