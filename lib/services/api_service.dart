import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

/// Layanan API untuk menangani semua request HTTP (GET, POST, PUT, PATCH, DELETE).
/// Menggunakan pola Singleton untuk memastikan hanya ada satu instance ApiService di seluruh aplikasi.
class ApiService {
  // Instance tunggal untuk Singleton
  static final ApiService instance = ApiService._internal();

  // Private constructor untuk mencegah instansiasi langsung dari luar kelas
  ApiService._internal();

  /// Mengambil headers default untuk request API.
  /// Menambahkan token autentikasi (Bearer token) dari SharedPreferences jika tersedia.
  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.keyToken);
    
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    
    // Jika token ada, tambahkan ke header Authorization
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    
    return headers;
  }

  /// Memproses response HTTP dari server.
  /// Melempar exception jika status code bukan sukses (2xx) atau response tidak dapat didecode.
  dynamic _processResponse(http.Response response) {
    final body = response.body;
    final statusCode = response.statusCode;
    
    Map<String, dynamic> jsonResponse;
    try {
      jsonResponse = json.decode(body);
    } catch (_) {
      throw 'Gagal memproses data dari server. Silakan coba lagi.';
    }

    // Jika status code menunjukkan kesuksesan (2xx)
    if (statusCode >= 200 && statusCode < 300) {
      return jsonResponse;
    } else {
      final message = jsonResponse['message'] ?? 'Terjadi kesalahan sistem (${response.statusCode})';
      // Tangani unauthorized error secara khusus (misal: token kedaluwarsa)
      if (statusCode == 401) {
        throw UnauthorizedException(message);
      }
      throw message;
    }
  }

  /// Melakukan request GET ke endpoint tertentu.
  /// Menerima parameter query opsional.
  Future<dynamic> get(String endpoint, {Map<String, String>? queryParams}) async {
    final headers = await _getHeaders();
    
    var uri = Uri.parse('${AppConstants.baseUrl}$endpoint');
    if (queryParams != null) {
      uri = uri.replace(queryParameters: queryParams);
    }

    try {
      final response = await http.get(uri, headers: headers);
      return _processResponse(response);
    } catch (e) {
      if (e is UnauthorizedException) rethrow;
      throw e.toString();
    }
  }

  /// Melakukan request POST ke endpoint tertentu dengan request body opsional.
  Future<dynamic> post(String endpoint, {dynamic body}) async {
    final headers = await _getHeaders();
    final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');

    try {
      final response = await http.post(
        uri,
        headers: headers,
        body: body != null ? json.encode(body) : null,
      );
      return _processResponse(response);
    } catch (e) {
      if (e is UnauthorizedException) rethrow;
      throw e.toString();
    }
  }

  /// Melakukan request PUT ke endpoint tertentu untuk memperbarui data secara keseluruhan.
  Future<dynamic> put(String endpoint, {dynamic body}) async {
    final headers = await _getHeaders();
    final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');
    print('--- API PUT REQUEST ---');
    print('URL: $uri');
    print('Body: ${body != null ? json.encode(body) : "null"}');

    try {
      final response = await http.put(
        uri,
        headers: headers,
        body: body != null ? json.encode(body) : null,
      );
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('-----------------------');
      return _processResponse(response);
    } catch (e) {
      print('PUT Error: $e');
      print('-----------------------');
      if (e is UnauthorizedException) rethrow;
      throw e.toString();
    }
  }

  /// Melakukan request PATCH ke endpoint tertentu untuk memperbarui sebagian data.
  Future<dynamic> patch(String endpoint, {dynamic body}) async {
    final headers = await _getHeaders();
    final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');

    try {
      final response = await http.patch(
        uri,
        headers: headers,
        body: body != null ? json.encode(body) : null,
      );
      return _processResponse(response);
    } catch (e) {
      if (e is UnauthorizedException) rethrow;
      throw e.toString();
    }
  }

  /// Melakukan request DELETE ke endpoint tertentu.
  Future<dynamic> delete(String endpoint) async {
    final headers = await _getHeaders();
    final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');

    try {
      final response = await http.delete(uri, headers: headers);
      return _processResponse(response);
    } catch (e) {
      if (e is UnauthorizedException) rethrow;
      throw e.toString();
    }
  }
}

/// Exception khusus untuk menangani error 401 Unauthorized (token tidak valid atau kedaluwarsa).
class UnauthorizedException implements Exception {
  final String message;
  UnauthorizedException(this.message);

  @override
  String toString() => message;
}
