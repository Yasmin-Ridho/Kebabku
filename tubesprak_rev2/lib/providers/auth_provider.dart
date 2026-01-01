import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  String? _userId;
  String? _role; // 'admin' or 'user'

  String? get userId => _userId;
  String? get role => _role;

  bool get isLoggedIn => _userId != null;
  bool get isAdmin => _role == 'admin';

  // simple in-memory register/login. There is a built-in admin account:
  // email: admin@kebabku.local password: admin123

  Future<bool> register(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _userId = email; // use email as id for mock
    _role = 'user';
    notifyListeners();
    return true;
  }

  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 200));
    // check for the special admin credentials
    if (email == 'admin@kebabku.local' && password == 'admin123') {
      _userId = email;
      _role = 'admin';
    } else {
      _userId = email;
      _role = 'user';
    }
    notifyListeners();
    return true;
  }

  /// Convenience: log in as the demo admin account
  Future<bool> loginAsAdmin() async {
    return login('admin@kebabku.local', 'admin123');
  }

  void logout() {
    _userId = null;
    _role = null;
    notifyListeners();
  }
}
