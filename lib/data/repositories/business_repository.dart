import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../models/auth_models.dart';

class BusinessRepository {
  Future<Business?> getBusinessProfile() async {
    try {
      final response = await apiClient.dio.get('business');
      return Business.fromJson(response.data['data']);
    } catch (e) {
      if (e is DioException && e.response?.statusCode == 404) {
        return null;
      }
      throw _handleError(e);
    }
  }

  Future<Business> createBusiness(String name, String type, String about, String? subCategory) async {
    try {
      final response = await apiClient.dio.post('business', data: {
        'name': name,
        'type': type,
        'about': about,
        'sub_category': subCategory,
      });
      return Business.fromJson(response.data['data']);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Business> updateBusiness(String name, String type, String about, String? subCategory) async {
    try {
      final response = await apiClient.dio.put('business', data: {
        'name': name,
        'type': type,
        'about': about,
        'sub_category': subCategory,
      });
      return Business.fromJson(response.data['data']);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> updateAmenities(List<String> amenities) async {
    try {
      await apiClient.dio.put('business/amenities', data: {
        'amenities': amenities,
      });
    } catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(dynamic error) {
    if (error is DioException && error.response != null) {
      return error.response?.data['message'] ?? 'Network error';
    }
    return error.toString();
  }
}
