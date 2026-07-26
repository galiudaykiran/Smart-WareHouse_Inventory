import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefService {


  static const String tokenKey = "token";
  static const String tokenTypeKey = "tokenType";

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenKey, token);
  }

  static Future<void> saveTokenType(String tokenType) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenTypeKey, tokenType);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  static Future<String?> getTokenType() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenTypeKey);
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}