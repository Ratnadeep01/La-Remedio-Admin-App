import 'package:flutter/foundation.dart';
import '../data/repositories/outlet_repository.dart';
import '../data/models/outlet_models.dart';

class OutletProvider extends ChangeNotifier {
  final OutletRepository _repo = OutletRepository();
  
  List<Outlet> _outlets = [];
  bool _isLoading = false;
  String? _error;

  List<Outlet> get outlets => _outlets;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadOutlets() async {
    _setLoading(true);
    try {
      _outlets = await _repo.getOutlets();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> createOutlet(Map<String, dynamic> data) async {
    _setLoading(true);
    try {
      final newOutlet = await _repo.createOutlet(data);
      _outlets.add(newOutlet);
      _error = null;
    } catch (e) {
      _error = e.toString();
      throw Exception(e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateOutlet(String id, Map<String, dynamic> data) async {
    _setLoading(true);
    try {
      final updated = await _repo.updateOutlet(id, data);
      final index = _outlets.indexWhere((o) => o.id == id);
      if (index != -1) {
        _outlets[index] = updated;
      }
      _error = null;
    } catch (e) {
      _error = e.toString();
      throw Exception(e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteOutlet(String id) async {
    _setLoading(true);
    try {
      await _repo.deleteOutlet(id);
      _outlets.removeWhere((o) => o.id == id);
      _error = null;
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
