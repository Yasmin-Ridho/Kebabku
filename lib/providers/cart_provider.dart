import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/menu_item.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  void add(MenuItemModel menu, {int qty = 1}) {
    final idx = _items.indexWhere((c) => c.menu.id == menu.id);
    if (idx == -1) {
      _items.add(CartItem(menu: menu, quantity: qty));
    } else {
      _items[idx].quantity += qty;
    }
    notifyListeners();
  }

  void remove(MenuItemModel menu) {
    _items.removeWhere((c) => c.menu.id == menu.id);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  void updateQuantity(MenuItemModel menu, int qty) {
    final idx = _items.indexWhere((c) => c.menu.id == menu.id);
    if (idx != -1) {
      _items[idx].quantity = qty;
      if (_items[idx].quantity <= 0) _items.removeAt(idx);
      notifyListeners();
    }
  }

  double get total => _items.fold(0.0, (s, e) => s + e.total);
}
