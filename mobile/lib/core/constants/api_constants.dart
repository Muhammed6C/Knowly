class ApiConstants {
  ApiConstants._();

  /// Base URL of the Laravel REST API (never connect directly to PostgreSQL).
  /// Use 10.0.2.2 for Android emulator, localhost for iOS simulator/desktop.
  static const String defaultBaseUrl = 'http://10.0.2.2:8000/api/v1';

  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String syncPush = '/sync/push';
  static const String syncPull = '/sync/pull';
}
