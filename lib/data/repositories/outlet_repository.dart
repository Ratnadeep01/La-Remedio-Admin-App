import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../models/outlet_models.dart';

class OutletRepository {
  Future<List<Outlet>> getOutlets() async {
    try {
      final response = await apiClient.dio.get('outlets');
      final list = response.data['data'] as List;
      return list.map((e) => Outlet.fromJson(e)).toList();
    } catch (e) {
      if (e is DioException && e.response?.statusCode == 404) {
        return [];
      }
      throw _handleError(e);
    }
  }

  Future<Outlet> createOutlet(Map<String, dynamic> data) async {
    try {
      final response = await apiClient.dio.post('outlets', data: data);
      return Outlet.fromJson(response.data['data']);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Outlet> updateOutlet(String id, Map<String, dynamic> data) async {
    try {
      final response = await apiClient.dio.put('outlets/$id', data: data);
      return Outlet.fromJson(response.data['data']);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteOutlet(String id) async {
    try {
      await apiClient.dio.delete('outlets/$id');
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
