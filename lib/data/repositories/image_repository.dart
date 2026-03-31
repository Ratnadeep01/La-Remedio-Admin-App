import 'package:dio/dio.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../core/network/api_client.dart';
import '../models/image_model.dart';
// Note: For web, we should use bytes instead of File if uploading.
// For simplicity, we assume robust cross-platform multipart usage.

class ImageRepository {
  Future<List<BusinessImage>> getImages({String? type}) async {
    try {
      final response = await apiClient.dio.get('images', queryParameters: type != null ? {'type': type} : null);
      final list = response.data['data'] as List;
      return list.map((e) => BusinessImage.fromJson(e)).toList();
    } catch (e) {
      if (e is DioException && e.response?.statusCode == 404) {
        return []; // No business yet
      }
      throw _handleError(e);
    }
  }

  Future<List<BusinessImage>> uploadImagesWeb(List<Map<String, dynamic>> fileData, String type) async {
    try {
      FormData formData = FormData();
      formData.fields.add(MapEntry('type', type));
      
      for (int i = 0; i < fileData.length; i++) {
        formData.files.add(MapEntry(
          'images',
          MultipartFile.fromBytes(
            fileData[i]['bytes'],
            filename: fileData[i]['name'] ?? 'image_$i.jpg',
          ),
        ));
      }

      final response = await apiClient.dio.post(
        'images',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      
      final list = response.data['data']['images'] as List;
      return list.map((e) => BusinessImage.fromJson(e)).toList();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteImage(String id) async {
    try {
      await apiClient.dio.delete('images/$id');
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> reorderImages(List<String> imageIds) async {
    try {
      await apiClient.dio.put('images/reorder', data: {'imageIds': imageIds});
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
