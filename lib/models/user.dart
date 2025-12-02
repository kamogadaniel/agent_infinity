class User {
  final String email;
  final String password;
  bool isActive;
  DateTime? expiresAt;

  User({required this.email, required this.password, required this.isActive, this.expiresAt});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      isActive: json['is_active'] ?? false,
      expiresAt: json['expires_at'] != null ? DateTime.parse(json['expires_at']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
        'is_active': isActive,
        'expires_at': expiresAt?.toIso8601String(),
      };

  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }
}
