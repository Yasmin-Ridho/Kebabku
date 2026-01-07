import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/menu_item.dart';
import '../providers/cart_provider.dart';
import '../theme.dart';
import 'home_screen.dart';
import 'catalog_screen.dart';
import 'cart_screen.dart';
import 'order_history_screen.dart';
import 'profile_screen.dart';

class MenuDetailScreen extends StatefulWidget {
  final MenuItemModel menu;
  const MenuDetailScreen({Key? key, required this.menu}) : super(key: key);

  @override
  State<MenuDetailScreen> createState() => _MenuDetailScreenState();
}

class _MenuDetailScreenState extends State<MenuDetailScreen> {
  int qty = 1;

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        backgroundColor: AppTheme.deepRed,
        title: Text(widget.menu.name),
      ),
      bottomNavigationBar: _bottomNav(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🍢 IMAGE dari GoCloud
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 220,
                width: double.infinity,
                color: Colors.grey[200],
                child: widget.menu.imageUrl.isNotEmpty
                    ? Image.network(
                        widget.menu.imageUrl,
                        height: 220,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, err, stack) => _imagePlaceholder(),
                        loadingBuilder: (ctx, child, progress) {
                          if (progress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: progress.expectedTotalBytes != null
                                  ? progress.cumulativeBytesLoaded /
                                        progress.expectedTotalBytes!
                                  : null,
                            ),
                          );
                        },
                      )
                    : _imagePlaceholder(),
              ),
            ),

            const SizedBox(height: 20),

            // 📝 TITLE
            Text(
              widget.menu.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            // 📖 DESC
            Text(
              widget.menu.description,
              style: const TextStyle(color: Colors.black54),
            ),

            const SizedBox(height: 16),

            // 💰 PRICE
            Text(
              'Rp ${widget.menu.price.toStringAsFixed(0)}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.deepRed,
              ),
            ),

            const SizedBox(height: 24),

            // ➕➖ QTY
            Row(
              children: [
                _qtyButton(
                  icon: Icons.remove,
                  onTap: () => setState(() => qty = qty > 1 ? qty - 1 : 1),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    qty.toString(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _qtyButton(icon: Icons.add, onTap: () => setState(() => qty++)),
              ],
            ),

            const SizedBox(height: 32),

            // 🛒 ADD TO CART
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  cart.add(widget.menu, qty: qty);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Ditambahkan ke keranjang')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.deepRed,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Tambah ke Keranjang',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ➕➖ BUTTON
  Widget _qtyButton({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.deepRed),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppTheme.deepRed),
      ),
    );
  }

  // ⬇️ BOTTOM NAV
  BottomNavigationBar _bottomNav(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: 1,
      selectedItemColor: AppTheme.deepRed,
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        switch (index) {
          case 0:
            Navigator.of(context).pushReplacementNamed(HomeScreen.routeName);
            break;
          case 1:
            Navigator.of(context).pushReplacementNamed(CatalogScreen.routeName);
            break;
          case 2:
            Navigator.of(context).pushReplacementNamed(CartScreen.routeName);
            break;
          case 3:
            Navigator.of(
              context,
            ).pushReplacementNamed(OrderHistoryScreen.routeName);
            break;
          case 4:
            Navigator.of(context).pushReplacementNamed(ProfileScreen.routeName);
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

  Widget _imagePlaceholder() {
    return Container(
      height: 220,
      width: double.infinity,
      color: Colors.grey[200],
      child: const Center(
        child: Icon(Icons.fastfood, size: 64, color: Colors.grey),
      ),
    );
  }
}
