class RegisterRequest {
  final String name;
  final String email;
  final String password;
  final String? mobile;
  final String? role;

  RegisterRequest({
    required this.name,
    required this.email,
    required this.password,
    this.mobile,
    this.role = 'USER',
  });

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "email": email,
      "password": password,
      if (mobile != null && mobile!.isNotEmpty) "mobile": mobile,
      if (role != null) "role": role,
    };
  }
}
