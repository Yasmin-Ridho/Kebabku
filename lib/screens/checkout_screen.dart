import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../services/admin_service.dart';
import '../theme.dart';
import 'home_screen.dart';
import 'catalog_screen.dart';
import 'cart_screen.dart';
import 'order_history_screen.dart';
import 'profile_screen.dart';

class CheckoutScreen extends StatefulWidget {
  static const routeName = '/checkout';
  const CheckoutScreen({Key? key}) : super(key: key);

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final AdminService _adminService = AdminService();

  final bool _pickup = true;
  String? _selectedOutletId;
  String? _selectedOutletName;
  String _paymentMethod = 'Cash';
  bool _loading = false;
  bool _loadingOutlets = true;
  List<Map<String, dynamic>> _outlets = [];

  @override
  void initState() {
    super.initState();
    _loadOutlets();
  }

  Future<void> _loadOutlets() async {
    final outlets = await _adminService.getAllOutlets();
    setState(() {
      _outlets = outlets;
      _loadingOutlets = false;
      if (_outlets.isNotEmpty) {
        _selectedOutletId = _outlets[0]['id']?.toString();
        _selectedOutletName = _outlets[0]['name']?.toString();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: AppTheme.deepRed,
      ),
      bottomNavigationBar: _bottomNav(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // PICKUP - Dynamic Outlets from GoCloud
            _section(
              title: '🏪 Pilih Outlet',
              child: _loadingOutlets
                  ? const Center(child: CircularProgressIndicator())
                  : _outlets.isEmpty
                  ? const Text('Tidak ada outlet tersedia')
                  : DropdownButtonFormField<String>(
                      value: _selectedOutletId,
                      decoration: const InputDecoration(
                        labelText: 'Pilih Outlet Pengambilan',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.store),
                      ),
                      items: _outlets.map((outlet) {
                        return DropdownMenuItem<String>(
                          value: outlet['id']?.toString(),
                          child: Text(outlet['name'] ?? 'Unnamed'),
                        );
                      }).toList(),
                      onChanged: (v) {
                        final outlet = _outlets.firstWhere(
                          (o) => o['id']?.toString() == v,
                          orElse: () => {},
                        );
                        setState(() {
                          _selectedOutletId = v;
                          _selectedOutletName = outlet['name']?.toString();
                        });
                      },
                    ),
            ),

            const SizedBox(height: 16),

            // PAYMENT
            _section(
              title: 'Metode Pembayaran',
              child: DropdownButtonFormField<String>(
                value: _paymentMethod,
                decoration: const InputDecoration(
                  labelText: 'Pilih Metode',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Cash', child: Text('Cash')),
                  DropdownMenuItem(value: 'Transfer', child: Text('Transfer')),
                ],
                onChanged: (v) => setState(() => _paymentMethod = v!),
              ),
            ),

            const SizedBox(height: 16),

            // TOTAL
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Pembayaran',
                      style: TextStyle(fontSize: 16),
                    ),
                    Text(
                      'Rp ${cart.total.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.deepRed,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // PLACE ORDER
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.deepRed,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _loading || _selectedOutletId == null
                    ? null
                    : () async {
                        if (!auth.isLoggedIn) {
                          Navigator.of(context).pushNamed('/login');
                          return;
                        }

                        setState(() => _loading = true);

                        // 🏪 Convert cart items to Map for GoCloud
                        final itemsJson = cart.items
                            .map(
                              (item) => {
                                'menuId': item.menu.id,
                                'name': item.menu.name,
                                'price': item.menu.price,
                                'quantity': item.quantity,
                                'total': item.total,
                              },
                            )
                            .toList();

                        // 📤 Save to GoCloud with outlet_id
                        final success = await _adminService.createOrder(
                          userId: auth.userId!,
                          items: itemsJson,
                          total: cart.total,
                          isPickup: true,
                          outlet: _selectedOutletName ?? '',
                          outletId: _selectedOutletId,
                        );

                        if (success) {
                          cart.clear();
                          setState(() => _loading = false);

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Pesanan berhasil dibuat!'),
                              backgroundColor: Colors.green,
                            ),
                          );

                          Navigator.of(
                            context,
                          ).pushReplacementNamed(OrderHistoryScreen.routeName);
                        } else {
                          setState(() => _loading = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Gagal membuat pesanan'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                child: _loading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Buat Pesanan',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🧱 SECTION WRAPPER
  Widget _section({required String title, required Widget child}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  // ⬇️ BOTTOM NAV
  BottomNavigationBar _bottomNav(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: 2,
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
}
