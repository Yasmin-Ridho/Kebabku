import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/gocloud_config.dart';
import '../models/menu_item.dart';

/// Service untuk user - mengambil data dari GoCloud
class UserService {
  // ==========================================
  // 📦 MENU - Ambil menu dari GoCloud
  // ==========================================

  /// Get all menu items from GoCloud
  Future<List<MenuItemModel>> getAllMenu() async {
    try {
      String uri =
          '${GoCloudConfig.baseUrl}/select_all/token/${GoCloudConfig.token}/project/${GoCloudConfig.project}/collection/${GoCloudConfig.menuItemsCollection}/appid/${GoCloudConfig.appid}';

      final response = await http.get(Uri.parse(uri));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List<dynamic> data = [];

        if (decoded is List) {
          data = decoded;
        } else if (decoded is Map && decoded['data'] != null) {
          data = decoded['data'];
        }

        return data
            .map(
              (item) => MenuItemModel(
                id: item['_id']?.toString() ?? item['id']?.toString() ?? '',
                name: item['name'] ?? '',
                description: item['description'] ?? '',
                price: double.tryParse(item['price']?.toString() ?? '0') ?? 0,
                imageUrl: item['imageUrl'] ?? '',
              ),
            )
            .toList();
      }
      return [];
    } catch (e) {
      print('Error getAllMenu: $e');
      return [];
    }
  }

  /// Get menu by ID
  Future<MenuItemModel?> getMenuById(String id) async {
    try {
      final allMenu = await getAllMenu();
      return allMenu.firstWhere(
        (m) => m.id == id,
        orElse: () => throw Exception('Menu not found'),
      );
    } catch (e) {
      print('Error getMenuById: $e');
      return null;
    }
  }

  // ==========================================
  // 📦 OUTLETS - Ambil outlet dari GoCloud
  // ==========================================

  /// Get all outlets
  Future<List<Map<String, dynamic>>> getAllOutlets() async {
    try {
      String uri =
          '${GoCloudConfig.baseUrl}/select_all/token/${GoCloudConfig.token}/project/${GoCloudConfig.project}/collection/${GoCloudConfig.outletsCollection}/appid/${GoCloudConfig.appid}';

      final response = await http.get(Uri.parse(uri));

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

  // ==========================================
  // 📦 ORDERS - Kelola pesanan user
  // ==========================================

  /// Create new order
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
          'outlet_id': outletId ?? '',
          'status': 'pending',
          'createdat': DateTime.now().toIso8601String(),
        },
      );

      print('=== CREATE ORDER (User) ===');
      print('Status: ${response.statusCode}');

      return response.statusCode == 200;
    } catch (e) {
      print('Error createOrder: $e');
      return false;
    }
  }

  /// Get orders by user ID
  Future<List<Map<String, dynamic>>> getMyOrders(String userId) async {
    try {
      String uri =
          '${GoCloudConfig.baseUrl}/select_all/token/${GoCloudConfig.token}/project/${GoCloudConfig.project}/collection/${GoCloudConfig.ordersCollection}/appid/${GoCloudConfig.appid}';

      final response = await http.get(Uri.parse(uri));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List<dynamic> data = [];

        if (decoded is List) {
          data = decoded;
        } else if (decoded is Map && decoded['data'] != null) {
          data = decoded['data'];
        }

        // Filter by userId
        final myOrders = data.where((o) => o['userId'] == userId).toList();

        // Sort by createdat (newest first)
        myOrders.sort((a, b) {
          final dateA =
              DateTime.tryParse(a['createdat'] ?? '') ?? DateTime(2000);
          final dateB =
              DateTime.tryParse(b['createdat'] ?? '') ?? DateTime(2000);
          return dateB.compareTo(dateA);
        });

        return List<Map<String, dynamic>>.from(myOrders);
      }
      return [];
    } catch (e) {
      print('Error getMyOrders: $e');
      return [];
    }
  }
}
