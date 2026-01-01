import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme.dart';
import '../services/mock_repository.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/menu_card.dart';
import 'catalog_screen.dart';
import 'cart_screen.dart';
import 'order_history_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  static const routeName = '/home';

  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final cart = Provider.of<CartProvider>(context);
    final repo = MockRepository();
    final menu = repo.getMenu();
    final bestSeller = menu.isNotEmpty ? menu.first : null;

    if (!auth.isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/login');
      });
      return const SizedBox();
    }

    return Scaffold(
      backgroundColor: AppTheme.cream,
      bottomNavigationBar: _bottomNav(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// HEADER
              Center(
                child: Column(
                  children: [
                    Image.asset('assets/logo.png', width: 120),
                    const SizedBox(height: 8),
                    const Text(
                      'KEBABKU',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.deepRed,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Rasakan Nikmatnya Kebab',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              /// BEST SELLER
              if (bestSeller != null) ...[
                const Text(
                  'Best Seller 🔥',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 250,
                  child: MenuCard(
                    menu: bestSeller,
                    onTap: () {},
                    onAdd: () => cart.add(bestSeller),
                  ),
                ),
                const SizedBox(height: 28),
              ],

              /// SEMUA MENU
              const Text(
                'Semua Kebab',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              SizedBox(
                height: 270,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: menu.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    return SizedBox(
                      width: 170,
                      child: MenuCard(
                        menu: menu[index],
                        onTap: () {},
                        onAdd: () => cart.add(menu[index]),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  BottomNavigationBar _bottomNav(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: 0,
      selectedItemColor: AppTheme.deepRed,
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        switch (index) {
          case 1:
            Navigator.pushNamed(context, CatalogScreen.routeName);
            break;
          case 2:
            Navigator.pushNamed(context, CartScreen.routeName);
            break;
          case 3:
            Navigator.pushNamed(context, OrderHistoryScreen.routeName);
            break;
          case 4:
            Navigator.pushNamed(context, ProfileScreen.routeName);
            break;
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(
          icon: Icon(Icons.restaurant_menu),
          label: 'Menu',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_cart),
          label: 'Keranjang',
        ),
        BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Riwayat'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
      ],
    );
  }
}
