import 'package:flutter/material.dart';
import '../services/api_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  AuthStatus _status = AuthStatus.unknown;
  AuthStatus get status => _status;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  /// Cek apakah token tersimpan di storage saat app dibuka
  Future<void> checkAuthStatus() async {
    final token = await _apiService.getToken();
    _status = token != null
        ? AuthStatus.authenticated
        : AuthStatus.unauthenticated;
    notifyListeners();
  }

  /// Login: return null jika sukses, pesan error jika gagal
  Future<String?> login(String email, String password) async {
    try {
      await _apiService.login(email, password);
      _status = AuthStatus.authenticated;
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  /// Logout
  Future<void> logout() async {
    await _apiService.logout();
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
