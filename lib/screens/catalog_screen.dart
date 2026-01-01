import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/mock_repository.dart';
import '../widgets/menu_card.dart';
import 'cart_screen.dart';
import '../providers/cart_provider.dart';
import 'menu_detail_screen.dart';
import 'home_screen.dart';
import 'order_history_screen.dart';
import 'profile_screen.dart';
import '../theme.dart';

class CatalogScreen extends StatelessWidget {
  static const routeName = '/catalog';
  final MockRepository repo;

  const CatalogScreen({Key? key, required this.repo}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final menu = repo.getMenu();
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        title: const Text('Katalog Kebab'),
        backgroundColor: AppTheme.deepRed,
        actions: [
          IconButton(
            onPressed: () =>
                Navigator.of(context).pushNamed(CartScreen.routeName),
            icon: const Icon(Icons.shopping_cart),
          ),
        ],
      ),

      // ✅ BOTTOM NAV SUDAH FIX (PUTIH + SHADOW)
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppTheme.deepRed,
          unselectedItemColor: Colors.grey,
          currentIndex: 1,
          onTap: (index) {
            switch (index) {
              case 0:
                Navigator.of(
                  context,
                ).pushReplacementNamed(HomeScreen.routeName);
                break;
              case 1:
                // sudah di katalog
                break;
              case 2:
                Navigator.of(
                  context,
                ).pushReplacementNamed(CartScreen.routeName);
                break;
              case 3:
                Navigator.of(
                  context,
                ).pushReplacementNamed(OrderHistoryScreen.routeName);
                break;
              case 4:
                Navigator.of(
                  context,
                ).pushReplacementNamed(ProfileScreen.routeName);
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
            BottomNavigationBarItem(
              icon: Icon(Icons.history),
              label: 'Riwayat',
            ),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
          ],
        ),
      ),

      // ✅ BODY RAPI + KONSISTEN WARNA
      body: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: menu.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (ctx, i) {
          final m = menu[i];
          return MenuCard(
            menu: m,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => MenuDetailScreen(menu: m)),
            ),
            onAdd: () => cart.add(m),
          );
        },
      ),
    );
  }
}
