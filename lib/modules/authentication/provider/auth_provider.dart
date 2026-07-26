import 'package:flutter/material.dart';

import '../models/login_request.dart';
import '../repository/auth_repository.dart';
import '../../../core/storage/shared_pref_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository = AuthRepository();

  bool _isLoading = false;

  bool get isLoading => _isLoading;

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

  Future<void> logout() async {
    await SharedPrefService.clearSession();
    notifyListeners();
  }

  Future<String?> getToken() async {
    return await SharedPrefService.getToken();
  }
}