import 'package:tranzit/services/api_service.dart';
import 'package:tranzit/constants/api_constants.dart';

class AccountService {
  // Delete user account
  static Future<Map<String, dynamic>> deleteAccount() async {
    try {
      final response = await ApiService.delete(
        '${ApiConstants.baseUrl}/api/users/account',
        requiresAuth: true,
      );

      return response;
    } catch (e) {
      print('Delete Account Error: $e');
      return {
        'success': false,
        'message': 'Failed to delete account: ${e.toString()}',
      };
    }
  }
}