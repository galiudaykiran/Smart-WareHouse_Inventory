import 'package:flutter/material.dart';

import '../models/login_request.dart';
import '../models/register_request.dart';
import '../repository/auth_repository.dart';
import '../../../core/storage/shared_pref_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository = AuthRepository();

  bool _isLoading = false;
  bool _isLoggedIn = false;

  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;

  /// Check initial login status on app startup
  Future<bool> checkLoginStatus() async {
    final token = await SharedPrefService.getToken();
    _isLoggedIn = token != null && token.isNotEmpty;
    notifyListeners();
    return _isLoggedIn;
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final request = LoginRequest(
        email: email,
        password: password,
      );

      final response = await _repository.login(request);

      await SharedPrefService.saveToken(response.token);
      await SharedPrefService.saveTokenType(response.tokenType);

      debugPrint("JWT Token : ${response.token}");
      debugPrint("Token Type : ${response.tokenType}");

      _isLoggedIn = true;
      _isLoading = false;
      notifyListeners();

      return true;
    } catch (e) {
      debugPrint("Login Error : $e");

      _isLoading = false;
      notifyListeners();

      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String? mobile,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final request = RegisterRequest(
        name: name,
        email: email,
        password: password,
        mobile: mobile,
      );

      bool success = await _repository.register(request);

      if (success) {
        // Automatically attempt login after successful registration
        return await login(email: email, password: password);
      }

      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint("Register Error: $e");
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await SharedPrefService.clearSession();
    _isLoggedIn = false;
    notifyListeners();
  }

  Future<String?> getToken() async {
    return await SharedPrefService.getToken();
  }
}