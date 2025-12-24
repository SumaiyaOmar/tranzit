class ApiConstants {
  // Base URL
  static const String baseUrl = 'http://localhost:5000';

  // Auth endpoints
  static const String registerEndpoint = '/api/auth/register';
  static const String loginEndpoint = '/api/auth/login';
  static const String verifyTokenEndpoint = '/api/auth/verify-token';

  // Full URLs
  static const String registerUrl = baseUrl + registerEndpoint;
  static const String loginUrl = baseUrl + loginEndpoint;
  static const String verifyTokenUrl = baseUrl + verifyTokenEndpoint;

  // Timeouts
  static const int connectTimeout = 10000000; // milliseconds
  static const int receiveTimeout = 10000000; // milliseconds

  // Headers
  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}
