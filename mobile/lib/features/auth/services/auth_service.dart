import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';

class AuthService {
  AuthService({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String deviceName = 'knowly-mobile',
  }) async {
    final response = await _apiClient.post(
      ApiConstants.register,
      body: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
        'device_name': deviceName,
      },
    );

    final token = response['token'] as String?;
    if (token != null) {
      _apiClient.setAuthToken(token);
    }
    return response;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    String deviceName = 'knowly-mobile',
  }) async {
    final response = await _apiClient.post(
      ApiConstants.login,
      body: {
        'email': email,
        'password': password,
        'device_name': deviceName,
      },
    );

    final token = response['token'] as String?;
    if (token != null) {
      _apiClient.setAuthToken(token);
    }
    return response;
  }

  Future<void> logout() async {
    try {
      await _apiClient.post(ApiConstants.logout);
    } finally {
      _apiClient.setAuthToken(null);
    }
  }
}
