import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../models/service_models.dart';

class ServiceRepository {
  Future<List<Map<String, dynamic>>> getDefaultServices() async {
    try {
      final response = await apiClient.dio.get('services/defaults');
      return List<Map<String, dynamic>>.from(response.data['data']);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<ServiceNode>> getServicesTree() async {
    try {
      final response = await apiClient.dio.get('services');
      final list = response.data['data'] as List;
      return list.map((e) => ServiceNode.fromJson(e)).toList();
    } catch (e) {
      if (e is DioException && e.response?.statusCode == 404) {
        return []; // No business
      }
      throw _handleError(e);
    }
  }

  Future<ServiceNode> createService({
    String? defaultServiceId,
    required String name,
    bool isCustom = false,
  }) async {
    try {
      final response = await apiClient.dio.post('services', data: {
        'defaultServiceId': defaultServiceId,
        'name': name,
        'isCustom': isCustom,
      });
      return ServiceNode.fromJson(response.data['data']);
    } catch (e) { throw _handleError(e); }
  }

  Future<void> bulkCreateService(Map<String, dynamic> data) async {
    try {
      await apiClient.dio.post('services/bulk', data: data);
    } catch (e) { throw _handleError(e); }
  }

  Future<void> deleteService(String id) async {
    try { await apiClient.dio.delete('services/$id'); } catch (e) { throw _handleError(e); }
  }

  // --- Categories ---
  Future<CategoryNode> createCategory(String serviceId, String title) async {
    try {
      final response = await apiClient.dio.post('services/$serviceId/categories', data: {'title': title});
      return CategoryNode.fromJson(response.data['data']);
    } catch (e) { throw _handleError(e); }
  }

  Future<void> deleteCategory(String id) async {
    try { await apiClient.dio.delete('categories/$id'); } catch (e) { throw _handleError(e); }
  }

  // --- SubCategories ---
  Future<SubCategoryNode> createSubCategory({
    required String serviceId,
    String? categoryId,
    required String title,
    String? description,
    required double price,
    required String gender,
  }) async {
    try {
      final response = await apiClient.dio.post('services/$serviceId/sub-categories', data: {
        'categoryId': categoryId,
        'title': title,
        'description': description ?? '',
        'price': price,
        'gender': gender,
      });
      return SubCategoryNode.fromJson(response.data['data']);
    } catch (e) { throw _handleError(e); }
  }

  Future<void> deleteSubCategory(String id) async {
    try { await apiClient.dio.delete('sub-categories/$id'); } catch (e) { throw _handleError(e); }
  }

  // --- Customisables ---
  Future<void> createCustomisable(String subCatId, String title) async {
    try {
      await apiClient.dio.post('sub-categories/$subCatId/customisables', data: {'shortTitle': title});
    } catch (e) { throw _handleError(e); }
  }

  Future<void> deleteCustomisable(String id) async {
    try { await apiClient.dio.delete('customisables/$id'); } catch (e) { throw _handleError(e); }
  }

  // --- Items ---
  Future<void> createCustomisableItem(String custId, String name, double price) async {
    try {
      await apiClient.dio.post('customisables/$custId/items', data: {
        'itemName': name,
        'startingPrice': price,
      });
    } catch (e) { throw _handleError(e); }
  }

  Future<void> deleteCustomisableItem(String id) async {
    try { await apiClient.dio.delete('customisable-items/$id'); } catch (e) { throw _handleError(e); }
  }

  String _handleError(dynamic error) {
    if (error is DioException && error.response != null) {
      final msg = error.response?.data['message'];
      if (msg is List) return msg.join(', ');
      return msg ?? 'Network error';
    }
    return error.toString();
  }
}
