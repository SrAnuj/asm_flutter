class ApiConfig {
  ApiConfig._();

  // Change the URL here, or override it using --dart-define.
  static const String _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://asm.premierwebtechservices.com/backend/api',
  );

  static String get baseUrl {
    return _configuredBaseUrl.replaceFirst(RegExp(r'/+$'), '');
  }

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);

  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/password/email';
  static const String resetPassword = '/reset-password';
}
