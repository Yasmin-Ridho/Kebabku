import 'cart_item.dart';

enum OrderStatus { pending, preparing, ready, completed, canceled }

class OrderModel {
  final String id;
  final String userId;
  final List<CartItem> items;
  final double total;
  final bool isPickup;
  final String outlet;
  final String? outletId; // 🏪 Added for filtering
  OrderStatus status;
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.total,
    this.isPickup = false,
    this.outlet = '',
    this.outletId,
    this.status = OrderStatus.pending,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}
