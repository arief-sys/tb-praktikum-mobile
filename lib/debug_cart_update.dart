import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  print('Starting debug cart update script...');
  const baseUrl = 'https://api-tb-f2wk.onrender.com/api';
  final email = 'test_update_${DateTime.now().millisecondsSinceEpoch}@gmail.com';
  const password = 'password123';
  const name = 'Debug Update User';

  try {
    // 1. Register User
    print('1. Registering user...');
    final regRes = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'full_name': name, 'email': email, 'password': password}),
    );
    print('Register response: ${regRes.statusCode} - ${regRes.body}');

    // 2. Login User
    print('2. Logging in...');
    final loginRes = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'email': email, 'password': password}),
    );
    print('Login response: ${loginRes.statusCode} - ${loginRes.body}');
    final loginBody = json.decode(loginRes.body);
    final token = loginBody['data']['access_token'];

    // 3. Fetch product
    print('3. Fetching product...');
    final prodRes = await http.get(Uri.parse('$baseUrl/products?limit=1'), headers: {'Authorization': 'Bearer $token'});
    final productId = json.decode(prodRes.body)['data'][0]['id'];

    // 4. Add to cart
    print('4. Adding to cart...');
    final addRes = await http.post(
      Uri.parse('$baseUrl/cart'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: json.encode({'product_id': productId, 'quantity': 1}),
    );
    final addData = json.decode(addRes.body)['data'];
    final cartItemId = addData['id'];
    print('Cart Item ID: $cartItemId');

    // 5. Test update method 1: PUT /cart/:id with body {quantity: 2}
    print('\n--- TESTING METHOD 1: PUT /cart/$cartItemId with body {quantity: 2} ---');
    final res1 = await http.put(
      Uri.parse('$baseUrl/cart/$cartItemId'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: json.encode({'quantity': 2}),
    );
    print('Response Method 1: ${res1.statusCode} - ${res1.body}');

    // 6. Test update method 2: PUT /cart with body {product_id: productId, quantity: 2}
    print('\n--- TESTING METHOD 2: PUT /cart with body {product_id: productId, quantity: 2} ---');
    final res2 = await http.put(
      Uri.parse('$baseUrl/cart'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: json.encode({'product_id': productId, 'quantity': 2}),
    );
    print('Response Method 2: ${res2.statusCode} - ${res2.body}');

    // 7. Test update method 3: PUT /cart with body {cart_item_id: cartItemId, quantity: 2}
    print('\n--- TESTING METHOD 3: PUT /cart with body {cart_item_id: cartItemId, quantity: 2} ---');
    final res3 = await http.put(
      Uri.parse('$baseUrl/cart'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: json.encode({'cart_item_id': cartItemId, 'quantity': 2}),
    );
    print('Response Method 3: ${res3.statusCode} - ${res3.body}');

    // 8. Test update method 4: PUT /cart/item/:id with body {quantity: 2}
    print('\n--- TESTING METHOD 4: PUT /cart/item/$cartItemId with body {quantity: 2} ---');
    final res4 = await http.put(
      Uri.parse('$baseUrl/cart/item/$cartItemId'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: json.encode({'quantity': 2}),
    );
    print('Response Method 4: ${res4.statusCode} - ${res4.body}');

  } catch (e) {
    print('Error: $e');
  }
}
