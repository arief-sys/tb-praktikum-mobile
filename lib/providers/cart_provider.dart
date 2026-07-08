import 'package:flutter/material.dart';
import '../models/cart_model.dart';
import '../services/api_service.dart';

class CartProvider extends ChangeNotifier {
  CartModel? _cart;
  bool _isLoading = false;
  bool _isActionLoading = false;

  /// Data keranjang belanja saat ini.
  CartModel? get cart => _cart;

  /// Status loading saat memuat data keranjang.
  bool get isLoading => _isLoading;

  /// Status loading untuk aksi pada keranjang (tambah, update, hapus).
  bool get isActionLoading => _isActionLoading;

  /// Total item (kuantitas) unik dalam keranjang.
  int get totalItems => _cart?.totalItems ?? 0;

  /// Total harga belanjaan dalam keranjang.
  double get grandTotal => _cart?.grandTotal ?? 0.0;

  /// Daftar item belanjaan yang ada di dalam keranjang.
  List<CartItemModel> get items => _cart?.items ?? [];

  /// Mengambil data keranjang belanja milik pengguna dari API.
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

  /// Menambahkan produk ke dalam keranjang belanja.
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

  /// Memperbarui jumlah (kuantitas) item yang ada di dalam keranjang.
  Future<void> updateQuantity(String cartItemId, int quantity) async {
    if (quantity <= 0) {
      await deleteItem(cartItemId);
      return;
    }
    
    _isActionLoading = true;
    notifyListeners();
    try {
      // Secara langsung memanggil endpoint resmi PUT /cart/{id} untuk memperbarui kuantitas
      final body = {'quantity': quantity};
      await ApiService.instance.put('/cart/$cartItemId', body: body);
      await fetchCart();
    } catch (e) {
      rethrow;
    } finally {
      _isActionLoading = false;
      notifyListeners();
    }
  }

  /// Menghapus item tertentu dari keranjang belanja.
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

  /// Mengosongkan semua item yang ada di dalam keranjang belanja.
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
