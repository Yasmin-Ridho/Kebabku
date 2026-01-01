import 'menu_item.dart';

class CartItem {
  final MenuItemModel menu;
  int quantity;

  CartItem({required this.menu, this.quantity = 1});

  double get total => menu.price * quantity;
}
