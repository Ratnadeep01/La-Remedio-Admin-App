import 'package:flutter/foundation.dart';
import '../data/repositories/image_repository.dart';
import '../data/models/image_model.dart';
import 'package:image_picker/image_picker.dart';

class ImageProvider extends ChangeNotifier {
  final ImageRepository _repo = ImageRepository();
  
  List<BusinessImage> _businessImages = [];
  List<BusinessImage> _bannerImages = [];
  bool _isLoading = false;
  String? _error;

  List<BusinessImage> get businessImages => _businessImages;
  List<BusinessImage> get bannerImages => _bannerImages;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadImages() async {
    _setLoading(true);
    try {
      final all = await _repo.getImages();
      _businessImages = all.where((i) => i.type == 'normal').toList();
      _bannerImages = all.where((i) => i.type == 'banner').toList();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> uploadImages(List<XFile> files, String type) async {
    _setLoading(true);
    try {
      List<Map<String, dynamic>> fileData = [];
      for (var f in files) {
        final bytes = await f.readAsBytes();
        fileData.add({'bytes': bytes, 'name': f.name});
      }
      
      final newImages = await _repo.uploadImagesWeb(fileData, type);
      if (type == 'normal') {
        _businessImages.addAll(newImages);
      } else {
        _bannerImages.addAll(newImages);
      }
      _error = null;
    } catch (e) {
      _error = e.toString();
      throw Exception(e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteImage(String id) async {
    _setLoading(true);
    try {
      await _repo.deleteImage(id);
      _businessImages.removeWhere((i) => i.id == id);
      _bannerImages.removeWhere((i) => i.id == id);
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      throw Exception(e);
    } finally {
      _setLoading(false);
    }
  }

  void reorderLocal(String type, int oldIdx, int newIdx) {
    if (oldIdx < newIdx) newIdx -= 1;
    if (type == 'normal') {
      final item = _businessImages.removeAt(oldIdx);
      _businessImages.insert(newIdx, item);
    } else {
      final item = _bannerImages.removeAt(oldIdx);
      _bannerImages.insert(newIdx, item);
    }
    notifyListeners();
    
    // Sync with backend
    final list = type == 'normal' ? _businessImages : _bannerImages;
    reorderImages(list.map((e) => e.id).toList());
  }

  Future<void> reorderImages(List<String> imageIds) async {
    _setLoading(true);
    try {
      await _repo.reorderImages(imageIds);
      await loadImages(); // Reload to get fresh DB states
    } catch (e) {
      _error = e.toString();
      throw Exception(e);
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool val) {
    _isLoading = val;
    Future.microtask(() => notifyListeners());
  }
}
