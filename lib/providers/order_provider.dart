import 'package:flutter/material.dart';
import '../models/order.dart';
import '../models/cart_item.dart';
import '../services/mock_repository.dart';

class OrderProvider extends ChangeNotifier {
  final MockRepository repo;

  OrderProvider({required this.repo});

  List<OrderModel> get orders => repo.getOrders();

  OrderModel createOrder({
    required String userId,
    required List<CartItem> items,
    required bool isPickup,
    String outlet = '',
    String? outletId,
  }) {
    final o = repo.createOrder(
      userId: userId,
      items: items,
      isPickup: isPickup,
      outlet: outlet,
      outletId: outletId,
    );
    notifyListeners();
    return o;
  }

  bool updateStatus(String id, OrderStatus status) {
    final updated = repo.updateOrderStatus(id, status);
    if (updated) notifyListeners();
    return updated;
  }
}
