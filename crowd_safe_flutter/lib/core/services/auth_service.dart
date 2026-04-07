import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'api_service.dart';
import '../constants/api_constants.dart';

class AuthService {
  final ApiService _api;
  User? _currentUser;
  String? _token;

  AuthService(this._api);

  User? get currentUser => _currentUser;
  String? get token => _token;

  Future<bool> login(String email, String password) async {
    try {
      final response = await _api.post(ApiConstants.login, data: {
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200) {
        _token = response.data['token'];
        _currentUser = User.fromJson(response.data['user']);
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token!);
        await prefs.setString('user_data', jsonEncode(_currentUser!.toJson()));
        
        return true;
      }
      return false;
    } catch (e) {
      print('Login error: $e');
      return false;
    }
  }

  Future<void> logout() async {
    _token = null;
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
  }

  Future<User?> checkAuth() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('auth_token');
      final userDataStr = prefs.getString('user_data');
      
      if (_token != null && userDataStr != null) {
        _currentUser = User.fromJson(jsonDecode(userDataStr));
        return _currentUser;
      }
      return null;
    } catch (e) {
      print('CheckAuth error: $e');
      return null;
    }
  }
}
