class ApiConstants {
  // Replace with your Spring Boot server IP
  static const String baseUrl = "http://192.168.170.226:8080";

  // static const String baseUrl = "http://localhost:8080";

  // Authentication APIs
  static const String login = "/auth/login";
  static const String register = "/auth/register";
  static const String forgotPassword = "/auth/forgot-password";
  static const String changePassword = "/auth/change-password";

  // Category APIs
  static const String categories = "/api/categories";



  // User APIs
  static const String users = "/users";
}