import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/routes/admin_router.dart';
import 'core/theme/admin_theme.dart';
import 'core/utils/web_url_strategy_stub.dart'
    if (dart.library.js_interop) 'core/utils/web_url_strategy_web.dart';
import 'firebase_options.dart';
import 'providers/admin_auth_provider.dart';
import 'providers/admin_data_provider.dart';
import 'providers/admin_theme_provider.dart';
import 'repositories/admin_firestore_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureUrlStrategy();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final themeProvider = AdminThemeProvider();
  await themeProvider.load();

  final repo = AdminFirestoreRepository();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AdminThemeProvider>.value(value: themeProvider),
        ChangeNotifierProvider<AdminAuthProvider>(
          create: (_) => AdminAuthProvider(),
        ),
        ChangeNotifierProvider<AdminDataProvider>(
          create: (_) => AdminDataProvider(repo),
        ),
      ],
      child: const AquaPureAdminApp(),
    ),
  );
}

class AquaPureAdminApp extends StatelessWidget {
  const AquaPureAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AdminAuthProvider>();
    final theme = context.watch<AdminThemeProvider>();

    return MaterialApp.router(
      title: 'AquaPure Admin Dashboard',
      debugShowCheckedModeBanner: false,
      theme: AdminTheme.light,
      darkTheme: AdminTheme.dark,
      themeMode: theme.themeMode,
      routerConfig: AdminRouter.create(auth),
    );
  }
}
