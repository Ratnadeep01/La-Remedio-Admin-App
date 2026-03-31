import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../models/outlet_models.dart';

class ScheduleRepository {
  Future<List<Schedule>> getSchedules(String outletId, {int days = 15}) async {
    try {
      final response = await apiClient.dio.get('outlets/$outletId/schedules?days=$days');
      final list = response.data['data'] as List;
      return list.map((e) => Schedule.fromJson(e)).toList();
    } catch (e) {
      if (e is DioException && e.response?.statusCode == 404) {
        return []; // No business
      }
      throw _handleError(e);
    }
  }

  Future<void> bulkSetSchedules(String outletId, List<Map<String, dynamic>> schedules) async {
    try {
      await apiClient.dio.post('outlets/$outletId/schedules/bulk', data: {
        'schedules': schedules,
      });
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getWeeklySchedules(String outletId) async {
    try {
      final response = await apiClient.dio.get('outlets/$outletId/weekly-schedules');
      return List<Map<String, dynamic>>.from(response.data['data']);
    } catch (e) { throw _handleError(e); }
  }

  Future<void> setWeeklySchedules(String outletId, List<Map<String, dynamic>> schedules) async {
    try {
      await apiClient.dio.post('outlets/$outletId/weekly-schedules', data: {'schedules': schedules});
    } catch (e) { throw _handleError(e); }
  }

  String _handleError(dynamic error) {
    if (error is DioException && error.response != null) {
      return error.response?.data['message'] ?? 'Network error';
    }
    return error.toString();
  }
}
