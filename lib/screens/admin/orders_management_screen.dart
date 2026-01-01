import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/mock_repository.dart';
import '../../models/order.dart';
import '../../providers/auth_provider.dart';
import '../../theme.dart';

class OrdersManagementScreen extends StatefulWidget {
  static const routeName = '/admin/orders';
  final MockRepository repo;

  const OrdersManagementScreen({Key? key, required this.repo})
    : super(key: key);

  @override
  State<OrdersManagementScreen> createState() => _OrdersManagementScreenState();
}

class _OrdersManagementScreenState extends State<OrdersManagementScreen> {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    // 🚫 BUKAN ADMIN
    if (!auth.isLoggedIn || !auth.isAdmin) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Manajemen Pesanan'),
          backgroundColor: AppTheme.deepRed,
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Akses ditolak',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, '/login'),
                child: const Text('Login'),
              ),
            ],
          ),
        ),
      );
    }

    final orders = widget.repo.getOrders();

    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        title: const Text('Manajemen Pesanan (Admin)'),
        backgroundColor: AppTheme.deepRed,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/admin/dashboard');
          },
        ),
      ),

      // ✅ BODY ADMIN
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: orders.isEmpty
            ? const Center(
                child: Text(
                  'Belum ada pesanan',
                  style: TextStyle(fontSize: 16),
                ),
              )
            : ListView.builder(
                itemCount: orders.length,
                itemBuilder: (ctx, i) {
                  final OrderModel o = orders[i];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Order #${o.id.substring(0, 6)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              Chip(
                                label: Text(o.status.name),
                                backgroundColor: AppTheme.cream,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('User: ${o.userId}'),
                          Text(
                            'Total: Rp ${o.total.toStringAsFixed(0)}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 12),

                          // 🔄 UPDATE STATUS DROPDOWN
                          Row(
                            children: [
                              const Text(
                                'Status:',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(width: 12),
                              DropdownButton<OrderStatus>(
                                value: o.status,
                                items: OrderStatus.values.map((s) {
                                  return DropdownMenuItem<OrderStatus>(
                                    value: s,
                                    child: Text(s.name),
                                  );
                                }).toList(),
                                onChanged: (newStatus) {
                                  if (newStatus != null) {
                                    widget.repo.updateOrderStatus(
                                      o.id,
                                      newStatus,
                                    );
                                    setState(() {});
                                  }
                                },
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
}
