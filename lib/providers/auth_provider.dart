import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  AppUser? _user;
  bool _isLoading = false;

  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;

  AuthProvider() {
    _loadUser();
  }

  Future<void> _applyEnterpriseOverride() async {
    if (_user == null) return;

    final prefs = await SharedPreferences.getInstance();
    final override = prefs.getBool('is_enterprise_override') ?? false;

    if (override) {
      _user = AppUser(
        firstName: _user!.firstName,
        lastName: _user!.lastName,
        email: _user!.email,
        isEnterprise: true,
      );
    }
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null || token.isEmpty) {
      _user = null;
      notifyListeners();
      return;
    }

    try {
      final response = await _apiService.getProfile();
      _user = AppUser.fromJson(response.data);
      await _applyEnterpriseOverride();
    } catch (e) {
      debugPrint("Load user error: $e");
      _user = null;
    }

    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.login(email, password);
      final response = await _apiService.getProfile();
      _user = AppUser.fromJson(response.data);
      await _applyEnterpriseOverride();
    } catch (e) {
      debugPrint("Login error: $e");
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signUp(String fn, String ln, String email, String pass) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.register({
        'FirstName': fn,
        'LastName': ln,
        'Email': email,
        'Password': pass,
      });
    } catch (e) {
      debugPrint("Sign up error: $e");
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> simulateUpgradeToEnterprise() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_enterprise_override', true);

    if (_user != null) {
      _user = AppUser(
        firstName: _user!.firstName,
        lastName: _user!.lastName,
        email: _user!.email,
        isEnterprise: true,
      );
      notifyListeners();
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('is_enterprise_override');
    _user = null;
    notifyListeners();
  }
}