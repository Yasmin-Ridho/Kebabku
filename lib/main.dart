import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:device_preview/device_preview.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'services/mock_repository.dart';
import 'services/notification_service.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/order_provider.dart';
import 'screens/catalog_screen.dart';
import 'screens/home_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/order_history_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/admin/menu_management_screen.dart';
import 'screens/admin/orders_management_screen.dart';
import 'screens/admin/outlet_management_screen.dart';
import 'screens/admin/dashboard_admin.dart';
import 'screens/admin/admin_login_screen.dart';

void main() {
  final repo = MockRepository();
  final notification = NotificationService();
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => MyApp(repo: repo, notification: notification),
    ),
  );
}

class MyApp extends StatelessWidget {
  final MockRepository repo;
  final NotificationService notification;
  const MyApp({super.key, required this.repo, required this.notification});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider(repo: repo)),
        Provider(create: (_) => repo),
        Provider(create: (_) => notification),
      ],
      child: MaterialApp(
        title: 'Kebab App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        // splash screen first
        initialRoute: SplashScreen.routeName,
        // Use DevicePreview when available to simulate devices. DevicePreview provides
        // its own builder via DevicePreview.appBuilder and exposes locale/mediaQuery.
        useInheritedMediaQuery: true,
        locale: DevicePreview.locale(context),
        builder: (context, child) {
          // Keep DevicePreview.appBuilder but also center the app within a narrow column
          final built = DevicePreview.appBuilder(context, child);
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: built,
            ),
          );
        },
        routes: {
          SplashScreen.routeName: (ctx) => const SplashScreen(),
          HomeScreen.routeName: (ctx) => const HomeScreen(),
          CatalogScreen.routeName: (ctx) => const CatalogScreen(),
          CartScreen.routeName: (ctx) => const CartScreen(),
          CheckoutScreen.routeName: (ctx) => const CheckoutScreen(),
          LoginScreen.routeName: (ctx) => const LoginScreen(),
          RegisterScreen.routeName: (ctx) => const RegisterScreen(),
          OrderHistoryScreen.routeName: (ctx) => const OrderHistoryScreen(),
          ProfileScreen.routeName: (ctx) => const ProfileScreen(),
          // Admin Routes
          MenuManagementScreen.routeName: (ctx) => const MenuManagementScreen(),
          OrdersManagementScreen.routeName: (ctx) =>
              const OrdersManagementScreen(),
          OutletManagementScreen.routeName: (ctx) =>
              const OutletManagementScreen(),
          AdminDashboard.routeName: (ctx) => const AdminDashboard(),
          AdminLoginScreen.routeName: (ctx) => const AdminLoginScreen(),
        },
      ),
    );
  }
}
