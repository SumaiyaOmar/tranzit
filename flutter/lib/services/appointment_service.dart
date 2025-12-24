import 'package:tranzit/services/api_service.dart';
import 'package:tranzit/constants/api_constants.dart';

class AppointmentService {
  // Get all user locations
  static Future<Map<String, dynamic>> getLocations() async {
    try {
      final response = await ApiService.get(
        '${ApiConstants.baseUrl}/api/hospitals/locations',
        requiresAuth: false,
      );
      return response;
    } catch (e) {
      print('Get Locations Error: $e');
      return {
        'success': false,
        'message': 'Failed to get locations: ${e.toString()}',
      };
    }
  }

  // Submit symptoms and get top 3 hospitals
  static Future<Map<String, dynamic>> submitSymptoms({
    required String symptoms,
    required double userLatitude,
    required double userLongitude,
  }) async {
    try {
      final response = await ApiService.post(
        '${ApiConstants.baseUrl}/api/appointments/submit-symptoms',
        body: {
          'symptoms': symptoms,
          'user_latitude': userLatitude,
          'user_longitude': userLongitude,
        },
        requiresAuth: true,
      );
      return response;
    } catch (e) {
      print('Submit Symptoms Error: $e');
      return {
        'success': false,
        'message': 'Failed to submit symptoms: ${e.toString()}',
      };
    }
  }

  // Book appointment
  static Future<Map<String, dynamic>> bookAppointment({
    required int hospitalId,
    required int doctorId,
    required String symptoms,
    required String appointmentTime,
  }) async {
    try {
      final response = await ApiService.post(
        '${ApiConstants.baseUrl}/api/appointments/book',
        body: {
          'hospital_id': hospitalId,
          'doctor_id': doctorId,
          'symptoms': symptoms,
          'appointment_time': appointmentTime,
        },
        requiresAuth: true,
      );
      return response;
    } catch (e) {
      print('Book Appointment Error: $e');
      return {
        'success': false,
        'message': 'Failed to book appointment: ${e.toString()}',
      };
    }
  }

  // Get appointment history
  static Future<Map<String, dynamic>> getAppointmentHistory() async {
    try {
      final response = await ApiService.get(
        '${ApiConstants.baseUrl}/api/appointments/history',
        requiresAuth: true,
      );
      return response;
    } catch (e) {
      print('Get History Error: $e');
      return {
        'success': false,
        'message': 'Failed to get history: ${e.toString()}',
      };
    }
  }

  // Get single appointment
  static Future<Map<String, dynamic>> getAppointment(int appointmentId) async {
    try {
      final response = await ApiService.get(
        '${ApiConstants.baseUrl}/api/appointments/$appointmentId',
        requiresAuth: true,
      );
      return response;
    } catch (e) {
      print('Get Appointment Error: $e');
      return {
        'success': false,
        'message': 'Failed to get appointment: ${e.toString()}',
      };
    }
  }

  // Mark appointment as completed
  static Future<Map<String, dynamic>> markAppointmentComplete(
      int appointmentId) async {
    try {
      final response = await ApiService.put(
        '${ApiConstants.baseUrl}/api/appointments/$appointmentId/mark-complete',
        requiresAuth: true,
      );
      return response;
    } catch (e) {
      print('Mark Complete Error: $e');
      return {
        'success': false,
        'message': 'Failed to mark appointment as complete: ${e.toString()}',
      };
    }
  }

  // Cancel appointment
  static Future<Map<String, dynamic>> cancelAppointment(
      int appointmentId) async {
    try {
      final response = await ApiService.put(
        '${ApiConstants.baseUrl}/api/appointments/$appointmentId/cancel',
        requiresAuth: true,
      );
      return response;
    } catch (e) {
      print('Cancel Appointment Error: $e');
      return {
        'success': false,
        'message': 'Failed to cancel appointment: ${e.toString()}',
      };
    }
  }

  // Get user profile
  static Future<Map<String, dynamic>> getUserProfile() async {
    try {
      final response = await ApiService.get(
        '${ApiConstants.baseUrl}/api/users/profile',
        requiresAuth: true,
      );
      return response;
    } catch (e) {
      print('Get Profile Error: $e');
      return {
        'success': false,
        'message': 'Failed to get profile: ${e.toString()}',
      };
    }
  }

  // Update user profile
  static Future<Map<String, dynamic>> updateUserProfile({
    required String phoneNumber,
    required String bio,
  }) async {
    try {
      final response = await ApiService.post(
        '${ApiConstants.baseUrl}/api/users/profile',
        body: {'phone_number': phoneNumber, 'bio': bio},
        requiresAuth: true,
      );
      return response;
    } catch (e) {
      print('Update Profile Error: $e');
      return {
        'success': false,
        'message': 'Failed to update profile: ${e.toString()}',
      };
    }
  }

  // Get hospital profile
  static Future<Map<String, dynamic>> getHospitalProfile(int hospitalId) async {
    try {
      final response = await ApiService.get(
        '${ApiConstants.baseUrl}/api/hospitals/$hospitalId/profile',
        requiresAuth: true,
      );
      return response;
    } catch (e) {
      print('Get Hospital Profile Error: $e');
      return {
        'success': false,
        'message': 'Failed to get hospital profile: ${e.toString()}',
      };
    }
  }
}