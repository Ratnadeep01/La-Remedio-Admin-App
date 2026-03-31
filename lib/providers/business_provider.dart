import 'package:flutter/foundation.dart';
import '../data/repositories/business_repository.dart';
import '../data/models/auth_models.dart';

class BusinessProvider extends ChangeNotifier {
  final BusinessRepository _repo = BusinessRepository();
  
  Business? _business;
  bool _isLoading = false;
  String? _error;

  Business? get business => _business;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadBusiness() async {
    _setLoading(true);
    try {
      _business = await _repo.getBusinessProfile();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> saveBusiness(String name, String type, String about, String? subCategory) async {
    _setLoading(true);
    try {
      if (_business == null) {
        _business = await _repo.createBusiness(name, type, about, subCategory);
      } else {
        _business = await _repo.updateBusiness(name, type, about, subCategory);
      }
      _error = null;
    } catch (e) {
      _error = e.toString();
      throw Exception(e); // Rethrow to show snackbar
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateAmenities(List<String> amenities) async {
    _setLoading(true);
    try {
      await _repo.updateAmenities(amenities);
      await loadBusiness(); // Reload full profile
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
