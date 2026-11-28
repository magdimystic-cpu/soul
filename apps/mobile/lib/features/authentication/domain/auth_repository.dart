/// Credentials sent to the API. Never logged, never persisted.
class LoginRequest {
  const LoginRequest({required this.email, required this.password});

  final String email;
  final String password;

  Map<String, dynamic> toJson() => {'email': email.trim().toLowerCase(), 'password': password};
}

class RegisterRequest {
  const RegisterRequest({
    required this.email,
    required this.username,
    required this.displayName,
    required this.password,
    required this.ageConfirmed,
  });

  final String email;
  final String username;
  final String displayName;
  final String password;
  final bool ageConfirmed;

  Map<String, dynamic> toJson() => {
        'email': email.trim().toLowerCase(),
        'username': username.trim(),
        'displayName': displayName.trim(),
        'password': password,
        'ageConfirmed': ageConfirmed,
      };
}

/// Authentication contract. Implemented against `/api/v1/auth/*` (endpoints ship in Phase 02).
/// Throws a `Failure` (see core/errors) on error.
abstract interface class AuthRepository {
  Future<void> login(LoginRequest request);
  Future<void> register(RegisterRequest request);
  Future<void> logout();
}
