import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme.dart';

class AdminDashboard extends StatelessWidget {
  static const routeName = '/admin/dashboard';
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    // 🚫 SECURITY CHECK
    if (!auth.isLoggedIn || !auth.isAdmin) {
      return const Scaffold(body: Center(child: Text('Akses ditolak')));
    }

    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
        backgroundColor: AppTheme.deepRed,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _AdminCard(
              icon: Icons.restaurant_menu,
              title: 'Manajemen Menu',
              onTap: () {
                Navigator.pushNamed(context, '/admin/menu');
              },
            ),
            const SizedBox(height: 16),
            _AdminCard(
              icon: Icons.receipt_long,
              title: 'Manajemen Pesanan',
              onTap: () {
                Navigator.pushNamed(context, '/admin/orders');
              },
            ),
            const Spacer(),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              onPressed: () {
                auth.logout();
                Navigator.pushReplacementNamed(context, '/login');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _AdminCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: ListTile(
        leading: Icon(icon, size: 32, color: AppTheme.deepRed),
        title: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }
}
