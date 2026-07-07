import 'package:flutter/material.dart';
import '../models/cart_model.dart';
import '../services/api_service.dart';

class CartProvider extends ChangeNotifier {
  CartModel? _cart;
  bool _isLoading = false;
  bool _isActionLoading = false;

  CartModel? get cart => _cart;
  bool get isLoading => _isLoading;
  bool get isActionLoading => _isActionLoading;

  int get totalItems => _cart?.totalItems ?? 0;
  double get grandTotal => _cart?.grandTotal ?? 0.0;
  List<CartItemModel> get items => _cart?.items ?? [];

  Future<void> fetchCart() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await ApiService.instance.get('/cart');
      _cart = CartModel.fromJson(response['data'] ?? {});
    } catch (_) {
      _cart = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addToCart(String productId, {int quantity = 1}) async {
    _isActionLoading = true;
    notifyListeners();
    try {
      final body = {
        'product_id': productId,
        'quantity': quantity,
      };
      
      await ApiService.instance.post('/cart', body: body);
      await fetchCart();
    } catch (e) {
      rethrow;
    } finally {
      _isActionLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateQuantity(String cartItemId, int quantity) async {
    if (quantity <= 0) {
      await deleteItem(cartItemId);
      return;
    }
    
    String? productId;
    if (_cart != null) {
      for (var item in _cart!.items) {
        if (item.id == cartItemId) {
          productId = item.productId;
          break;
        }
      }
    }
    
    _isActionLoading = true;
    notifyListeners();
    try {
      // 1. Try PUT /cart with body containing product_id
      final body = {
        if (productId != null) 'product_id': productId,
        'cart_item_id': cartItemId,
        'quantity': quantity,
      };
      await ApiService.instance.put('/cart', body: body);
      await fetchCart();
    } catch (e) {
      // 2. Fallback: Try PUT /cart/$cartItemId
      try {
        final body = {'quantity': quantity};
        await ApiService.instance.put('/cart/$cartItemId', body: body);
        await fetchCart();
      } catch (e2) {
        // 3. Fallback: Try PATCH /cart/$cartItemId
        try {
          final body = {'quantity': quantity};
          await ApiService.instance.patch('/cart/$cartItemId', body: body);
          await fetchCart();
        } catch (e3) {
          rethrow;
        }
      }
    } finally {
      _isActionLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteItem(String cartItemId) async {
    _isActionLoading = true;
    notifyListeners();
    try {
      await ApiService.instance.delete('/cart/$cartItemId');
      await fetchCart();
    } catch (e) {
      rethrow;
    } finally {
      _isActionLoading = false;
      notifyListeners();
    }
  }

  Future<void> clearCart() async {
    _isActionLoading = true;
    notifyListeners();
    try {
      await ApiService.instance.delete('/cart');
      _cart = null;
    } catch (e) {
      rethrow;
    } finally {
      _isActionLoading = false;
      await fetchCart();
    }
  }
}
