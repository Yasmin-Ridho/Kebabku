import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/gocloud_config.dart';

class AdminService {
  // ==========================================
  // 📦 MENU ITEMS CRUD
  // ==========================================

  /// Get all menu items
  Future<List<Map<String, dynamic>>> getAllMenuItems() async {
    try {
      String uri =
          '${GoCloudConfig.baseUrl}/select_all/token/${GoCloudConfig.token}/project/${GoCloudConfig.project}/collection/${GoCloudConfig.menuItemsCollection}/appid/${GoCloudConfig.appid}';

      final response = await http.get(Uri.parse(uri));

      print('=== GET ALL MENU ===');
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List) {
          return List<Map<String, dynamic>>.from(decoded);
        } else if (decoded is Map && decoded['data'] != null) {
          return List<Map<String, dynamic>>.from(decoded['data']);
        }
      }
      return [];
    } catch (e) {
      print('Error getAllMenuItems: $e');
      return [];
    }
  }

  /// Add new menu item
  Future<bool> addMenuItem({
    required String name,
    required String description,
    required double price,
    required String imageUrl,
  }) async {
    try {
      String uri = '${GoCloudConfig.baseUrl}/insert/';
      String id = DateTime.now().millisecondsSinceEpoch.toString();

      final response = await http.post(
        Uri.parse(uri),
        body: {
          'token': GoCloudConfig.token,
          'project': GoCloudConfig.project,
          'collection': GoCloudConfig.menuItemsCollection,
          'appid': GoCloudConfig.appid,
          'id': id,
          'name': name,
          'description': description,
          'price': price.toString(),
          'imageUrl': imageUrl,
        },
      );

      print('=== INSERT MENU ===');
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('Error addMenuItem: $e');
      return false;
    }
  }

  /// Update menu item
  Future<bool> updateMenuItem({
    required String id,
    required String field,
    required String value,
  }) async {
    try {
      String uri = '${GoCloudConfig.baseUrl}/update_id/';

      final response = await http.put(
        Uri.parse(uri),
        body: {
          'token': GoCloudConfig.token,
          'project': GoCloudConfig.project,
          'collection': GoCloudConfig.menuItemsCollection,
          'appid': GoCloudConfig.appid,
          'id': id,
          'update_field': field,
          'update_value': value,
        },
      );

      print('=== UPDATE MENU ===');
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('Error updateMenuItem: $e');
      return false;
    }
  }

  /// Delete menu item
  Future<bool> deleteMenuItem(String id) async {
    try {
      // GoCloud uses POST for delete operations
      String uri = '${GoCloudConfig.baseUrl}/remove_id/';

      final response = await http.post(
        Uri.parse(uri),
        body: {
          'token': GoCloudConfig.token,
          'project': GoCloudConfig.project,
          'collection': GoCloudConfig.menuItemsCollection,
          'appid': GoCloudConfig.appid,
          'id': id,
        },
      );

      print('=== DELETE MENU ===');
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('Error deleteMenuItem: $e');
      return false;
    }
  }

  // ==========================================
  // 📦 ORDERS CRUD
  // ==========================================

  /// Create new order (with outlet_id for filtering)
  Future<bool> createOrder({
    required String userId,
    required List<Map<String, dynamic>> items,
    required double total,
    required bool isPickup,
    required String outlet,
    String? outletId,
  }) async {
    try {
      String uri = '${GoCloudConfig.baseUrl}/insert/';
      String id = DateTime.now().millisecondsSinceEpoch.toString();

      final response = await http.post(
        Uri.parse(uri),
        body: {
          'token': GoCloudConfig.token,
          'project': GoCloudConfig.project,
          'collection': GoCloudConfig.ordersCollection,
          'appid': GoCloudConfig.appid,
          'id': id,
          'userId': userId,
          'items': jsonEncode(items),
          'total': total.toString(),
          'isPickup': isPickup.toString(),
          'outlet': outlet,
          'outlet_id': outletId ?? '', // 🏪 For filtering by outlet
          'status': 'pending',
          'createdat': DateTime.now().toIso8601String(),
        },
      );

      print('=== CREATE ORDER ===');
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('Error createOrder: $e');
      return false;
    }
  }

  /// Get all orders
  Future<List<Map<String, dynamic>>> getAllOrders() async {
    try {
      String uri =
          '${GoCloudConfig.baseUrl}/select_all/token/${GoCloudConfig.token}/project/${GoCloudConfig.project}/collection/${GoCloudConfig.ordersCollection}/appid/${GoCloudConfig.appid}';

      final response = await http.get(Uri.parse(uri));

      print('=== GET ALL ORDERS ===');
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List) {
          return List<Map<String, dynamic>>.from(decoded);
        } else if (decoded is Map && decoded['data'] != null) {
          return List<Map<String, dynamic>>.from(decoded['data']);
        }
      }
      return [];
    } catch (e) {
      print('Error getAllOrders: $e');
      return [];
    }
  }

  /// Update order status
  Future<bool> updateOrderStatus(String orderId, String newStatus) async {
    try {
      String uri = '${GoCloudConfig.baseUrl}/update_id/';

      final response = await http.put(
        Uri.parse(uri),
        body: {
          'token': GoCloudConfig.token,
          'project': GoCloudConfig.project,
          'collection': GoCloudConfig.ordersCollection,
          'appid': GoCloudConfig.appid,
          'id': orderId,
          'update_field': 'status',
          'update_value': newStatus,
        },
      );

      print('=== UPDATE ORDER STATUS ===');
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('Error updateOrderStatus: $e');
      return false;
    }
  }

  // ==========================================
  // 📦 OUTLETS CRUD
  // ==========================================

  /// Get all outlets
  Future<List<Map<String, dynamic>>> getAllOutlets() async {
    try {
      String uri =
          '${GoCloudConfig.baseUrl}/select_all/token/${GoCloudConfig.token}/project/${GoCloudConfig.project}/collection/${GoCloudConfig.outletsCollection}/appid/${GoCloudConfig.appid}';

      final response = await http.get(Uri.parse(uri));

      print('=== GET ALL OUTLETS ===');
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List) {
          return List<Map<String, dynamic>>.from(decoded);
        } else if (decoded is Map && decoded['data'] != null) {
          return List<Map<String, dynamic>>.from(decoded['data']);
        }
      }
      return [];
    } catch (e) {
      print('Error getAllOutlets: $e');
      return [];
    }
  }

  /// Add new outlet
  Future<bool> addOutlet({
    required String name,
    required String address,
  }) async {
    try {
      String uri = '${GoCloudConfig.baseUrl}/insert/';
      String id = DateTime.now().millisecondsSinceEpoch.toString();

      final response = await http.post(
        Uri.parse(uri),
        body: {
          'token': GoCloudConfig.token,
          'project': GoCloudConfig.project,
          'collection': GoCloudConfig.outletsCollection,
          'appid': GoCloudConfig.appid,
          'id': id,
          'name': name,
          'address': address,
        },
      );

      print('=== INSERT OUTLET ===');
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('Error addOutlet: $e');
      return false;
    }
  }

  /// Update outlet
  Future<bool> updateOutlet({
    required String id,
    required String field,
    required String value,
  }) async {
    try {
      String uri = '${GoCloudConfig.baseUrl}/update_id/';

      final response = await http.put(
        Uri.parse(uri),
        body: {
          'token': GoCloudConfig.token,
          'project': GoCloudConfig.project,
          'collection': GoCloudConfig.outletsCollection,
          'appid': GoCloudConfig.appid,
          'id': id,
          'update_field': field,
          'update_value': value,
        },
      );

      print('=== UPDATE OUTLET ===');
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('Error updateOutlet: $e');
      return false;
    }
  }

  /// Delete outlet
  Future<bool> deleteOutlet(String id) async {
    try {
      // GoCloud uses POST for delete operations
      String uri = '${GoCloudConfig.baseUrl}/remove_id/';

      final response = await http.post(
        Uri.parse(uri),
        body: {
          'token': GoCloudConfig.token,
          'project': GoCloudConfig.project,
          'collection': GoCloudConfig.outletsCollection,
          'appid': GoCloudConfig.appid,
          'id': id,
        },
      );

      print('=== DELETE OUTLET ===');
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('Error deleteOutlet: $e');
      return false;
    }
  }

  // ==========================================
  // 📊 STATISTICS
  // ==========================================

  /// Get dashboard statistics
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final orders = await getAllOrders();
      final menuItems = await getAllMenuItems();
      final outlets = await getAllOutlets();

      // Calculate stats
      int totalOrders = orders.length;
      int pendingOrders = orders.where((o) => o['status'] == 'pending').length;
      int preparingOrders = orders
          .where((o) => o['status'] == 'preparing')
          .length;
      int completedOrders = orders
          .where((o) => o['status'] == 'completed')
          .length;

      double totalRevenue = 0;
      for (var order in orders) {
        if (order['status'] == 'completed') {
          totalRevenue +=
              double.tryParse(order['total']?.toString() ?? '0') ?? 0;
        }
      }

      return {
        'totalOrders': totalOrders,
        'pendingOrders': pendingOrders,
        'preparingOrders': preparingOrders,
        'completedOrders': completedOrders,
        'totalRevenue': totalRevenue,
        'totalMenuItems': menuItems.length,
        'totalOutlets': outlets.length,
      };
    } catch (e) {
      print('Error getDashboardStats: $e');
      return {
        'totalOrders': 0,
        'pendingOrders': 0,
        'preparingOrders': 0,
        'completedOrders': 0,
        'totalRevenue': 0.0,
        'totalMenuItems': 0,
        'totalOutlets': 0,
      };
    }
  }
}
