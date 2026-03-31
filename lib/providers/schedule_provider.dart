import 'package:flutter/foundation.dart';
import '../data/repositories/schedule_repository.dart';
import '../data/models/outlet_models.dart';

class ScheduleProvider extends ChangeNotifier {
  final ScheduleRepository _repo = ScheduleRepository();
  
  List<Schedule> _schedules = [];
  List<Map<String, dynamic>> _weeklySchedules = [];
  bool _isLoading = false;
  String? _error;

  List<Schedule> get schedules => _schedules;
  List<Map<String, dynamic>> get weeklySchedules => _weeklySchedules;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadSchedules(String outletId) async {
    _setLoading(true);
    try {
      _schedules = await _repo.getSchedules(outletId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadWeeklySchedules(String outletId) async {
    _setLoading(true);
    try {
      _weeklySchedules = await _repo.getWeeklySchedules(outletId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateWeeklySchedules(String outletId, List<Map<String, dynamic>> schedules) async {
    _setLoading(true);
    try {
      await _repo.setWeeklySchedules(outletId, schedules);
      await loadWeeklySchedules(outletId);
      await loadSchedules(outletId);
      _error = null;
    } catch (e) {
      _error = e.toString();
      throw Exception(e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> bulkSetSchedules(String outletId, List<Map<String, dynamic>> modifications) async {
    _setLoading(true);
    try {
      await _repo.bulkSetSchedules(outletId, modifications);
      await loadSchedules(outletId); // Refresh after bulk operations
    } catch (e) {
      _error = e.toString();
      throw Exception(e);
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool val) {
    _isLoading = val;
    Future.microtask(() {
      if (hasListeners) notifyListeners();
    });
  }
}
