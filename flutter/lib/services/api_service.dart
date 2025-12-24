import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:tranzit/constants/api_constants.dart';

class ApiService {
  // Get stored token
  static Future<String?> getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('auth_token');
    } catch (e) {
      print('Error getting token: $e');
      return null;
    }
  }

  // Save token
  static Future<void> saveToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
    } catch (e) {
      print('Error saving token: $e');
    }
  }

  // Remove token
  static Future<void> removeToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
    } catch (e) {
      print('Error removing token: $e');
    }
  }

  // POST request
  static Future<Map<String, dynamic>> post(
    String url, {
    required Map<String, dynamic> body,
    bool requiresAuth = false,
  }) async {
    try {
      Map<String, String> headers = Map.from(ApiConstants.headers);

      // Add auth token if required
      if (requiresAuth) {
        String? token = await getToken();
        if (token != null) {
          headers['Authorization'] = 'Bearer $token';
        }
      }

      final response = await http
          .post(Uri.parse(url), headers: headers, body: jsonEncode(body))
          .timeout(
            const Duration(milliseconds: ApiConstants.connectTimeout),
            onTimeout: () => throw TimeoutException('Request timeout'),
          );

      return _handleResponse(response);
    } catch (e) {
      print('POST Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  // GET request
  static Future<Map<String, dynamic>> get(
    String url, {
    bool requiresAuth = true,
  }) async {
    try {
      Map<String, String> headers = Map.from(ApiConstants.headers);

      // Add auth token if required
      if (requiresAuth) {
        String? token = await getToken();
        if (token != null) {
          headers['Authorization'] = 'Bearer $token';
        }
      }

      final response = await http
          .get(Uri.parse(url), headers: headers)
          .timeout(
            const Duration(milliseconds: ApiConstants.receiveTimeout),
            onTimeout: () => throw TimeoutException('Request timeout'),
          );

      return _handleResponse(response);
    } catch (e) {
      print('GET Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  // PUT request
  static Future<Map<String, dynamic>> put(
    String url, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    try {
      Map<String, String> headers = Map.from(ApiConstants.headers);

      // Add auth token if required
      if (requiresAuth) {
        String? token = await getToken();
        if (token != null) {
          headers['Authorization'] = 'Bearer $token';
        }
      }

      final response = await http
          .put(
            Uri.parse(url),
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(
            const Duration(milliseconds: ApiConstants.connectTimeout),
            onTimeout: () => throw TimeoutException('Request timeout'),
          );

      return _handleResponse(response);
    } catch (e) {
      print('PUT Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  // DELETE request
  static Future<Map<String, dynamic>> delete(
    String url, {
    bool requiresAuth = true,
  }) async {
    try {
      Map<String, String> headers = Map.from(ApiConstants.headers);

      // Add auth token if required
      if (requiresAuth) {
        String? token = await getToken();
        if (token != null) {
          headers['Authorization'] = 'Bearer $token';
        }
      }

      final response = await http
          .delete(
            Uri.parse(url),
            headers: headers,
          )
          .timeout(
            const Duration(milliseconds: ApiConstants.connectTimeout),
            onTimeout: () => throw TimeoutException('Request timeout'),
          );

      return _handleResponse(response);
    } catch (e) {
      print('DELETE Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  // Handle response
  static Map<String, dynamic> _handleResponse(http.Response response) {
    try {
      final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonResponse;
      } else {
        return jsonResponse;
      }
    } catch (e) {
      print('Response Parse Error: $e');
      return {'success': false, 'message': 'Error parsing response'};
    }
  }
}

class TimeoutException implements Exception {
  final String message;
  TimeoutException(this.message);

  @override
  String toString() => message;
}