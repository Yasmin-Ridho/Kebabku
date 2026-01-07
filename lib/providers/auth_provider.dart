import 'dart:convert';
import 'package:flutter/material.dart';
import '../rest_api.dart';
import '../config/gocloud_config.dart';

class AuthProvider extends ChangeNotifier {
  String? _userId;
  String? _role;
  String? _email;
  String? _name;
  String? _phone;

  final DataService _dataService = DataService();

  String? get userId => _userId;
  String? get role => _role;
  String? get email => _email;
  String? get name => _name;
  String? get phone => _phone;

  bool get isLoggedIn => _userId != null;
  bool get isAdmin => _role == 'admin';

  Future<Map<String, dynamic>> register(
    String email,
    String password,
    String name,
    String phone,
  ) async {
    try {
      // Cek apakah email sudah terdaftar
      final checkResponse = await _dataService.selectWhere(
        GoCloudConfig.token,
        GoCloudConfig.project,
        GoCloudConfig.usersCollection,
        GoCloudConfig.appid,
        'email',
        email,
      );

      final decoded = jsonDecode(checkResponse);
      List<dynamic> existingUsers = [];

      // Handle response bisa object atau array
      if (decoded is List) {
        existingUsers = decoded;
      } else if (decoded is Map && decoded['data'] != null) {
        existingUsers = decoded['data'] is List ? decoded['data'] : [];
      }

      if (existingUsers.isNotEmpty) {
        return {'success': false, 'message': 'Email sudah terdaftar'};
      }

      // Generate ID unik
      String id = DateTime.now().millisecondsSinceEpoch.toString();
      String createdat = DateTime.now().toIso8601String();

      // Insert user baru
      final response = await _dataService.insertUsers(
        id,
        email,
        password,
        name,
        phone,
        'user', // role default
        createdat,
      );

      if (response != '[]') {
        // Tidak auto-login, user harus login manual
        return {'success': true, 'message': 'Registrasi berhasil'};
      } else {
        return {'success': false, 'message': 'Gagal mendaftar'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      // Cari user berdasarkan email
      final response = await _dataService.selectWhere(
        GoCloudConfig.token,
        GoCloudConfig.project,
        GoCloudConfig.usersCollection,
        GoCloudConfig.appid,
        'email',
        email,
      );

      print('=== LOGIN DEBUG ===');
      print('Email: $email');
      print('Response: $response');

      final decoded = jsonDecode(response);
      print('Decoded type: ${decoded.runtimeType}');
      print('Decoded: $decoded');

      List<dynamic> users = [];

      // Handle response bisa object atau array
      if (decoded is List) {
        users = decoded;
      } else if (decoded is Map) {
        // Coba ambil dari berbagai kemungkinan key
        if (decoded['data'] != null) {
          users = decoded['data'] is List ? decoded['data'] : [];
        } else if (decoded['result'] != null) {
          users = decoded['result'] is List ? decoded['result'] : [];
        } else if (decoded['users'] != null) {
          users = decoded['users'] is List ? decoded['users'] : [];
        }
      }

      print('Users found: ${users.length}');
      print('Users: $users');

      if (users.isEmpty) {
        return {'success': false, 'message': 'Email tidak ditemukan'};
      }

      final user = users[0];
      print('User data: $user');

      // Cek password
      if (user['password'] != password) {
        return {'success': false, 'message': 'Password salah'};
      }

      // Login berhasil
      _userId = user['id']?.toString();
      _email = user['email']?.toString();
      _name = user['name']?.toString();
      _phone = user['phone']?.toString();
      _role = user['role']?.toString();

      print('Login successful! Role: $_role');
      notifyListeners();

      return {'success': true, 'message': 'Login berhasil'};
    } catch (e) {
      print('Login Error: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<bool> loginAsAdmin() async {
    final result = await login('admin@kebabku.local', 'admin123');
    return result['success'];
  }

  void logout() {
    _userId = null;
    _email = null;
    _name = null;
    _phone = null;
    _role = null;
    notifyListeners();
  }
}
