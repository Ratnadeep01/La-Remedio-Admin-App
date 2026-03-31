import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/repositories/auth_repository.dart';
import '../data/models/auth_models.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repo = AuthRepository();
  
  User? _user;
  bool _isAuthenticated = false;
  bool _isLoading = true; // start loading to check local storage

  User? get user => _user;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    _setLoading(true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token != null) {
        _user = await _repo.getCurrentUser();
        _isAuthenticated = true;
      }
    } catch (e) {
      // Token invalid or network error, clear it
      await logout();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> sendOtp(String phone) async {
    _setLoading(true);
    try {
      await _repo.sendOtp(phone);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> verifyOtp(String phone, String otp) async {
    _setLoading(true);
    try {
      final data = await _repo.verifyOtp(phone, otp);
      final token = data['token'];
      _user = User.fromJson(data['user']);
      _isAuthenticated = true;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    _user = null;
    _isAuthenticated = false;
    notifyListeners();
  }

  void _setLoading(bool val) {
    _isLoading = val;
    Future.microtask(() => notifyListeners());
  }
}
