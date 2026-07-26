import '../models/login_request.dart';
import '../models/login_response.dart';
import '../services/auth_service.dart';

class AuthRepository {
  final AuthService _service = AuthService();

  Future<LoginResponse> login(LoginRequest request) {
    return _service.login(request);
  }
}