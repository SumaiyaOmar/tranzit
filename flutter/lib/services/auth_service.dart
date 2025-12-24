import 'package:tranzit/services/api_service.dart';
import 'package:tranzit/constants/api_constants.dart';

class AuthService {
  // Register user
  static Future<Map<String, dynamic>> register({
    required String name,
    required String nationalId,
    required String email,
    required String password,
  }) async {
    try {
      final response = await ApiService.post(
        ApiConstants.registerUrl,
        body: {
          'name': name,
          'national_id': nationalId,
          'email': email,
          'password': password,
        },
        requiresAuth: false,
      );

      // Save token if registration successful
      if (response['success'] == true && response['token'] != null) {
        await ApiService.saveToken(response['token']);
      }

      return response;
    } catch (e) {
      print('Register Error: $e');
      return {
        'success': false,
        'message': 'Registration failed: ${e.toString()}',
      };
    }
  }

  // Login user
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await ApiService.post(
        ApiConstants.loginUrl,
        body: {'email': email, 'password': password},
        requiresAuth: false,
      );

      // Save token if login successful
      if (response['success'] == true && response['token'] != null) {
        await ApiService.saveToken(response['token']);
      }

      return response;
    } catch (e) {
      print('Login Error: $e');
      return {'success': false, 'message': 'Login failed: ${e.toString()}'};
    }
  }

  // Verify token
  static Future<Map<String, dynamic>> verifyToken() async {
    try {
      final response = await ApiService.get(
        ApiConstants.verifyTokenUrl,
        requiresAuth: true,
      );

      return response;
    } catch (e) {
      print('Verify Token Error: $e');
      return {
        'success': false,
        'message': 'Token verification failed: ${e.toString()}',
      };
    }
  }

  // Logout
  static Future<void> logout() async {
    try {
      await ApiService.removeToken();
    } catch (e) {
      print('Logout Error: $e');
    }
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    try {
      final token = await ApiService.getToken();
      return token != null;
    } catch (e) {
      print('isLoggedIn Error: $e');
      return false;
    }
  }
}
