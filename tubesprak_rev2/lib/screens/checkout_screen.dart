import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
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
  bool _pickup = false;
  String _selectedOutlet = 'Outlet A';
  String _paymentMethod = 'Cash';
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final auth = Provider.of<AuthProvider>(context);
    final orderProv = Provider.of<OrderProvider>(context, listen: false);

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
            // PICKUP / DELIVERY
            _section(
              title: 'Metode Pengambilan',
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Pick-up di outlet'),
                    value: _pickup,
                    activeColor: AppTheme.deepRed,
                    onChanged: (v) => setState(() => _pickup = v),
                  ),
                  if (_pickup)
                    DropdownButtonFormField<String>(
                      value: _selectedOutlet,
                      decoration: const InputDecoration(
                        labelText: 'Pilih Outlet',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Outlet A',
                          child: Text('Outlet A'),
                        ),
                        DropdownMenuItem(
                          value: 'Outlet B',
                          child: Text('Outlet B'),
                        ),
                      ],
                      onChanged: (v) => setState(() => _selectedOutlet = v!),
                    ),
                ],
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
                onPressed: _loading
                    ? null
                    : () async {
                        if (!auth.isLoggedIn) {
                          Navigator.of(context).pushNamed('/login');
                          return;
                        }

                        setState(() => _loading = true);

                        orderProv.createOrder(
                          userId: auth.userId!,
                          items: cart.items,
                          isPickup: _pickup,
                          outlet: _selectedOutlet,
                        );

                        await Future.delayed(const Duration(milliseconds: 600));

                        cart.clear();
                        setState(() => _loading = false);

                        Navigator.of(
                          context,
                        ).pushReplacementNamed(OrderHistoryScreen.routeName);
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
