import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/user_service.dart';
import '../theme.dart';
import 'home_screen.dart';
import 'catalog_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';

class OrderHistoryScreen extends StatefulWidget {
  static const routeName = '/order_history';
  const OrderHistoryScreen({Key? key}) : super(key: key);

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final UserService _userService = UserService();
  List<Map<String, dynamic>> _orders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!auth.isLoggedIn) return;

    setState(() => _loading = true);
    final orders = await _userService.getMyOrders(auth.userId!);
    setState(() {
      _orders = orders;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        title: const Text('Riwayat Pesanan'),
        backgroundColor: AppTheme.deepRed,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadOrders,
            tooltip: 'Refresh',
          ),
        ],
      ),
      bottomNavigationBar: _bottomNav(context),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadOrders,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _orders.isEmpty
                    ? _emptyState(context)
                    : ListView.builder(
                        itemCount: _orders.length,
                        itemBuilder: (ctx, i) {
                          final o = _orders[i];
                          final createdAt =
                              DateTime.tryParse(o['createdat'] ?? '') ??
                              DateTime.now();
                          final time =
                              '${createdAt.day}/${createdAt.month} ${createdAt.hour}:${createdAt.minute.toString().padLeft(2, '0')}';
                          final orderId =
                              o['_id']?.toString() ?? o['id']?.toString() ?? '';
                          final shortId = orderId.length > 6
                              ? orderId.substring(0, 6)
                              : orderId;

                          // Parse items count
                          int itemCount = 0;
                          try {
                            if (o['items'] is List) {
                              itemCount = (o['items'] as List).length;
                            } else if (o['items'] is String) {
                              final parsed = _parseItems(o['items']);
                              itemCount = parsed.length;
                            }
                          } catch (_) {}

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
                                          'Order #${shortId.toUpperCase()}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        time,
                                        style: const TextStyle(
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 12),

                                  // STATUS + ITEMS + OUTLET
                                  Row(
                                    children: [
                                      _statusBadge(o['status'] ?? 'pending'),
                                      const SizedBox(width: 12),
                                      Text(
                                        '$itemCount item',
                                        style: const TextStyle(
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ],
                                  ),

                                  if (o['outlet'] != null &&
                                      o['outlet'].toString().isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.store,
                                          size: 16,
                                          color: Colors.grey,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          o['outlet'],
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],

                                  const Divider(height: 24),

                                  // TOTAL
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Total',
                                        style: TextStyle(color: Colors.black54),
                                      ),
                                      Text(
                                        'Rp ${o['total'] ?? 0}',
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
            ),
    );
  }

  List<dynamic> _parseItems(String itemsJson) {
    try {
      // Simple JSON parse
      if (itemsJson.startsWith('[')) {
        return [];
      }
    } catch (_) {}
    return [];
  }

  // EMPTY STATE
  Widget _emptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.receipt_long, size: 64, color: Colors.black38),
          const SizedBox(height: 16),
          const Text(
            'Belum ada pesanan',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Yuk pesan kebab favoritmu!',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => Navigator.pushReplacementNamed(
              context,
              CatalogScreen.routeName,
            ),
            icon: const Icon(Icons.restaurant_menu),
            label: const Text('Lihat Menu'),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.deepRed),
          ),
        ],
      ),
    );
  }

  // STATUS BADGE
  Widget _statusBadge(String status) {
    Color bg;
    Color textColor;
    String text;
    IconData icon;

    switch (status) {
      case 'pending':
        bg = Colors.orange.shade100;
        textColor = Colors.orange.shade800;
        text = 'Menunggu';
        icon = Icons.pending_actions;
        break;
      case 'preparing':
        bg = Colors.blue.shade100;
        textColor = Colors.blue.shade800;
        text = 'Diproses';
        icon = Icons.kitchen;
        break;
      case 'ready':
        bg = Colors.purple.shade100;
        textColor = Colors.purple.shade800;
        text = 'Siap';
        icon = Icons.check_circle_outline;
        break;
      case 'completed':
        bg = Colors.green.shade100;
        textColor = Colors.green.shade800;
        text = 'Selesai';
        icon = Icons.done_all;
        break;
      case 'canceled':
        bg = Colors.red.shade100;
        textColor = Colors.red.shade800;
        text = 'Dibatalkan';
        icon = Icons.cancel;
        break;
      default:
        bg = Colors.grey.shade200;
        textColor = Colors.grey.shade800;
        text = status;
        icon = Icons.help;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: textColor,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // BOTTOM NAV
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
