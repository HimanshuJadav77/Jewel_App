/// Represents an authenticated user in the system.
class AuthUser {
  final String username;
  final String token;
  final bool isLoggedIn;

  const AuthUser({
    required this.username,
    required this.token,
    this.isLoggedIn = true,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json, String username) {
    return AuthUser(
      username: username,
      token: json['token'] ?? json['data']?['token'] ?? '',
      isLoggedIn: true,
    );
  }

  Map<String, dynamic> toJson() => {
        'username': username,
        'token': token,
        'isLoggedIn': isLoggedIn,
      };
}
