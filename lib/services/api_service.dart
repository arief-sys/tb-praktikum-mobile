import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class ApiService {
  static final ApiService instance = ApiService._internal();

  ApiService._internal();

  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.keyToken);
    
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    
    return headers;
  }

  dynamic _processResponse(http.Response response) {
    final body = response.body;
    final statusCode = response.statusCode;
    
    Map<String, dynamic> jsonResponse;
    try {
      jsonResponse = json.decode(body);
    } catch (_) {
      throw 'Gagal memproses data dari server. Silakan coba lagi.';
    }

    if (statusCode >= 200 && statusCode < 300) {
      return jsonResponse;
    } else {
      final message = jsonResponse['message'] ?? 'Terjadi kesalahan sistem (${response.statusCode})';
      if (statusCode == 401) {
        throw UnauthorizedException(message);
      }
      throw message;
    }
  }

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

  Future<dynamic> put(String endpoint, {dynamic body}) async {
    final headers = await _getHeaders();
    final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');

    try {
      final response = await http.put(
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

class UnauthorizedException implements Exception {
  final String message;
  UnauthorizedException(this.message);

  @override
  String toString() => message;
}
