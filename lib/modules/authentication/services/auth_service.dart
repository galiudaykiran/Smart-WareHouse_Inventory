import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/constants/api_constants.dart';

import '../models/login_request.dart';
import '../models/login_response.dart';

class AuthService {
  final Dio _dio = ApiClient().dio;

  Future<LoginResponse> login(LoginRequest request) async {
    try {
      print("Calling URL: ${_dio.options.baseUrl}${ApiConstants.login}");
      print("Request Body: ${request.toJson()}");

      final response = await _dio.post(
        ApiConstants.login,
        data: request.toJson(),
      );

      print("Status Code: ${response.statusCode}");
      print("Response Body: ${response.data}");

      return LoginResponse.fromJson(response.data);
    } on DioException catch (e) {
      print("Dio Error Type: ${e.type}");
      print("Status Code: ${e.response?.statusCode}");
      print("Response: ${e.response?.data}");
      print("Message: ${e.message}");

      rethrow;
    }
  }
}