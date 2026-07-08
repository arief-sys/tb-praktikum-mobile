import 'package:flutter/material.dart';
import '../models/dashboard_model.dart';
import '../models/order_model.dart';
import '../services/api_service.dart';

/// Provider State Management khusus untuk panel Administrator (Admin).
class AdminProvider extends ChangeNotifier {
  DashboardStatsModel? _stats;               // Data statistik toko (total revenue, orders, products, users)
  List<TopProductModel> _topProducts = [];   // Daftar produk paling laris (berdasarkan kuantitas terjual)
  List<OrderModel> _adminOrders = [];        // Daftar seluruh pesanan dari semua customer (untuk manajemen admin)
  
  bool _isLoadingStats = false;              // Indikator loading data statistik toko
  bool _isLoadingTopProducts = false;        // Indikator loading data produk terlaris
  bool _isLoadingOrders = false;             // Indikator loading awal data pesanan semua user
  bool _isLoadingMoreOrders = false;         // Indikator loading pagination riwayat pesanan admin
  bool _isUpdatingStatus = false;            // Indikator loading saat admin mengganti status transaksi

  int _currentPage = 1;                      // Halaman aktif pagination untuk daftar pesanan admin
  int _totalPages = 1;                       // Total halaman daftar pesanan admin yang ada di server
  bool _hasMoreOrders = true;                // Flag penanda apakah masih ada daftar pesanan halaman berikutnya
  String? _selectedStatusFilter;             // Filter status aktif saat ini (null berarti semua pesanan)

  DashboardStatsModel? get stats => _stats;
  List<TopProductModel> get topProducts => _topProducts;
  List<OrderModel> get adminOrders => _adminOrders;
  
  bool get isLoadingStats => _isLoadingStats;
  bool get isLoadingTopProducts => _isLoadingTopProducts;
  bool get isLoadingOrders => _isLoadingOrders;
  bool get isLoadingMoreOrders => _isLoadingMoreOrders;
  bool get isUpdatingStatus => _isUpdatingStatus;
  bool get hasMoreOrders => _hasMoreOrders;
  String? get selectedStatusFilter => _selectedStatusFilter;

  /// Mengambil data rekapitulasi statistik toko (Revenue, Orders, Products, Users) dari API.
  Future<void> fetchStats() async {
    _isLoadingStats = true;
    notifyListeners();
    try {
      final response = await ApiService.instance.get('/dashboard/stats');
      _stats = DashboardStatsModel.fromJson(response['data'] ?? {});
    } catch (e) {
      rethrow;
    } finally {
      _isLoadingStats = false;
      notifyListeners();
    }
  }

  /// Mengambil daftar 10 produk paling laris di toko BinaMart.
  Future<void> fetchTopProducts() async {
    _isLoadingTopProducts = true;
    notifyListeners();
    try {
      final response = await ApiService.instance.get('/dashboard/top-products', queryParams: {'limit': '10'});
      final dataObj = response['data'] ?? {};
      // Memetakan array produk terlaris dari key bersarang 'products' dalam data respon API
      final List rawData = dataObj is Map ? (dataObj['products'] ?? []) : (response['data'] ?? []);
      _topProducts = rawData.map((json) => TopProductModel.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    } finally {
      _isLoadingTopProducts = false;
      notifyListeners();
    }
  }

  /// Memilih filter status pesanan pada panel manajemen pesanan admin.
  void selectStatusFilter(String? status) {
    _selectedStatusFilter = status;
    fetchAdminOrders(reset: true);
  }

  /// Mengambil semua riwayat transaksi pesanan customer untuk dikelola oleh admin.
  /// Parameter [reset] digunakan untuk menghapus data lama dan memulai dari halaman awal.
  Future<void> fetchAdminOrders({bool reset = false}) async {
    if (reset) {
      _currentPage = 1;
      _adminOrders = [];
      _hasMoreOrders = true;
      _isLoadingOrders = true;
      notifyListeners();
    } else {
      if (!_hasMoreOrders || _isLoadingMoreOrders || _isLoadingOrders) return;
      _isLoadingMoreOrders = true;
      notifyListeners();
    }

    try {
      final Map<String, String> queryParams = {
        'page': _currentPage.toString(),
        'limit': '10',
      };
      
      if (_selectedStatusFilter != null) {
        queryParams['status'] = _selectedStatusFilter!;
      }

      final response = await ApiService.instance.get('/orders/admin/all', queryParams: queryParams);
      final List rawData = response['data'] ?? [];
      final List<OrderModel> fetchedOrders = rawData.map((json) => OrderModel.fromJson(json)).toList();

      final pagination = response['pagination'] ?? {};
      _totalPages = pagination['totalPages'] ?? 1;
      _currentPage = (pagination['page'] ?? _currentPage) + 1;
      
      if (fetchedOrders.isEmpty || _currentPage > _totalPages) {
        _hasMoreOrders = false;
      }
      
      _adminOrders.addAll(fetchedOrders);
    } catch (e) {
      _hasMoreOrders = false;
      rethrow;
    } finally {
      _isLoadingOrders = false;
      _isLoadingMoreOrders = false;
      notifyListeners();
    }
  }

  /// Memvalidasi perpindahan status pesanan apakah sah berdasarkan aturan bisnis e-commerce.
  /// Aturan:
  /// - Status 'delivered' atau 'cancelled' adalah status akhir dan tidak dapat diubah lagi.
  /// - 'pending' hanya boleh berubah ke 'processing' atau langsung 'cancelled'.
  /// - 'processing' hanya boleh berubah ke 'shipped' atau 'cancelled'.
  /// - 'shipped' hanya boleh berubah ke 'delivered'.
  bool isValidTransition(String currentStatus, String targetStatus) {
    if (currentStatus == targetStatus) return true;
    if (currentStatus == 'delivered' || currentStatus == 'cancelled') return false;

    if (currentStatus == 'pending') {
      return targetStatus == 'processing' || targetStatus == 'cancelled';
    }
    if (currentStatus == 'processing') {
      return targetStatus == 'shipped' || targetStatus == 'cancelled';
    }
    if (currentStatus == 'shipped') {
      return targetStatus == 'delivered';
    }
    return false;
  }

  /// Memperbarui status pesanan customer di API backend (misalnya memproses pesanan / mengirim barang).
  Future<void> updateOrderStatus(String orderId, String currentStatus, String targetStatus) async {
    if (!isValidTransition(currentStatus, targetStatus)) {
      throw 'Transisi status dari "$currentStatus" ke "$targetStatus" tidak diperbolehkan!';
    }

    _isUpdatingStatus = true;
    notifyListeners();
    try {
      final body = {'status': targetStatus};
      await ApiService.instance.put('/orders/$orderId/status', body: body);
      
      // Memperbarui objek pesanan di list lokal untuk pembaruan UI instan tanpa memuat ulang API list
      final index = _adminOrders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        final oldOrder = _adminOrders[index];
        _adminOrders[index] = OrderModel(
          id: oldOrder.id,
          userId: oldOrder.userId,
          status: targetStatus,
          shippingAddress: oldOrder.shippingAddress,
          notes: oldOrder.notes,
          totalPrice: oldOrder.totalPrice,
          createdAt: oldOrder.createdAt,
          updatedAt: DateTime.now().toIso8601String(),
          items: oldOrder.items,
        );
      }
      
      // Memperbarui statistik total omset/pesanan setelah pembaruan status
      fetchStats();
    } catch (e) {
      rethrow;
    } finally {
      _isUpdatingStatus = false;
      notifyListeners();
    }
  }
}
