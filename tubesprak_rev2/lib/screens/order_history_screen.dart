import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/order_provider.dart';
import '../providers/auth_provider.dart';
import '../models/order.dart';
import '../theme.dart';
import 'home_screen.dart';
import 'catalog_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';

class OrderHistoryScreen extends StatelessWidget {
  static const routeName = '/order_history';
  const OrderHistoryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final orders = Provider.of<OrderProvider>(context).orders;

    final myOrders = auth.isLoggedIn
        ? orders.where((o) => o.userId == auth.userId).toList()
        : [];

    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        title: const Text('Riwayat Pesanan'),
        backgroundColor: AppTheme.deepRed,
      ),
      bottomNavigationBar: _bottomNav(context),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: myOrders.isEmpty
            ? _emptyState(context)
            : ListView.builder(
                itemCount: myOrders.length,
                itemBuilder: (ctx, i) {
                  final o = myOrders[i];
                  final time =
                      '${o.createdAt.hour}:${o.createdAt.minute.toString().padLeft(2, '0')}';

                  return Card(
                    elevation: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // HEADER
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Order #${o.id.substring(0, 6).toUpperCase()}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              Text(
                                time,
                                style: const TextStyle(color: Colors.black54),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // STATUS + ITEMS
                          Row(
                            children: [
                              _statusBadge(o.status),
                              const SizedBox(width: 12),
                              Text(
                                '${o.items.length} item',
                                style: const TextStyle(color: Colors.black54),
                              ),
                            ],
                          ),

                          const Divider(height: 24),

                          // TOTAL
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total',
                                style: TextStyle(color: Colors.black54),
                              ),
                              Text(
                                'Rp ${o.total.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.deepRed,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  // ⬇️ EMPTY STATE
  Widget _emptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.receipt_long, size: 64, color: Colors.black38),
          SizedBox(height: 16),
          Text(
            'Belum ada pesanan',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Yuk pesan kebab favoritmu!',
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }

  // 🟢🟡🔴 STATUS BADGE
  Widget _statusBadge(OrderStatus status) {
    Color bg;
    String text;

    switch (status) {
      case OrderStatus.pending:
        bg = Colors.orange.shade100;
        text = 'Menunggu';
        break;
      case OrderStatus.preparing:
        bg = Colors.amber.shade100;
        text = 'Diproses';
        break;
      case OrderStatus.ready:
        bg = Colors.green.shade100;
        text = 'Siap';
        break;
      case OrderStatus.completed:
        bg = Colors.grey.shade300;
        text = 'Selesai';
        break;
      default:
        bg = Colors.red.shade100;
        text = 'Dibatalkan';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }

  // ⬇️ BOTTOM NAV
  BottomNavigationBar _bottomNav(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: 3,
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
}
