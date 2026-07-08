import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../services/api_service.dart';

/// Provider State Management untuk modul transaksi pesanan (Order).
class OrderProvider extends ChangeNotifier {
  List<OrderModel> _orders = [];             // Daftar riwayat pesanan customer
  OrderModel? _selectedOrder;                // Data detail pesanan yang sedang dipilih/dibuka
  
  bool _isLoadingOrders = false;             // Indikator loading halaman riwayat pesanan (awal)
  bool _isLoadingMore = false;               // Indikator loading ketika memuat halaman pagination berikutnya
  bool _isLoadingDetail = false;             // Indikator loading untuk detail pesanan tunggal
  bool _isPlacingOrder = false;              // Indikator loading saat mengirim data transaksi (checkout)

  int _currentPage = 1;                      // Halaman aktif pagination saat ini
  int _totalPages = 1;                       // Total halaman yang tersedia di server
  bool _hasMore = true;                      // Flag penanda apakah masih ada data halaman berikutnya

  // Cache penyimpanan item pesanan yang dimuat secara malas (lazy loaded) untuk performa
  final Map<String, List<OrderItemModel>> _orderItemsMap = {};
  // Mengetahui apakah detail item untuk pesanan tertentu sedang diambil dari API
  final Map<String, bool> _loadingItemsMap = {};

  List<OrderModel> get orders => _orders;
  OrderModel? get selectedOrder => _selectedOrder;
  bool get isLoadingOrders => _isLoadingOrders;
  bool get isLoadingMore => _isLoadingMore;
  bool get isLoadingDetail => _isLoadingDetail;
  bool get isPlacingOrder => _isPlacingOrder;
  bool get hasMore => _hasMore;

  /// Mendapatkan list item pesanan dari memori lokal (cache) berdasarkan ID pesanan
  List<OrderItemModel>? getOrderItems(String orderId) => _orderItemsMap[orderId];
  /// Memeriksa status loading item pesanan berdasarkan ID pesanan
  bool isOrderItemsLoading(String orderId) => _loadingItemsMap[orderId] ?? false;

  /// Mengambil daftar riwayat pesanan pengguna dari API.
  /// Parameter [reset] digunakan untuk menghapus cache lama dan memulai dari halaman 1.
  Future<void> fetchOrders({bool reset = false}) async {
    if (reset) {
      _currentPage = 1;
      _orders = [];
      _hasMore = true;
      _isLoadingOrders = true;
      notifyListeners();
    } else {
      if (!_hasMore || _isLoadingMore || _isLoadingOrders) return;
      _isLoadingMore = true;
      notifyListeners();
    }

    try {
      final queryParams = {
        'page': _currentPage.toString(),
        'limit': '10',
      };

      final response = await ApiService.instance.get('/orders', queryParams: queryParams);
      final List rawData = response['data'] ?? [];
      final List<OrderModel> fetchedOrders = rawData.map((json) => OrderModel.fromJson(json)).toList();
      
      final pagination = response['pagination'] ?? {};
      _totalPages = pagination['totalPages'] ?? 1;
      _currentPage = (pagination['page'] ?? _currentPage) + 1;
      
      if (fetchedOrders.isEmpty || _currentPage > _totalPages) {
        _hasMore = false;
      }
      
      _orders.addAll(fetchedOrders);
    } catch (e) {
      _hasMore = false;
      rethrow;
    } finally {
      _isLoadingOrders = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Memuat data produk individu dari suatu kartu pesanan di halaman riwayat pesanan (lazy loading).
  /// Mengambil detail deskripsi produk dan gambar untuk melengkapi visual card secara bertahap.
  Future<void> fetchItemsForOrder(String orderId) async {
    if (_orderItemsMap.containsKey(orderId) || (_loadingItemsMap[orderId] ?? false)) {
      return;
    }
    
    _loadingItemsMap[orderId] = true;
    notifyListeners();
    
    try {
      final response = await ApiService.instance.get('/orders/$orderId');
      final order = OrderModel.fromJson(response['data'] ?? {});
      
      final enrichedItems = <OrderItemModel>[];
      for (var item in order.items) {
        if (item.productId.isNotEmpty && item.productDescription.isEmpty) {
          try {
            // Mengambil detail produk dari endpoint /products/:id untuk deskripsi dan gambar
            final prodRes = await ApiService.instance.get('/products/${item.productId}');
            final prodData = prodRes['data'] ?? {};
            enrichedItems.add(item.copyWith(
              productImageUrl: prodData['image_url'] ?? '',
              productDescription: prodData['description'] ?? '',
            ));
          } catch (_) {
            enrichedItems.add(item);
          }
        } else {
          enrichedItems.add(item);
        }
      }
      
      _orderItemsMap[orderId] = enrichedItems;
    } catch (_) {
      _orderItemsMap[orderId] = [];
    } finally {
      _loadingItemsMap[orderId] = false;
      notifyListeners();
    }
  }

  /// Mengambil informasi detail transaksi lengkap (termasuk item belanja) untuk halaman Detail Pesanan.
  Future<void> fetchOrderDetail(String orderId) async {
    _isLoadingDetail = true;
    _selectedOrder = null;
    notifyListeners();
    try {
      final response = await ApiService.instance.get('/orders/$orderId');
      final order = OrderModel.fromJson(response['data'] ?? {});
      
      List<OrderItemModel> items = _orderItemsMap[orderId] ?? [];
      // Jika data item belum di-cache oleh lazy-loader, ambil data produk secara lengkap
      if (items.isEmpty) {
        final enrichedItems = <OrderItemModel>[];
        for (var item in order.items) {
          if (item.productId.isNotEmpty && item.productDescription.isEmpty) {
            try {
              final prodRes = await ApiService.instance.get('/products/${item.productId}');
              final prodData = prodRes['data'] ?? {};
              enrichedItems.add(item.copyWith(
                productImageUrl: prodData['image_url'] ?? '',
                productDescription: prodData['description'] ?? '',
              ));
            } catch (_) {
              enrichedItems.add(item);
            }
          } else {
            enrichedItems.add(item);
          }
        }
        items = enrichedItems;
        _orderItemsMap[orderId] = items;
      }
      
      _selectedOrder = OrderModel(
        id: order.id,
        userId: order.userId,
        status: order.status,
        shippingAddress: order.shippingAddress,
        notes: order.notes,
        totalPrice: order.totalPrice,
        createdAt: order.createdAt,
        updatedAt: order.updatedAt,
        items: items,
      );
    } catch (e) {
      rethrow;
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  /// Mengirim permintaan transaksi belanja baru (Checkout) ke API backend.
  /// Mengembalikan ID transaksi jika checkout sukses.
  Future<String> placeOrder({required String address, String? notes}) async {
    _isPlacingOrder = true;
    notifyListeners();
    try {
      final body = {
        'shipping_address': address,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      };

      final response = await ApiService.instance.post('/orders', body: body);
      final orderData = response['data'] ?? {};
      final order = orderData['order'] ?? orderData;
      final orderId = order['id'] ?? '';
      
      // Me-refresh daftar pesanan agar data transaksi terbaru langsung muncul di halaman riwayat
      fetchOrders(reset: true);
      
      return orderId;
    } catch (e) {
      rethrow;
    } finally {
      _isPlacingOrder = false;
      notifyListeners();
    }
  }
}
