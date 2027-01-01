import '../services/auth_service.dart';

class AuthRepository {
  AuthRepository({required AuthService authService})
      : _authService = authService;

  final AuthService _authService;

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) =>
      _authService.register(name: name, email: email, password: password);

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) =>
      _authService.login(email: email, password: password);

  Future<void> logout() => _authService.logout();
}
