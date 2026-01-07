import 'package:uuid/uuid.dart';
import '../models/menu_item.dart';
import '../models/order.dart';
import '../models/cart_item.dart';

class MockRepository {
  final _uuid = const Uuid();

  // sample menu
  final List<MenuItemModel> _menu = [];
  final List<OrderModel> _orders = [];

  MockRepository() {
    // seed some sample kebab items (distinct kebab images)
    _menu.addAll([
      MenuItemModel(
        id: _uuid.v4(),
        name: 'Kebab Daging Premium',
        description: 'Daging empuk, sayur segar, saus spesial.',
        price: 35000,
        imageUrl: '',
      ),
      MenuItemModel(
        id: _uuid.v4(),
        name: 'Kebab Ayam Crispy',
        description: 'Ayam renyah, saus mayo pedas.',
        price: 30000,
        imageUrl: '',
      ),
      MenuItemModel(
        id: _uuid.v4(),
        name: 'Kebab Vegetarian',
        description: 'Sayuran segar, hummus, saus tahini.',
        price: 28000,
        imageUrl: '',
      ),
    ]);
  }

  List<MenuItemModel> getMenu() => List.unmodifiable(_menu);

  MenuItemModel? getMenuById(String id) {
    for (final m in _menu) {
      if (m.id == id) return m;
    }
    return null;
  }

  // Admin: add/edit/delete menu
  MenuItemModel addMenu(
    String name,
    String desc,
    double price,
    String imageUrl,
  ) {
    final item = MenuItemModel(
      id: _uuid.v4(),
      name: name,
      description: desc,
      price: price,
      imageUrl: imageUrl,
    );
    _menu.add(item);
    return item;
  }

  bool updateMenu(MenuItemModel updated) {
    final idx = _menu.indexWhere((m) => m.id == updated.id);
    if (idx == -1) return false;
    _menu[idx] = updated;
    return true;
  }

  bool deleteMenu(String id) {
    final idx = _menu.indexWhere((m) => m.id == id);
    if (idx == -1) return false;
    _menu.removeAt(idx);
    return true;
  }

  // Orders
  OrderModel createOrder({
    required String userId,
    required List<CartItem> items,
    required bool isPickup,
    String outlet = '',
    String? outletId,
  }) {
    final total = items.fold<double>(0, (s, i) => s + i.total);
    final order = OrderModel(
      id: _uuid.v4(),
      userId: userId,
      items: items,
      total: total,
      isPickup: isPickup,
      outlet: outlet,
      outletId: outletId,
    );
    _orders.add(order);
    return order;
  }

  List<OrderModel> getOrders() => List.unmodifiable(_orders.reversed);

  OrderModel? getOrderById(String id) {
    for (final o in _orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  bool updateOrderStatus(String id, OrderStatus status) {
    final o = getOrderById(id);
    if (o == null) return false;
    o.status = status;
    return true;
  }

  MenuItemModel? getMenuByIdSafe(String id) {
    for (final m in _menu) {
      if (m.id == id) return m;
    }
    return null;
  }
}
