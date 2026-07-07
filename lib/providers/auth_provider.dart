import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  String? _token;
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;

  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  AuthProvider() {
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(AppConstants.keyToken);
    _isDarkMode = prefs.getBool(AppConstants.keyDarkMode) ?? false;
    
    if (_token != null) {
      final name = prefs.getString(AppConstants.keyUserName) ?? '';
      final email = prefs.getString(AppConstants.keyUserEmail) ?? '';
      final phone = prefs.getString(AppConstants.keyUserPhone) ?? '';
      final avatar = prefs.getString(AppConstants.keyUserAvatar) ?? '';
      final role = prefs.getString(AppConstants.keyUserRole) ?? 'customer';

      _currentUser = UserModel(
        id: '',
        email: email,
        fullName: name,
        phone: phone,
        avatarUrl: avatar,
        roleName: role,
        createdAt: '',
        updatedAt: '',
      );
    }
    notifyListeners();
  }

  Future<void> toggleTheme(bool value) async {
    _isDarkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyDarkMode, value);
    notifyListeners();
  }

  Future<void> register(String fullName, String email, String password) async {
    _setLoading(true);
    try {
      final body = {
        'full_name': fullName,
        'email': email,
        'password': password,
      };
      
      await ApiService.instance.post('/auth/register', body: body);
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> login(String email, String password) async {
    _setLoading(true);
    try {
      final body = {
        'email': email,
        'password': password,
      };
      
      final response = await ApiService.instance.post('/auth/login', body: body);
      final responseData = response['data'] ?? {};
      
      _token = responseData['access_token'];
      final userJson = responseData['user'] ?? {};
      _currentUser = UserModel.fromJson(userJson);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.keyToken, _token!);
      if (responseData['refresh_token'] != null) {
        await prefs.setString(AppConstants.keyRefreshToken, responseData['refresh_token']);
      }
      await prefs.setString(AppConstants.keyUserName, _currentUser!.fullName);
      await prefs.setString(AppConstants.keyUserEmail, _currentUser!.email);
      await prefs.setString(AppConstants.keyUserPhone, _currentUser!.phone);
      await prefs.setString(AppConstants.keyUserAvatar, _currentUser!.avatarUrl);
      await prefs.setString(AppConstants.keyUserRole, _currentUser!.roleName);

      notifyListeners();
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> fetchProfile() async {
    _setLoading(true);
    try {
      final response = await ApiService.instance.get('/auth/profile');
      final userData = response['data'] ?? {};
      _currentUser = UserModel.fromJson(userData);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.keyUserName, _currentUser!.fullName);
      await prefs.setString(AppConstants.keyUserEmail, _currentUser!.email);
      await prefs.setString(AppConstants.keyUserPhone, _currentUser!.phone);
      await prefs.setString(AppConstants.keyUserAvatar, _currentUser!.avatarUrl);
      await prefs.setString(AppConstants.keyUserRole, _currentUser!.roleName);

      notifyListeners();
    } catch (e) {
      if (e is UnauthorizedException) {
        logout();
      }
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateProfile({required String fullName, required String phone, String? avatarUrl}) async {
    _setLoading(true);
    try {
      final body = {
        'full_name': fullName,
        'phone': phone,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
      };

      final response = await ApiService.instance.put('/auth/profile', body: body);
      final userData = response['data'] ?? {};
      _currentUser = UserModel.fromJson(userData);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.keyUserName, _currentUser!.fullName);
      await prefs.setString(AppConstants.keyUserPhone, _currentUser!.phone);
      if (avatarUrl != null) {
        await prefs.setString(AppConstants.keyUserAvatar, _currentUser!.avatarUrl);
      }

      notifyListeners();
    } catch (e) {
      if (e is UnauthorizedException) {
        logout();
      }
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    try {
      await ApiService.instance.post('/auth/logout');
    } catch (_) {
    } finally {
      _currentUser = null;
      _token = null;
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.keyToken);
      await prefs.remove(AppConstants.keyRefreshToken);
      await prefs.remove(AppConstants.keyUserName);
      await prefs.remove(AppConstants.keyUserEmail);
      await prefs.remove(AppConstants.keyUserPhone);
      await prefs.remove(AppConstants.keyUserAvatar);
      await prefs.remove(AppConstants.keyUserRole);
      
      _setLoading(false);
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
