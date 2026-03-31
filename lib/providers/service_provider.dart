import 'package:flutter/cupertino.dart';

import '../data/models/service_models.dart';
import '../data/repositories/service_repository.dart';

class ServiceProvider extends ChangeNotifier {
  final ServiceRepository _repo = ServiceRepository();

  List<ServiceNode> _services = [];
  List<Map<String, dynamic>> _defaultServices = [];
  bool _isLoading = false;
  String? _error;

  List<ServiceNode> get services => _services;
  List<Map<String, dynamic>> get defaultServices => _defaultServices;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadOverview() async {
    _setLoading(true);
    try {
      // Parallel load default options and the user's specific hierarchy
      final results = await Future.wait([
        _repo.getDefaultServices(),
        _repo.getServicesTree(),
      ]);
      _defaultServices = results[0] as List<Map<String, dynamic>>;
      _services = results[1] as List<ServiceNode>;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  // Reloads just the service tree after mutations
  Future<void> reloadTree() async {
    _setLoading(true);
    try {
      _services = await _repo.getServicesTree();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<ServiceNode> createService({
    String? defaultServiceId,
    required String name,
    bool isCustom = false,
  }) async {
    _setLoading(true);
    try {
      final s = await _repo.createService(
        defaultServiceId: defaultServiceId,
        name: name,
        isCustom: isCustom,
      );
      await reloadTree();
      return s;
    } catch (e) {
      _error = e.toString();
      throw Exception(e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> createBulkService(Map<String, dynamic> data) async {
    _setLoading(true);
    try {
      await _repo.bulkCreateService(data);
      await reloadTree();
    } catch (e) {
      _error = e.toString();
      throw Exception(e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteService(String id) async {
    _setLoading(true);
    try {
      await _repo.deleteService(id);
      await reloadTree();
    } catch (e) {
      _error = e.toString();
      throw Exception(e);
    } finally {
      _setLoading(false);
    }
  }

  // Add more granular functions (create category, etc.)
  Future<CategoryNode> createCategory(String serviceId, String title) async {
    _setLoading(true);
    try {
      final c = await _repo.createCategory(serviceId, title);
      await reloadTree();
      return c;
    } catch (e) {
      throw Exception(e);
    } finally {
      _setLoading(false);
    }
  }

  Future<SubCategoryNode> createSubCategory({
    required String serviceId,
    String? categoryId,
    required String title,
    String? description,
    required double price,
    required String gender,
    bool isCustomizable = false,
  }) async {
    _setLoading(true);
    try {
      final res = await _repo.createSubCategory(
        serviceId: serviceId,
        categoryId: categoryId,
        title: title,
        description: description,
        price: price,
        gender: gender,
      );
      if (isCustomizable) {
        await _repo.createCustomisable(res.id, 'Add-ons');
      }
      await reloadTree();
      return res;
    } catch (e) {
      throw Exception(e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> createCustomisable(String subCatId, String title) async {
    print('DEBUG: createCustomisable subCatId: $subCatId, title: $title');
    _setLoading(true);
    try {
      await _repo.createCustomisable(subCatId, title);
      await reloadTree();
    } catch (e) {
      print('ERROR: createCustomisable: $e');
      throw Exception(e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> createCustomisableItem(
    String custId,
    String name,
    double price,
  ) async {
    print(
      'DEBUG: createCustomisableItem custId: $custId, name: $name, price: $price',
    );
    _setLoading(true);
    try {
      await _repo.createCustomisableItem(custId, name, price);
      await reloadTree();
    } catch (e) {
      print('ERROR: createCustomisableItem: $e');
      throw Exception(e);
    } finally {
      _setLoading(false);
    }
  }

  // Deletions
  Future<void> deleteCategory(String id) async {
    _setLoading(true);
    try {
      await _repo.deleteCategory(id);
      await reloadTree();
    } catch (e) {
      throw Exception(e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteSubCategory(String id) async {
    _setLoading(true);
    try {
      await _repo.deleteSubCategory(id);
      await reloadTree();
    } catch (e) {
      throw Exception(e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteCustomisable(String id) async {
    _setLoading(true);
    try {
      await _repo.deleteCustomisable(id);
      await reloadTree();
    } catch (e) {
      throw Exception(e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteCustomisableItem(String id) async {
    _setLoading(true);
    try {
      await _repo.deleteCustomisableItem(id);
      await reloadTree();
    } catch (e) {
      throw Exception(e);
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool val) {
    _isLoading = val;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }
}
