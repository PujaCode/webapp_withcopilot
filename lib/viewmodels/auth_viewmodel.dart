import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService;
  bool _isLoggedIn = false;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  AuthViewModel({AuthService? authService})
    : _authService = authService ?? AuthService();

  bool get isLoggedIn => _isLoggedIn;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _authService.login(username, password);
      if (response['success'] == true) {
        _isLoggedIn = true;
        _token = response['token'];
      } else {
        _errorMessage = response['message'] ?? 'Login failed';
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    if (_token != null) {
      try {
        await _authService.logout(_token!);
      } catch (e) {
        // Handle logout error if needed
      }
    }
    _isLoggedIn = false;
    _token = null;
    _errorMessage = null;
    notifyListeners();
  }
}
