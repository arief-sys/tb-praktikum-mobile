import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  print('Starting Swagger JSON fetcher...');
  const baseUrl = 'https://api-tb-f2wk.onrender.com';
  final paths = ['/api-docs-json', '/api-json', '/swagger.json', '/api-docs/json'];
  
  for (var path in paths) {
    try {
      print('Trying $baseUrl$path...');
      final res = await http.get(Uri.parse('$baseUrl$path'));
      print('Status: ${res.statusCode}');
      if (res.statusCode == 200) {
        print('SUCCESS! Found JSON at $path.');
        final data = json.decode(res.body);
        final pathsMap = data['paths'] as Map<String, dynamic>? ?? {};
        print('--- API ENDPOINTS ---');
        pathsMap.forEach((key, value) {
          print('$key: ${value.keys.toList()}');
        });
        print('---------------------');
        return;
      }
    } catch (e) {
      print('Error on $path: $e');
    }
  }
  print('Failed to fetch swagger JSON.');
}
