import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  String? _token;
  bool _isLoading = false;

  /// Mendapatkan data pengguna yang sedang login.
  UserModel? get currentUser => _currentUser;

  /// Mendapatkan token akses JWT.
  String? get token => _token;

  /// Status loading untuk aksi autentikasi.
  bool get isLoading => _isLoading;

  /// Memeriksa apakah pengguna sudah terautentikasi (memiliki token).
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;

  bool _isDarkMode = false;

  /// Status apakah aplikasi menggunakan tema gelap.
  bool get isDarkMode => _isDarkMode;

  AuthProvider() {
    _loadPreferences();
  }

  /// Memuat token, preferensi tema, dan profil pengguna dari penyimpanan lokal (SharedPreferences).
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

  /// Mengubah preferensi tema aplikasi (gelap/terang) dan menyimpannya secara lokal.
  Future<void> toggleTheme(bool value) async {
    _isDarkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyDarkMode, value);
    notifyListeners();
  }

  /// Melakukan pendaftaran akun pengguna baru.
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

  /// Melakukan proses masuk/login pengguna ke dalam aplikasi.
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

  /// Mengambil data profil terbaru pengguna dari API.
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

  /// Memperbarui data profil pengguna ke server dan menyimpan perubahan secara lokal.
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

  /// Melakukan logout, menghapus data sesi pengguna baik dari memori maupun penyimpanan lokal.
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

  /// Mengubah status loading dan memicu pembaruan UI.
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
