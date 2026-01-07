import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/admin_service.dart';
import '../../theme.dart';

class OrdersManagementScreen extends StatefulWidget {
  static const routeName = '/admin/orders';
  final bool showAppBar;

  const OrdersManagementScreen({Key? key, this.showAppBar = true})
    : super(key: key);

  @override
  State<OrdersManagementScreen> createState() => _OrdersManagementScreenState();
}

class _OrdersManagementScreenState extends State<OrdersManagementScreen> {
  final AdminService _adminService = AdminService();
  List<Map<String, dynamic>> _orders = [];
  List<Map<String, dynamic>> _outlets = [];
  bool _loading = true;
  String _filterStatus = 'all';
  String? _filterOutletId; // 🏪 Filter by outlet

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final results = await Future.wait([
      _adminService.getAllOrders(),
      _adminService.getAllOutlets(),
    ]);
    setState(() {
      _orders = results[0];
      _outlets = results[1];
      _loading = false;
    });
  }

  Future<void> _loadOrders() async {
    setState(() => _loading = true);
    final orders = await _adminService.getAllOrders();
    setState(() {
      _orders = orders;
      _loading = false;
    });
  }

  List<Map<String, dynamic>> get _filteredOrders {
    var filtered = _orders;

    // 🏪 Filter by outlet
    if (_filterOutletId != null) {
      filtered = filtered
          .where((o) => o['outlet_id'] == _filterOutletId)
          .toList();
    }

    // Filter by status
    if (_filterStatus != 'all') {
      filtered = filtered.where((o) => o['status'] == _filterStatus).toList();
    }

    return filtered;
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'preparing':
        return Colors.blue;
      case 'ready':
        return Colors.purple;
      case 'completed':
        return Colors.green;
      case 'canceled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String? status) {
    switch (status) {
      case 'pending':
        return Icons.pending_actions;
      case 'preparing':
        return Icons.kitchen;
      case 'ready':
        return Icons.check_circle_outline;
      case 'completed':
        return Icons.done_all;
      case 'canceled':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  String _getStatusLabel(String? status) {
    switch (status) {
      case 'pending':
        return 'Menunggu';
      case 'preparing':
        return 'Diproses';
      case 'ready':
        return 'Siap';
      case 'completed':
        return 'Selesai';
      case 'canceled':
        return 'Dibatalkan';
      default:
        return status ?? 'Unknown';
    }
  }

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
              const Icon(Icons.lock, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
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

    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: widget.showAppBar
          ? AppBar(
              title: const Text('Manajemen Pesanan'),
              backgroundColor: AppTheme.deepRed,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  Navigator.pushReplacementNamed(context, '/dashboard_admin');
                },
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _loadOrders,
                  tooltip: 'Refresh',
                ),
              ],
            )
          : AppBar(
              title: const Text('Manajemen Pesanan'),
              backgroundColor: AppTheme.deepRed,
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _loadOrders,
                  tooltip: 'Refresh',
                ),
              ],
            ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: Column(
                children: [
                  // 🏪 Outlet Filter Dropdown
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: DropdownButtonFormField<String>(
                      value: _filterOutletId,
                      decoration: InputDecoration(
                        labelText: 'Filter Outlet',
                        prefixIcon: const Icon(
                          Icons.store,
                          color: AppTheme.deepRed,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      items: [
                        const DropdownMenuItem<String>(
                          value: null,
                          child: Text('Semua Outlet'),
                        ),
                        ..._outlets.map(
                          (outlet) => DropdownMenuItem<String>(
                            value: outlet['_id'],
                            child: Text(outlet['name'] ?? 'Unknown'),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() => _filterOutletId = value);
                      },
                    ),
                  ),

                  // Filter Chips
                  Container(
                    padding: const EdgeInsets.all(12),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _FilterChip(
                            label: 'Semua',
                            count: _orders.length,
                            isSelected: _filterStatus == 'all',
                            onTap: () => setState(() => _filterStatus = 'all'),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Menunggu',
                            count: _orders
                                .where((o) => o['status'] == 'pending')
                                .length,
                            color: Colors.orange,
                            isSelected: _filterStatus == 'pending',
                            onTap: () =>
                                setState(() => _filterStatus = 'pending'),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Diproses',
                            count: _orders
                                .where((o) => o['status'] == 'preparing')
                                .length,
                            color: Colors.blue,
                            isSelected: _filterStatus == 'preparing',
                            onTap: () =>
                                setState(() => _filterStatus = 'preparing'),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Siap',
                            count: _orders
                                .where((o) => o['status'] == 'ready')
                                .length,
                            color: Colors.purple,
                            isSelected: _filterStatus == 'ready',
                            onTap: () =>
                                setState(() => _filterStatus = 'ready'),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: 'Selesai',
                            count: _orders
                                .where((o) => o['status'] == 'completed')
                                .length,
                            color: Colors.green,
                            isSelected: _filterStatus == 'completed',
                            onTap: () =>
                                setState(() => _filterStatus = 'completed'),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Orders List
                  Expanded(
                    child: _filteredOrders.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.receipt_long,
                                  size: 64,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Tidak ada pesanan',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            itemCount: _filteredOrders.length,
                            itemBuilder: (ctx, i) {
                              final o = _filteredOrders[i];
                              return _OrderCard(
                                order: o,
                                statusColor: _getStatusColor(o['status']),
                                statusIcon: _getStatusIcon(o['status']),
                                statusLabel: _getStatusLabel(o['status']),
                                onStatusChange: (newStatus) async {
                                  // GoCloud uses _id as primary key
                                  final orderId = o['_id'] ?? o['id'];
                                  final success = await _adminService
                                      .updateOrderStatus(orderId, newStatus);
                                  if (success) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Status diubah ke ${_getStatusLabel(newStatus)}',
                                        ),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                    _loadOrders();
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Gagal mengubah status'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.count,
    this.color = AppTheme.deepRed,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : color,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withOpacity(0.3)
                    : color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: isSelected ? Colors.white : color,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Map<String, dynamic> order;
  final Color statusColor;
  final IconData statusIcon;
  final String statusLabel;
  final Function(String) onStatusChange;

  const _OrderCard({
    required this.order,
    required this.statusColor,
    required this.statusIcon,
    required this.statusLabel,
    required this.onStatusChange,
  });

  @override
  Widget build(BuildContext context) {
    final orderId = order['id']?.toString() ?? '';
    final shortId = orderId.length > 6 ? orderId.substring(0, 6) : orderId;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(statusIcon, color: statusColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #$shortId',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        order['createdat'] ?? '',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),

            const Divider(height: 24),

            // Order Details
            Row(
              children: [
                const Icon(Icons.person_outline, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'User: ${order['userId'] ?? '-'}',
                    style: const TextStyle(fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  order['isPickup'] == 'true'
                      ? Icons.store
                      : Icons.delivery_dining,
                  size: 16,
                  color: Colors.grey,
                ),
                const SizedBox(width: 4),
                Text(
                  order['isPickup'] == 'true' ? 'Pickup' : 'Delivery',
                  style: const TextStyle(fontSize: 13),
                ),
                if (order['outlet'] != null && order['outlet'].isNotEmpty) ...[
                  const Text(' • ', style: TextStyle(color: Colors.grey)),
                  Text(order['outlet'], style: const TextStyle(fontSize: 13)),
                ],
              ],
            ),
            const SizedBox(height: 12),

            // Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'Rp ${order['total'] ?? 0}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppTheme.deepRed,
                  ),
                ),
              ],
            ),

            const Divider(height: 24),

            // Status Update Buttons
            const Text(
              'Update Status:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _StatusButton(
                    label: 'Pending',
                    color: Colors.orange,
                    isActive: order['status'] == 'pending',
                    onTap: () => onStatusChange('pending'),
                  ),
                  const SizedBox(width: 8),
                  _StatusButton(
                    label: 'Preparing',
                    color: Colors.blue,
                    isActive: order['status'] == 'preparing',
                    onTap: () => onStatusChange('preparing'),
                  ),
                  const SizedBox(width: 8),
                  _StatusButton(
                    label: 'Ready',
                    color: Colors.purple,
                    isActive: order['status'] == 'ready',
                    onTap: () => onStatusChange('ready'),
                  ),
                  const SizedBox(width: 8),
                  _StatusButton(
                    label: 'Completed',
                    color: Colors.green,
                    isActive: order['status'] == 'completed',
                    onTap: () => onStatusChange('completed'),
                  ),
                  const SizedBox(width: 8),
                  _StatusButton(
                    label: 'Canceled',
                    color: Colors.red,
                    isActive: order['status'] == 'canceled',
                    onTap: () => onStatusChange('canceled'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  final String label;
  final Color color;
  final bool isActive;
  final VoidCallback onTap;

  const _StatusButton({
    required this.label,
    required this.color,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : color,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
