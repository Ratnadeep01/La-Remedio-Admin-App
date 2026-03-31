import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../models/auth_models.dart';

class AuthRepository {
  Future<void> sendOtp(String phone) async {
    try {
      await apiClient.dio.post('auth/send-otp', data: {'phone': phone});
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> verifyOtp(String phone, String otp) async {
    try {
      final response = await apiClient.dio.post('auth/verify-otp', data: {
        'phone': phone,
        'otp': otp,
      });
      return response.data['data'];
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<User> getCurrentUser() async {
    try {
      final response = await apiClient.dio.get('auth/me');
      return User.fromJson(response.data['data']);
    } catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(dynamic error) {
    if (error is DioException && error.response != null) {
      return error.response?.data['message'] ?? 'Network request failed';
    }
    return error.toString();
  }
}
